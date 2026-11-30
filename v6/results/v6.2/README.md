# v6.2 · GRU 연산 경로 단축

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
