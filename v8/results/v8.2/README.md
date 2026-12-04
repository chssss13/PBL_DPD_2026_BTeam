# v8.2 · FEx 진폭·세제곱 진폭 직접 조회

[v8.1](../v8.1/README.md)의 최악 경로는 FEx 역제곱근 ROM에서 GRU 게이트 입력 레지스터까지였다. v8.2는 v5.1 RTL의 FEx ROM을 15비트에서 45비트로 넓히고, 같은 제곱합 주소에서 역제곱근·진폭·세제곱 진폭을 한 번에 읽는다. 이 경로에서 진폭과 세제곱 진폭을 계산하던 직렬 곱셈 두 개를 조회로 대체한다. I·Q 위상 특징에는 기존 역제곱근 값을 사용한다.

기존 RTL의 곱셈·반올림·포화 수식으로 ROM의 16,384개 항목을 생성한다. ROM 주소와 1클럭 읽기 동작을 유지하므로 샘플 루프 II=2 스케줄을 계승한다. Vivado 2024.1에서 ZU7EV 코어 단독의 12 ns 타이밍을 평가한다.

v5.1 테스트벤치로 120회 호출을 XSim에서 실행했다. I/Q 7,680쌍(15,360개 출력 워드)이 v5.1 C-sim 기대값과 모두 일치했다.

## 배치·배선 결과

| 제약 | WNS | TNS | Setup 위반 endpoint | WHS | LUT | FF | DSP | BRAM 타일 |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 12.000 ns | −0.144 ns | −2.526 ns | 51 | +0.039 ns | 16,643 | 12,607 | 226 | 22 |

배선 오류와 hold 위반은 0개다. 12 ns setup 목표에는 0.144 ns 미달했다. 비교 주기는 `12 ns − WNS`로 계산하면 12.144 ns다. v8.1의 13.947 ns보다 1.803 ns 짧다.

가장 느린 경로는 후보 상태의 tanh 입력 레지스터 `select_ln312_21_reg_85673_reg[13]`에서 `U561` 계층의 레지스터 D 핀까지다. 데이터 지연은 12.126 ns이며 로직 6.957 ns와 배선 5.169 ns로 구성된다. [타이밍](reports/timing_summary.rpt) · [자원](reports/utilization.rpt) · [배선 상태](reports/route_status.rpt)

## 재현

```powershell
python v8/results/v8.2/prepare_fex_rom.py v8/prj_v82_fex12/rtl
Push-Location v8/prj_v82_fex12
xvlog --sv fex_table.sv
xelab fex_table -s fex_table_snapshot
xsim fex_table_snapshot -runall
Copy-Item fex_packed.dat rtl/ResGRU_Loop_LOOP_T_proc_fex_inverse_rom_ROM_1P_BRAM_1R.dat -Force
Pop-Location
vivado -mode batch -source v8/results/v8.2/route.tcl -tclargs v8/prj_v82_fex12/rtl v8/prj_v82_fex12/routed
```
