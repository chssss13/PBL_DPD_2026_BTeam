# ZCU106 LAN 실보드 검증

main v5.1의 RTL을 Vivado 2024.1에서 ZCU106에 구현했다. PS의 ENET3이 TCP로 I/Q를 받아 64쌍씩 PL에 전달한다. PC는 PL 출력을 C-sim과 비교하고 `eval_pa.py`로 PA 지표를 계산한다.

## 실보드 결과

I/Q 7,680쌍을 전송했다. 실보드 출력과 C-sim 기대 출력은 바이트 단위로 일치했다.

| NMSE (dB) | EVM (dB) | ACPR L (dBc) | ACPR R (dBc) |
| ---: | ---: | ---: | ---: |
| −43.89 | −47.41 | −50.91 | −48.91 |

PL 클럭은 약 50 MHz이며 배치·배선 후 setup WNS는 +2.541 ns다. [타이밍](lan_build/timing_summary.rpt)과 [자원 사용량](lan_build/utilization.rpt)을 참고한다.

## 실행

전원을 켠 ZCU106에 J2 USB-JTAG과 PC 직결 LAN을 연결한다. 실보드 검증에서 PC의 직결 어댑터는 `169.254.31.222`였으며, 아래 명령은 테스트용 보드 주소 `169.254.31.223`을 사용한다. PC의 기본 네트워크 설정은 변경하지 않았다.

```powershell
xsct implementation/ps/launch_lan.tcl linklocal
python implementation/lan_dpd.py --host 169.254.31.223
```

기본 PS 앱은 보드 주소 `192.168.1.10`을 사용한다. PC 직결 어댑터가 같은 대역에 있으면 `linklocal` 인자를 생략하고 해당 보드 주소를 `--host`에 지정한다. TCP 포트는 6001이다.

PC 평가에는 NumPy와 PyTorch가 필요하다. 결과는 `implementation/prj_lan_output`에 저장된다. 임의 I/Q 입력은 `--input`과 `--no-pa`를 사용한다.

## 재빌드

```powershell
vivado -mode batch -source implementation/ps/build.tcl
vitis -s implementation/ps/build_lan_unified.py
```

Vivado 스크립트가 비트스트림과 XSA를 만든다. Vitis Embedded 2024.1 Unified CLI 스크립트는 기본 주소용 ELF와 FSBL을 만든다.
