# v6.2 · GRU 연산 경로 단축

## FEx 진폭·세제곱 진폭 직접 조회

v4.7 최종 RTL의 역수 ROM을 45비트로 확장해 역수, 진폭, 세제곱 진폭을 같은 주소에서 읽는다. 기존 주소·읽기 enable·출력 지연을 사용한다. 진폭과 세제곱 진폭의 소비 경로는 각각 기존 곱셈 후 반올림·포화 결과 대신 ROM 출력에 연결한다.

XSim에서 원본 RTL의 곱셈·반올림·포화 논리로 16,384개 항목을 생성했다. 별도의 정수 고정소수점 계산으로 전 항목이 일치함을 확인했다. ZU7EV·15 ns·DSP 상한 220개 구현과 전체 코어 검증은 결과 확인 전이다.

```powershell
python v6/scripts/prepare_v62_fex_rom.py v5/prj_v62_fex_rom/rtl
Push-Location v5/prj_v62_fex_rom
xvlog --sv fex_table.sv
xelab fex_table -s fex_table
xsim fex_table -runall
Copy-Item fex_packed.dat rtl/ResGRU_Loop_LOOP_T_proc_fex_inverse_rom_ROM_1P_BRAM_1R.dat
Pop-Location
vivado -mode batch -source v5/scripts/route_v52_pynq.tcl -tclargs v5/prj_v62_fex_rom/rtl v5/prj_v62_fex_rom/routed
```

## 앞선 후보

**반올림·포화 병렬화 후보 폐기.** ZU7EV·15 ns 배치·배선에서 WNS가 기준 대비 0.921 ns 악화됐다.

[반올림·포화 후보 배선 후 타이밍](evidence/round_sat/timing_summary.rpt) · [배선 후 자원](evidence/round_sat/utilization.rpt)

| 배치·배선 후 | v5.1 · DSP 상한 220 | 반올림·포화 병렬화 |
|---|---:|---:|
| WNS | −1.537 ns | −2.458 ns |
| LUT | 50,235 | 50,475 |
| FF | 19,845 | 19,921 |
| DSP | 220 | 220 |

[DSP 상한 220개를 적용한 v5.1](../../../v5/results/v5.1/V47_QAT_MEMO.md)을 비교 기준으로 사용한다. ZU7EV의 15 ns 배치·배선 기준 WNS는 −1.537 ns이며, LUT 50,235개와 DSP 220개를 사용했다. [v6.1 U785 DSP 매핑 실험](../v6.1/README.md)

최악 경로는 FEx 역수 ROM의 `q0_reg_1`에서 GRU 게이트 입력 레지스터 `select_ln280_27_reg_115454_reg[11]`의 CE 핀까지다. 경로는 FEx 곱셈기 `U785`의 LUT·캐리 로직을 지나며, 데이터 경로 지연 16.386 ns는 로직 7.818 ns와 배선 8.568 ns로 구성된다. [배선 후 타이밍 리포트](../../../v5/results/v5.1/evidence/dsp220/routed/timing_summary.rpt)

생성 RTL에서 `select_ln280_27_reg_115454`는 공통 파이프라인 갱신 블록에서 값을 받는다. D에 들어갈 조합값은 계산 결과에 따라 반올림된 합 또는 포화 상수 16383·16384를 고른다. 배선된 넷리스트에서는 `U651` 뒤의 데이터 의존 LUT·캐리 로직이 실제 FDSE의 CE까지 이어진다. RTL의 공통 갱신 조건과 합성된 개별 FF의 CE를 구분해야 한다. 비트별 포화 선택과 CE·set 매핑의 대응을 넷리스트에서 확인한 뒤 변경 범위를 정한다. 변경 후보는 파이프라인 정지·재개, 초기화, 연속 호출에서 I/Q 출력과 수락·쓰기 시점을 비교한다.

배선 체크포인트에서 비트 4와 11은 FDSE, 비트 14는 FDRE로 확인했다. 세 비트 모두 CE를 공유하며, CE를 구동하는 LUT2의 INIT `4'hE`는 파이프라인 enable 계열 신호와 데이터 의존 신호의 OR다. 비트 4·11의 S와 비트 14의 R에는 동일한 LUT4 출력이 연결돼 있다. 이 LUT는 합의 상위 비트와 파이프라인 enable 계열 신호를 함께 받는다.

첫 후보는 2층 reset 게이트 입력 다섯 곳에서 포화 판정을 반올림 합의 계산과 병렬로 수행한다. 20비트 합의 상위 비트와 하위 비트의 올림 발생 여부로 포화 범위를 판정한다. 레지스터 갱신 조건과 스케줄을 유지한다.

Vivado XSim에서 원본 RTL의 조합 논리와 변경 논리를 20비트 합과 반올림 비트의 모든 2,097,152가지 조합으로 대조했고, 다섯 경로 모두 일치했다. 전체 코어 RTL 비교는 미실행이다. 아래 명령은 폐기 후보의 결과를 재현한다.

```powershell
python v6/scripts/prepare_v62_round_sat.py v5/prj_v62_round_sat/rtl
vivado -mode batch -source v5/scripts/route_v52_pynq.tcl -tclargs v5/prj_v62_round_sat/rtl v5/prj_v62_round_sat/routed
```

## FEx 선행 계산 후보

첫 샘플의 특징값을 루프 진입 전에 준비하고, 각 반복에서 현재 샘플의 특징값을 소비한 뒤 다음 샘플의 특징값을 계산한다. 마지막 반복에서는 다음 입력을 읽지 않는다. 고정소수점 HLS 선행 소스에서 다시 합성하는 후보이므로 v4.7의 수동 RTL 최적화가 재생성 RTL에 적용됐는지는 별도로 확인한다.

v5.1 채택 가중치로 7,680샘플 HLS C-sim을 실행하고, 기존 출력과 일치하면 ZU7EV·15 ns·DSP 상한 220개로 배치·배선한다. C-sim 출력 비교, 실제 II, 배선 후 타이밍 및 전체 RTL 출력 검증은 진행 중이다.

```powershell
python v6/scripts/prepare_v62_fex_pipeline.py v5/prj_v62_fex_pipeline
python v5/scripts/export_shared_weights.py v5/results/v5.1/weights/dpd.pt v5/prj_v62_fex_pipeline/golden
$env:V62_FEX_RUN = 'v5/prj_v62_fex_pipeline'
vitis_hls -f v6/scripts/run_v62_fex_pipeline.tcl
```

## 최악 경로의 곱셈 폭 점검

`U785`의 역수 ROM은 16,384개 항목이 1024~32767 범위여서 unsigned 15비트를 모두 사용한다. 다른 입력인 `amp2`는 I/Q 제곱합을 signed 15비트 포화 자료형으로 변환한 값이다. 유효 샘플에서 최상위 부호 비트가 0이므로 이 입력을 unsigned 14비트로 표현하고 곱 결과를 30비트로 0 확장할 수 있다.

`U651`의 29비트 입력은 두 활성 슬롯에서 각각 14비트 가중치 `W_ir_1_1_2`와 `W_inj_4_3`를 부호 확장한 값이다. 15×14 signed 곱으로 표현해도 29비트 결과를 유지할 수 있다. 기준 배선 결과에서 `U651`은 이미 DSP 1개를 사용한다. 폭 표기가 합성 후에도 실제 지연이나 자원 차이를 만드는지는 별도 구현으로 확인해야 한다.

## FEx 제곱합 입력 폭 축소 후보

v4.7 최종 RTL에서 `U785` 곱셈의 첫 번째 입력을 unsigned 14비트로 바꿨다. 두 번째 입력의 unsigned 15비트와 모듈의 30비트 출력은 유지했다. ZU7EV·15 ns·DSP 상한 220개로 구현 중이다. 전체 RTL 출력 비교와 배선 후 자원·타이밍 측정은 대기 중이다.

```powershell
python v6/scripts/prepare_v62_fex_width.py v5/prj_v62_fex_width/rtl
vivado -mode batch -source v5/scripts/route_v52_pynq.tcl -tclargs v5/prj_v62_fex_width/rtl v5/prj_v62_fex_width/routed
```
