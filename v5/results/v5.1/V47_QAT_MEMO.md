# v5.1 · v4.7 기존 GRU에 가중치·bias QAT 적용

**v5.1은 기존 가중치·bias 전용 QAT의 epoch 19 체크포인트를 채택한다.** v4.7의 3층 GRU를 유지하고, 고정소수점 HLS C-sim 출력을 PA 대리모델에 통과시켰을 때 **NMSE −45.42 dB**를 얻은 가중치다. v4.7 배포 가중치 대비 NMSE가 **0.23 dB**, EVM이 **0.46 dB** 좋아졌고, 좌측 ACPR은 **0.36 dB** 나빠졌다. 이번 채택은 NMSE를 기준으로 했다.

[채택 가중치](weights/dpd.pt) · [검증 이력](evidence/adopted/validation.json)

## 메모 권장 설정을 적용한 실험

v4.7 배포 가중치에서 시작해 기존 GRU와 고정 PA를 유지했다. 학습·검증·테스트는 23,040 / 7,680 / 7,680샘플로 분할했다. Seed 4574, frame 50, batch 64, AdamW, MSE, 시작 학습률 0.00025, 최대 100 epoch를 적용했다. 메모에 명시되지 않은 프레임 간격은 stride 1로 정했다. QAT 순전파에서 가중치·bias, 중간 고정소수점 연산, FEx와 활성화 근사를 Python으로 모사했다.

FP32 미세조정과 QAT는 모두 20 epoch에서 조기 종료됐고, 검증 평균 ACLR 기준으로 두 실험에서 모두 배포 가중치(epoch 0)가 선택됐다. 실제로 학습한 QAT 후보 중에는 **epoch 6**의 검증 평균 ACLR이 가장 낮았다. 이 후보의 검증 NMSE는 **−45.2167 dB**로 배포 가중치의 **−45.2263 dB**보다 약 **0.01 dB** 나빠졌고, 평균 ACLR도 **−51.42 dBc**로 배포 가중치의 **−51.56 dBc**보다 **0.14 dB** 나빠졌다. epoch 6 수치는 Python 고정소수점 HW 참조 모델의 검증 결과다. [QAT 설정](evidence/qat/config.json) · [검증 이력](evidence/qat/history.json) · [FP32 비교](evidence/float/history.json)

## 채택 가중치의 학습 방식

배포 가중치에서 출발해 학습 순전파에 가중치 14/4와 bias 15/3 양자화를 적용했다. PA는 고정했고, Adam 학습률 0.00025로 2,560샘플 구간을 한 개씩 학습했다. 총 100 epoch 중 검증 NMSE가 가장 낮았던 **epoch 19**를 선택했다. [학습 코드](../../scripts/train_shared_gate.py) · [이전 실험 기록](../experiments/HARDWARE_TRAINING.md)

## 동일 HLS C-sim 비교

세 체크포인트를 동일한 GRU HLS C 모델에 넣어 테스트 7,680샘플을 처리했다. 은닉 상태를 2,560샘플마다 초기화하고, C-sim 출력을 동일 PA 대리모델로 평가했다.

| 가중치 | NMSE (dB) | EVM (dB) | ACPR 좌 / 우 (dBc) |
|---|---:|---:|---:|
| v4.7 배포 가중치 | −45.19 | −48.90 | −53.43 / −50.25 |
| 메모 방식 선택 · epoch 0 | −45.19 | −48.90 | −53.43 / −50.25 |
| **v5.1 채택 · 가중치·bias QAT, epoch 19** | **−45.42** | **−49.36** | **−53.07 / −50.26** |

메모 방식에서 선택한 epoch 0과 v4.7 배포 가중치의 C-sim 출력은 SHA-256까지 일치했다.

## DSP 상한 220개 합성 실험

v5.1이 사용하는 v4.7 RTL을 그대로 합성했다. Vivado 2024.1에서 ZU7EV `xczu7ev-ffvc1156-2-e`, 15 ns, OOC, `AreaOptimized_high` 조건에 `-max_dsp 220`을 추가했다.

| LUT | FF | DSP | BRAM 타일 | 합성 WNS |
|---:|---:|---:|---:|---:|
| 56,604 | 19,717 | 220 | 7.5 | −2.227 ns |

같은 상한을 적용한 v5.2와 합성 단계에서 비교하면 v5.2의 전층 reset 공유 RTL은 LUT 12,186개, FF 3,609개, DSP 40개를 덜 사용한다. 위 WNS는 합성 단계의 추정치다.

[합성 자원](evidence/dsp220/utilization_synth.rpt) · [합성 타이밍](evidence/dsp220/timing_synth.rpt) · [실행 Tcl](evidence/dsp220/synth.tcl)
