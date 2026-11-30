# v5.2 · 전층 reset 공유 실험

GRU 세 층에서 reset을 계산하는 입력·순환 경로를 제거하고, 후보 상태 식의 reset 자리에 같은 뉴런의 update 값 (z_t)를 사용한다. 미세조정은 [v5.1 채택 가중치](../v5.1/weights/dpd.pt)의 update·candidate 파라미터에서 시작했다.

## 재학습과 정확도

주 비교는 메모 권장 설정으로 재실행한다. PA와 데이터 분할을 고정하고 frame 50, batch 64, seed 4574, AdamW와 MSE, 시작 학습률 0.00025, 최대 100 epoch를 적용한다. 체크포인트는 검증 평균 ACLR로 선택한다. 메모에 명시되지 않은 stride는 1로 두고, v5.2의 출발점인 v5.1 채택 가중치에서 전층 reset 공유에 필요한 계수를 이어받는다. QAT에는 가중치·bias와 중간 고정소수점 연산을 반영한다. 같은 조건의 FP32 미세조정을 함께 실행해 두 체크포인트를 HLS C-sim 출력 7,680샘플과 동일 PA 모델로 평가한다.

이전에 실행한 가중치·bias 전용 QAT는 검증 NMSE로 선택한 비교 실험이다.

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

이 표는 FP32 테스트 결과이며, 초기학습 체크포인트의 HLS C-sim 평가는 미실행이다. [실행 결과](scratch/status.json) · [전층 공유 체크포인트](scratch/share_all/best.pt)

## 배치·배선 결과

| 타깃 | 단계 | LUT | FF | DSP | BRAM 타일 | 15 ns 타이밍 |
|---|---|---:|---:|---:|---:|---|
| ZU7EV | 배치·배선 완료 | 39,111 | 16,179 | 180 | 7.5 | WNS +0.115 ns |

[ZU7EV 자원](evidence/zu7ev/utilization.rpt) · [ZU7EV 타이밍](evidence/zu7ev/timing_summary.rpt)
