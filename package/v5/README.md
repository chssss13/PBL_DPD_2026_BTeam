# v5 최종 구현 — E55 / DSP 198

2026-11-30 사용자가 최종본으로 확정한 **E55 `share9_add_fabric48`**이다. 실제 채택된 배선 결과는 `fabric48_route_only` 복구 후보이며, 2026-12-02 daeyeon 브랜치 배포를 위해 문서와 재현 자료를 정리했다.

정식 구현 소스는 **`rtl/`의 Verilog와 ROM 데이터**다. `src/`는 동일 수치 모델의 HLS C++ 기준 소스이며, C++만 다시 합성하면 수동 RTL 슬롯 공유·fabric 매핑이 자동 재현되지 않는다. 이전 v5.1/E43 및 v5.2/E44 배포는 보존한다. 이전 v5.2/E44를 이후 v4.7이라고 부른 이력과 현재 최종 v5를 구분한다.

## 최종 검증 결과

Vivado 2024.1, **ZU7EV `xczu7ev-ffvc1156-2-e`, 15 ns, 코어 OOC** 배치·배선 결과다.

| 지표 | 최종 결과 |
|---|---:|
| LUT | 29,951 |
| FF | 14,415 |
| DSP | **198** |
| BRAM / URAM | 7.5타일 / 0 |
| WNS / WHS | **+0.042 / +0.037 ns** |
| Setup / hold / pulse 위반 | 0 / 0 / 0 |
| 미배선 / 배선 오류 / DRC 오류 | 0 / 0 / 0 |
| 샘플 루프 II | **2** |
| 정상상태 64샘플 호출 지연 / 간격 | **144 / 134클록** |
| 호출 간격으로 환산한 처리율 | **31.8408 MSamples/s** |

처리율은 `64 / (134 × 15 ns)`로 계산한 I/Q 샘플쌍 처리율이며 실물 보드 측정값은 아니다. HLS 추정 자원과 위 실제 배선 자원을 혼용하지 않는다.

| Test 정확도 | 결과 |
|---|---:|
| NMSE | **−43.841751 dB** |
| EVM | −46.606741 dB |
| ACLR 좌 / 우 | **−50.458822 / −48.938267 dBc** |
| ACLR 평균 | −49.698544 dBc |

고정소수점 DPD 출력 7,680샘플을 고정된 PA 대리 모델로 평가했다. 프로젝트 최소 정확도인 NMSE ≤ −43.48 dB, ACLR 좌 ≤ −50.39 dBc, 우 ≤ −47.83 dBc를 통과했다. EVM은 비교 지표다. 이전 v4.7의 정확도를 그대로 유지한 모델이라는 뜻은 아니다.

일반 7,680샘플 및 호출별 계수·입력·reset 변경 스트레스 5,120샘플에서 native C++와 RTL의 **Q12 출력 불일치 0개**를 확인했다. 배선 후 SDF 시뮬레이션과 실물 PA·보드 구동은 별도 검증 범위다. 원본 결과는 [배선 보고서](reports/zu7ev), [선택 기록](reference/E55_selection.json), [릴리스 메타데이터](release.json)에 있다.

## 모델과 가중치

```text
I/Q → FEx 6개 특징 → Linear 6→5 → PReLU
    → GRU 1층 + 잔차 → GRU 2층 + 잔차 → GRU 3층 + 잔차
    → Linear 5→2 → I/Q
```

Hidden size 5, 3층이며 각 층은 독립된 hidden state를 사용한다. 세 층 모두 reset 게이트를 별도로 계산하지 않고 같은 뉴런의 update 게이트를 사용한다.

```text
z = sigmoid(W_iz × x + W_hz × h_prev + b_iz + b_hz)
n = tanh(W_in × x + b_in + z × (W_hn × h_prev + b_hn))
h_next = n + z × (h_prev − n)
다음 층 입력 = h_next + residual_gate × 현재 층 입력
```

활성 파라미터는 **411개**다. 기존 호스트와 호환되는 591개 계수 인터페이스를 유지하며 사용하지 않는 reset 계수는 연산에 쓰이지 않는다. 학습 가중치를 RTL 상수로 넣지 않고 **런타임 입력**으로 전달한다. 한 호출은 64샘플이며 평가에서는 2,560샘플마다 상태를 초기화한다.

데이터·bias는 `ap_fixed<15,3,AP_RND,AP_SAT>`, 가중치는 `ap_fixed<14,4,AP_RND,AP_SAT>`, 기본 누산기는 `ap_fixed<18,3,AP_RND,AP_SAT>`다. 출력 FC는 21/6 누산을 사용한다. 세부 cast·wrap·반올림 위치는 C++ 기준 소스와 RTL에 따른다.

## E49에서 E55로 변경한 부분

E55는 **E49에서 선택한 float 학습 95 epoch 가중치**와 수치 모델을 유지하고 하드웨어 자원 배분을 바꿨다.

| 단계 | 변경 | 실제 DSP |
|---|---|---:|
| E49 `branch_all` | 전층 reset/update 공유 GRU | 270 |
| `add_only` | DSP 셀 목록에 있고 상위 100 setup 경로에 나타나지 않는 `add_ln185`·`add_ln61` 계열 16개 결과에 `use_dsp="no"` 지정 | 255 |
| `share9_add` | 입력 곱셈 9개를 한 클록 앞당겨 3층 candidate 순환 곱셈기의 빈 위상에서 계산하고 29비트 결과를 보관 | 246 |
| `share9_add_fabric48` | 부모의 상위 100 setup 경로에 나타나지 않는 일반 곱셈기 48개를 fabric에 매핑 | **198** |

상위 100개 경로 제외는 후보 선정 기준이며 타이밍 보장이 아니다. 각 후보에서 출력 일치와 실제 P&R을 확인했다. 최종 결과는 E49 대비 DSP 72개 감소, LUT 13,580개·FF 370개 증가다. 원본 변경 목록은 [rtl_transformations.json](reference/rtl_transformations.json)에 있다.

**E54 PReLU 14비트 변경과 E57 후속 QAT는 이 최종본에 포함되지 않는다.** 초기 E55 실행의 214·198 DSP 후보는 Vivado 배선 후 물리 최적화 중 종료됐지만, 저장된 체크포인트에서 배선을 복구했다. 최종 198 DSP 채택본은 `route_design -directive AggressiveExplore`로 완료한 후보이며, 실패했던 배선 후 `phys_opt_design -directive AggressiveExplore`를 다시 수행한 결과가 아니다.

## 재학습 및 선택 근거

E49에서 배포 원본 DPD 체크포인트의 유지되는 계수를 전층 공유 구조에 이식했다. float 미세조정과 QAT를 독립적으로 수행했고, **validation HW 경로 평균 ACLR로 선택한 float 95 epoch**가 최종 구현에 사용됐다. E55 자체에서는 추가 재학습하지 않았다.

| 학습 설정 | 값 |
|---|---|
| 학습 frame / stride / batch | **50 / 1 / 64** |
| 상태 처리 | 각 독립 학습 프레임에서 초기화, TBPTT·프레임 간 상태 이월 없음 |
| 최적화기 / 시작 학습률 | AdamW / 2.5e−4 |
| Weight decay / gradient clip / seed | 0.01 / 200 / 4574 |
| 학습량 | 100 epoch, validation 기준 **95 epoch 채택** |
| LR scheduler | validation 평균 ACLR 정체 시 ×0.5, patience 5 |
| PA / target gain | PA 고정 / train에서 계산한 2.5208089983 |
| Train / val / test | 23,040 / 7,680 / 7,680샘플 |
| 선택에 test 사용 | 없음 |

Float 미세조정은 학습 중 양자화를 적용하지 않고, 선택·평가 시 고정소수점 HW 경로를 사용한 방식이다. 최종 FPGA가 float 연산을 한다는 뜻은 아니다. [설정](training/config.json), [학습 이력](training/history.json), [선택 가중치](training/selected_core.pt), [선택 근거](training/selection.json)를 보관한다.

E49의 메모 형식 네 가지 test 결과도 [four_way_accuracy.json](training/four_way_accuracy.json)에 보관한다. 초기 두 행은 원본 계수를 **공유 구조에 이식한 상태**이며 변경 전 일반 GRU의 성능과 구분한다.

| 공유 구조에서의 평가 | NMSE (dB) | ACLR 좌 / 우 (dBc) |
|---|---:|---:|
| 원본 계수 → float | −15.001431 | −33.344449 / −32.526580 |
| 원본 계수 → HW 경로 | −15.001567 | −33.332477 / −32.586172 |
| **Float 미세조정 → HW 경로 · 채택** | **−43.841751** | **−50.458822 / −48.938267** |
| QAT 미세조정 → HW 경로 | −36.808613 | −47.144490 / −46.587341 |

## 파일 구성과 확인 방법

| 경로 | 내용 |
|---|---|
| `rtl/` | 실제 채택된 Verilog 및 ROM 데이터, 최상위 `ResGRU` |
| `src/`, `tb/` | 수학 기준 HLS C++와 native 테스트벤치 |
| `golden/` | 선택 가중치 텍스트 및 val/test 입력 벡터 |
| `training/` | 학습 설정·이력·선택 체크포인트·기준 출력·네 가지 정확도 |
| `reports/zu7ev/` | 실제 채택본의 배선 자원·타이밍·DRC·경로 보고서 |
| `checkpoints/zu7ev_routed.dcp` | 위 ZU7EV 채택본의 배선 완료 체크포인트 |
| `reference/` | E55 변경·선택 근거와 이전 기준 메타데이터 |
| `scripts/` | 패키지 무결성 검사, RTL 물리 재구현 스크립트 |

저장소 루트에서 Python 표준 라이브러리만으로 배포 파일의 SHA-256과 주요 보고서 값을 확인한다.

```powershell
python package/v5/scripts/verify_release.py
```

이 검사는 파일 무결성과 보관된 증거를 확인하며 C/RTL 시뮬레이션을 새로 실행하지 않는다. 원본 RTL·ROM·가중치·체크포인트의 바이트를 보존하도록 이 폴더의 `.gitattributes`를 적용했다.

## Vivado 재구현

Vivado 2024.1이 실행 가능한 셸에서 저장소 루트를 기준으로 실행한다. `runs/v5_e55_rebuild`는 기존 결과가 없는 새 경로로 지정한다.

```powershell
$env:V5_TARGET_PART = "xczu7ev-ffvc1156-2-e"
$env:V5_RUN_DIR = Join-Path (Get-Location) "runs/v5_e55_rebuild"
$env:V5_ACTION = "synthesis"
vivado -mode batch -source package/v5/scripts/physical.tcl

$env:V5_ACTION = "implementation"
vivado -mode batch -source package/v5/scripts/physical.tcl
```

`AreaOptimized_high`, Explore 최적화·배치, 배치 후 AggressiveExplore 물리 최적화, Explore 및 AggressiveExplore 배선을 사용한다. 새 실행의 수치는 새 보고서로 판단한다. 위에 기재한 최종 수치의 근거는 보관된 체크포인트·보고서다.

기존 채택 결과를 열어 확인할 때는 Vivado Tcl 콘솔에서 다음과 같이 실행한다.

```tcl
open_checkpoint package/v5/checkpoints/zu7ev_routed.dcp
report_utilization
report_timing_summary
```

## PYNQ-Z2 타깃 결과

ZU7EV의 통과 결과를 PYNQ-Z2 통과로 해석하지 않는다. 별도 E58~E61은 2026-12-01에 종료됐으며 **15 ns·II=2·DSP≤220을 동시에 만족한 PYNQ-Z2 후보는 없었다.** [요약과 원본 지표](reports/pynq_z2/summary.json)

| XC7Z020CLG400-1 후보 | DSP | LUT | WNS (ns) |
|---|---:|---:|---:|
| E58 · 동일 v5 RTL | 198 | 32,467 | −29.113 |
| E59 · tanh 보간 DSP | 208 | 31,973 | −28.170 |
| E60 · 전체 9개 MAC 공유 해제 | 217 | 31,648 | −27.868 |

E59/E60은 출력 일치와 II=2를 유지했지만 타이밍 미달이다. E61의 PYNQ 신규 HLS 제어군·자동 지연·곱셈 등록 후보는 각각 II=7/7/8이어서 P&R 전에 탈락했다. 이 후속 후보들은 v5 기준본으로 채택하지 않았다. PS/AXI/DMA/핀 연결·보드 비트스트림 구동은 검증 범위에 포함하지 않는다.
