# ZCU106 LAN 실보드 검증

[v8.2](../v8/results/v8.2/README.md) RTL을 Vivado 2024.1에서 ZCU106에 구현한다. 기존 main v5.1 가중치·bias와 AXI 레지스터 맵을 사용한다. PS의 ENET3이 TCP로 I/Q를 받아 64쌍씩 PL에 전달한다. PC는 PL 출력을 C-sim과 비교하고 `eval_pa.py`로 PA 지표를 계산한다.

## 기존 v5.1 실보드 결과

I/Q 7,680쌍을 전송했다. 실보드 출력과 C-sim 기대 출력은 바이트 단위로 일치했다.

| NMSE (dB) | EVM (dB) | ACPR L (dBc) | ACPR R (dBc) |
| ---: | ---: | ---: | ---: |
| −43.89 | −47.41 | −50.91 | −48.91 |

PL 클럭은 약 50 MHz이며 배치·배선 후 setup WNS는 +2.541 ns다. [타이밍](lan_build/timing_summary.rpt)과 [자원 사용량](lan_build/utilization.rpt)을 참고한다.

v8.2 코어와 AXI 래퍼를 결합한 XSim 검증에서 120개 블록의 I/Q 7,680쌍(출력 워드 15,360개)이 같은 C-sim 기대값과 일치했다.

## v8.2 ZCU106 배치·배선

| 빌드 | PL 주기 (ns) | Setup WNS (ns) | Hold WHS (ns) | LUT | FF | DSP | BRAM 타일 |
|---|---:|---:|---:|---:|---:|---:|---:|
| [50 MHz](lan_build_v82/timing_summary.rpt) | 20.001 | +2.041 | +0.010 | 18,407 | 18,563 | 226 | 23.5 |
| [고속](lan_build_v82_fast/timing_summary.rpt) | 14.668 | +0.034 | +0.010 | 18,485 | 18,572 | 226 | 23.5 |

고속 빌드의 배치·배선 클럭은 약 68.18 MHz다. II=2 기준 코어 환산 처리율은 34.09 MSps다.

## v8.2 고속 빌드 실보드 결과

JTAG으로 고속 비트스트림과 FSBL을 올렸다. 보드에서 읽은 PL0 클럭 제어 레지스터 `0xFF5E00C0`의 값은 `0x01011600`으로, 생성 설정과 일치하며 전체 분주비는 22다.

LAN으로 I/Q 7,680쌍을 왕복시킨 결과 C-sim 대비 불일치는 0개였다. PA 평가는 NMSE −43.89 dB, EVM −47.41 dB, ACPR 좌·우 −50.91 / −48.91 dBc다. 64쌍 블록의 왕복 시간은 최소 641.3 µs, p95 869.2 µs, 최대 1,125.3 µs였다. 120블록 전송에 97.320 ms가 걸려 LAN 처리율은 78,915 I/Q쌍/s였다. 이 수치는 1회 실행에서 TCP 연결 설정과 PA 평가 시간을 제외해 측정했다.

## 실행

전원을 켠 ZCU106에 J2 USB-JTAG과 PC 직결 LAN을 연결한다. 아래 명령은 `lan_build_v82`의 50 MHz 비트스트림과 `lan_build`의 PS 실행 파일을 사용한다. 기존 실보드 검증에서 PC 직결 어댑터는 `169.254.31.222`, 보드는 `169.254.31.223`이었다.

```powershell
xsct implementation/ps/launch_lan.tcl linklocal
python implementation/lan_dpd.py --host 169.254.31.223
```

고속 빌드를 시험할 때는 `xsct implementation/ps/launch_lan.tcl linklocal fast`로 해당 비트스트림과 FSBL을 사용한다.

기본 PS 앱은 보드 주소 `192.168.1.10`을 사용한다. PC 직결 어댑터가 같은 대역에 있으면 `linklocal` 인자를 생략하고 해당 보드 주소를 `--host`에 지정한다. TCP 포트는 6001이다.

PC 평가에는 NumPy와 PyTorch가 필요하다. 결과는 `implementation/prj_lan_output`에 저장된다. 임의 I/Q 입력은 `--input`과 `--no-pa`를 사용한다.

스크립트에 `--lan-timing`을 추가하면 64쌍 단위의 TCP 요청·응답 시간과 전체 전송 처리율을 출력하고, 블록별 시간을 `lan_latency.csv`에 기록한다. TCP 연결 설정과 PA 평가 시간은 전송 처리율에서 제외한다.

## 재빌드

```powershell
python v8/results/v8.2/prepare_fex_rom.py v8/prj_v82_fex12/rtl
Push-Location v8/prj_v82_fex12
xvlog --sv fex_table.sv
xelab fex_table -s fex_table_snapshot
xsim fex_table_snapshot -runall
Copy-Item fex_packed.dat rtl/ResGRU_Loop_LOOP_T_proc_fex_inverse_rom_ROM_1P_BRAM_1R.dat -Force
Pop-Location
vivado -mode batch -source implementation/ps/build.tcl -tclargs v8/prj_v82_fex12/rtl
vivado -mode batch -source implementation/ps/build.tcl -tclargs v8/prj_v82_fex12/rtl fast
$env:DPD_LAN_FAST_FSBL = '1'
vitis -s implementation/ps/build_lan_unified.py
Remove-Item Env:DPD_LAN_FAST_FSBL
```

기본 빌드는 `lan_build_v82`에 50 MHz 비트스트림과 XSA를 만든다. `fast`는 PS PL0에 68.182 MHz(약 14.667 ns)를 요청하고, `lan_build_v82_fast`에 실제 생성 클럭과 배치·배선 결과를 기록한다. 고속 비트스트림에는 고속 XSA에서 생성한 FSBL을 사용한다.
