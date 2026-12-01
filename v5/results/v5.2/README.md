# v5.2 · 전층 reset 공유

GRU 세 층에서 별도 reset 계산을 제거하고, 후보 상태 식에 같은 뉴런의 update 값 `z_t`를 사용한다. **채택 가중치는 무작위 초기화 FP32 학습의 epoch 157에서 시작한 QAT의 epoch 6**이다. 고정소수점 HLS C-sim → PA 테스트에서 **NMSE −43.74 dB, 좌·우 ACPR −50.71 / −48.01 dBc**로 세 기준을 통과했다. [채택 가중치](scratch/share_all/epoch_csim/dpd.pt) · [최종 평가](scratch/share_all/epoch_csim/summary.json)

## 채택 가중치 학습 방식

1. 전층 reset 공유 구조를 무작위 초기화해 FP32로 200 epoch 학습했다. PA를 고정하고 seed 4574, frame 50, stride 1, batch 64, AdamW와 MSE, 시작 학습률 0.001을 적용했다. 검증 NMSE와 좌·우 ACPR의 기준 대비 최대 미달량을 최소화한 epoch 157을 골랐다. [초기학습 설정](scratch/share_all/config.json)
2. epoch 157에서 가중치 14/4·bias 15/3 전용 QAT를 100 epoch 진행했다. PA를 고정하고 Adam 학습률 0.00025로 2,560샘플 구간을 한 개씩 학습했다. epoch 0~100의 가중치를 저장했다.
3. 각 체크포인트를 검증 7,680샘플의 고정소수점 HLS C-sim → PA로 평가했다. 세 기준에 대한 최소 여유가 가장 큰 epoch 6을 선택하고 테스트 세트에서 평가했다. 검증과 테스트 모두 2,560샘플마다 은닉 상태를 초기화했다.

비교 실험에서는 v5.1 채택 가중치를 초기값으로 사용해 메모 방식의 FP32 미세조정과 QAT도 실행했다.

## 하드웨어 비교 조건

v4.7 최종 RTL의 전층 게이트 공유 변환을 사용한다. 1·2층은 reset 곱셈에 update 출력을 직접 연결하고, 3층은 이전 reset 시점에 update를 계산해 상태 갱신에도 재사용한다.

기존 스크립트의 `xczu7ev-ffvc1156-2-e`, 15 ns, II=2 조건을 사용한다. DSP 220개는 PYNQ-Z2의 자원 예산에서 가져온 합성 상한이다.

```powershell
python v5/scripts/train_week9_qat.py share_all qat v5/prj_v52_memo/qat --epochs 100 --stride 1 --init-dpd v5/results/v5.1/weights/dpd.pt
python v5/scripts/train_week9_qat.py share_all float v5/prj_v52_memo/float --epochs 100 --stride 1 --init-dpd v5/results/v5.1/weights/dpd.pt
python v5/scripts/prepare_v47_shared_rtl.py all v5/prj_v52_pynq/rtl
vivado -mode batch -source v5/scripts/route_v52_pynq.tcl -tclargs v5/prj_v52_pynq/rtl v5/prj_v52_pynq/zu7ev
```

## 미세조정 결과

같은 고정소수점 HLS C-sim과 PA 평가에서 세 후보 모두 팀 정확도 기준에 미달했다.

| 학습 방식 | NMSE (dB) | EVM (dB) | ACPR 좌 / 우 (dBc) |
|---|---:|---:|---:|
| [가중치·bias 전용 QAT](evidence/pa.txt) | −31.21 | −33.25 | −39.25 / −40.20 |
| [메모 방식 FP32 미세조정](memo/float/pa.txt) | −43.30 | −45.95 | −50.00 / −48.82 |
| [메모 방식 QAT](memo/qat/pa.txt) | −34.24 | −36.82 | −46.94 / −46.04 |

## FP32 초기학습 결과

기존 GRU와 전층 reset 공유 모델을 각각 200 epoch 학습했다. 검증 NMSE와 좌·우 ACPR의 기준 대비 미달량을 함께 계산해 가장 큰 미달량이 가장 작은 epoch를 선택했다.

| 모델 | 선택 epoch | 테스트 NMSE (dB) | 테스트 ACPR 좌 / 우 (dBc) |
|---|---:|---:|---:|
| 기존 GRU | 200 | −45.42 | −52.50 / −49.96 |
| 전층 reset 공유 | 157 | −44.15 | −50.47 / −47.94 |

이 표는 FP32 테스트 결과다. 전층 공유의 157 epoch 가중치를 고정소수점 HLS C-sim에 내보내고 7,680샘플 출력을 같은 PA 모델로 평가했다. NMSE −43.51 dB, EVM −46.63 dB, 좌·우 ACPR −50.00 / −47.48 dBc였다. NMSE는 통과했고 좌·우 ACPR은 각각 0.39 dB, 0.35 dB 미달했다. [C-sim PA 평가](scratch/share_all/pa_csim.txt) · [초기학습 결과](scratch/status.json) · [전층 공유 체크포인트](scratch/share_all/best.pt)

## 초기학습 후 QAT

전층 reset 공유의 초기학습 체크포인트(epoch 157)에서 v5.1 방식의 가중치 14/4·bias 15/3 전용 QAT를 실행했다. PA를 고정하고 Adam 학습률 0.00025로 100 epoch 학습했다. 검증 NMSE가 가장 낮은 QAT epoch 93을 선택했다. QAT 전후는 동일 고정소수점 HLS C-sim 출력 7,680샘플과 PA 평가로 비교했다.

| 가중치 | NMSE (dB) | EVM (dB) | ACPR 좌 / 우 (dBc) |
|---|---:|---:|---:|
| FP32 초기학습 후 | −43.51 | −46.63 | −50.00 / −47.48 |
| 초기학습 후 QAT | −43.85 | −47.23 | −50.40 / −47.71 |

QAT 후 NMSE와 좌측 ACPR은 팀 기준을 통과했다. 우측 ACPR은 0.23 dB 개선됐으며 기준 −47.83 dBc에 0.12 dB 미달했다. [C-sim PA 결과](scratch/share_all/qat/pa_csim.txt) · [검증 이력](scratch/share_all/qat/validation.json)

### 세 지표를 함께 적용한 체크포인트 선택

같은 초기 가중치와 100 epoch QAT 조건으로 재실행한다. 매 epoch 파라미터 양자화를 반영한 검증 출력의 NMSE와 좌·우 ACPR을 기록한다. 세 기준(−43.48 dB, −50.39 dBc, −47.83 dBc)을 모두 만족한 학습 epoch 중 NMSE가 가장 낮은 것을 선택한다. 통과 후보가 없으면 가장 큰 미달량과 미달량 합이 작은 순서로 고른다. 선택한 가중치의 최종 판정은 고정소수점 HLS C-sim → PA 평가로 한다.

### epoch별 고정소수점 검증

초기학습 epoch 157에서 같은 가중치·bias QAT를 100 epoch 재현하고 매 epoch의 가중치를 저장한다. 검증 7,680샘플을 고정소수점 HLS C-sim과 동일 PA 모델로 평가한다. 세 기준에 대한 가장 작은 여유가 가장 큰 체크포인트를 선택하고, 선택 후 테스트 세트에서 한 번 평가한다. 테스트 지표는 체크포인트 선택에 사용하지 않는다.

epoch 0~100을 모두 평가했다. 검증 세 기준을 통과한 체크포인트는 61개였고, 세 기준에 대한 최소 여유가 가장 컸던 **QAT epoch 6**을 선택했다. 선택한 가중치는 동일한 HLS C-sim → PA 테스트에서도 세 기준을 통과했다.

| 평가 | NMSE (dB) | 좌측 ACPR (dBc) | 우측 ACPR (dBc) |
|---|---:|---:|---:|
| epoch 6 검증 | −44.31 | −52.68 | −48.71 |
| **epoch 6 테스트** | **−43.74** | **−50.71** | **−48.01** |
| 팀 기준 | ≤ −43.48 | ≤ −50.39 | ≤ −47.83 |

[선택 가중치](scratch/share_all/epoch_csim/dpd.pt) · [테스트 결과](scratch/share_all/epoch_csim/summary.json) · [epoch별 C-sim 검증 이력](scratch/share_all/epoch_csim/validation.json)

## 배치·배선 결과

자원과 타이밍은 전층 reset 공유 RTL의 기존 ZU7EV 구현에서 측정했다. 가중치는 런타임에 전달되므로 epoch 6 채택에 따른 합성 변경은 없다. 정확도는 채택 가중치의 HLS C-sim으로 평가했다.

| 타깃 | 단계 | LUT | FF | DSP | BRAM 타일 | 15 ns 타이밍 |
|---|---|---:|---:|---:|---:|---|
| ZU7EV | 배치·배선 완료 | 39,111 | 16,179 | 180 | 7.5 | WNS +0.115 ns |

[ZU7EV 자원](evidence/zu7ev/utilization.rpt) · [ZU7EV 타이밍](evidence/zu7ev/timing_summary.rpt)

### 폐기 실험 · 곱셈기 DSP 재매핑

동일한 ZU7EV·15 ns·DSP 상한 220개 조건에서 LUT를 많이 사용하는 곱셈기 11개에 DSP 우선 추론 속성을 붙였다. 배선 후 DSP 총량은 180개로 같았고, LUT는 2,851개 증가했으며 WNS는 0.648 ns 악화돼 후보를 폐기했다.

| 배치·배선 후 | LUT | FF | DSP | BRAM 타일 | WNS |
|---|---:|---:|---:|---:|---:|
| v5.2 채택본 | 39,111 | 16,179 | 180 | 7.5 | +0.115 ns |
| DSP 재매핑 후보 | 41,962 | 16,196 | 180 | 7.5 | −0.533 ns |

[폐기 후보 자원](evidence/discarded_dsp_remap/utilization.rpt) · [폐기 후보 타이밍](evidence/discarded_dsp_remap/timing_summary.rpt)
