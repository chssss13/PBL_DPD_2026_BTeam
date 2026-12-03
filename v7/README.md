# v7 · 세 번째 ResGRU 층 제거 실험

[v7.1 · v4.7 기반 2층 ResGRU](results/v7.1/README.md)에 채택 학습 기록과 v4.7 기준 구현을 정리했다. 아래 하드웨어 수치는 앞선 HLS 재생성 실험에 해당한다.

[v7.2 · 상태 갱신 DSP 통합](results/v7.2/README.md)은 v7.1에서 15 ns 타이밍을 개선하는 후속 후보에 해당한다.

3층 ResGRU 블록 전체를 제거하고 2층의 residual 출력 5개를 출력 FC에 연결했다. 기존 가중치를 사용한 제거 실험과, 2층 구조를 무작위 초기화해 학습한 실험을 비교했다.

## 고정소수점 평가

동일한 DPA 200 MHz 테스트 입력 7,680쌍을 HLS C-sim에서 처리하고, 출력을 같은 고정 PA 대리모델로 평가했다. 은닉 상태는 2,560샘플마다 초기화했다.

| 구성 | NMSE (dB) | EVM (dB) | ACPR 좌 / 우 (dBc) |
|---|---:|---:|---:|
| 3층 기준 | −45.42 | −49.36 | −53.07 / −50.26 |
| 2층 · 기존 가중치 | −0.58 | −5.45 | −25.82 / −22.25 |
| **2층 · 초기학습 epoch 100** | **−43.19** | **−46.63** | **−51.61 / −48.80** |

기존 가중치를 그대로 사용하면 NMSE가 44.84 dB 악화된다. 초기학습 후에는 좌·우 ACPR 기준을 통과했고, NMSE는 기준 −43.48 dB에 0.29 dB 미달했다.

## 재현

```powershell
python v7/scripts/prepare_two_layers.py
vitis_hls -f v7/scripts/csim_two_layers.tcl
```

## 하드웨어 구현

2층 HLS 소스에서 RTL을 생성하고, ZU7EV `xczu7ev-ffvc1156-2-e`, 15 ns, Vivado `AreaOptimized_high`, DSP 상한 220개 조건으로 배치·배선한다. HLS에서 II=2를 요청하고 합성 리포트에서 달성 II를 확인한다. 평가 대상은 2층 HLS에서 새로 생성한 RTL이다.

```powershell
powershell -ExecutionPolicy Bypass -File v7/scripts/route_two_layers.ps1
```

배치·배선 리포트는 `v7/prj_two_layers_hardware/routed`에 생성된다.

기준 배선 결과는 LUT 27,606개, FF 30,981개, DSP 209개, BRAM 15타일, WNS −1.706 ns다. HLS의 샘플 루프 II는 2다.

### 상태 갱신 DSP 통합 후보

기준 최악 경로는 GRU 중간 합 레지스터에서 상태 갱신 연산기 `U624`를 포함한 논리를 지나 reset 게이트 곱셈기 `U612` 쪽 레지스터에 도달한다. 상태 갱신 10곳의 곱셈, 후보 상태 덧셈, 반올림 상수 덧셈을 v6.3과 같은 방식으로 묶어 DSP 추론을 유도한다. 기존 레지스터와 샘플 루프 스케줄을 사용한다.

```powershell
python v6/scripts/fuse_state_rounding.py v7/prj_two_layers_hardware/hls/sol1/syn/verilog v7/prj_two_layers_state_dsp/rtl --state-count 10
vivado -mode batch -source v5/scripts/route_v52_pynq.tcl -tclargs v7/prj_two_layers_state_dsp/rtl v7/prj_two_layers_state_dsp/routed
```

준비 스크립트는 기존 고정소수점 HLS 소스와 v5.1 체크포인트에서 2층 실험 입력을 생성한다. C-sim 출력은 `v7/prj_two_layers/csim.txt`에 저장된다.

## 2층 초기학습

2층 DPD를 무작위로 초기화하고 PA 대리모델을 고정한다. 학습 설정은 FP32, seed 4574, frame 50, stride 1, batch 64, AdamW, 시작 학습률 0.001, 100 epoch다. 검증 평균 ACLR이 가장 낮은 학습 epoch를 선택한 뒤, 해당 가중치로 별도 테스트를 고정소수점 HLS C-sim과 PA 대리모델에서 평가한다.

```powershell
python v5/scripts/train_week9_qat.py original float v7/prj_two_layers/training --scratch --layers 2 --epochs 100 --stride 1
python v5/scripts/export_shared_weights.py v7/prj_two_layers/training/best.pt v7/prj_two_layers/training/golden --layers 2
$env:V7_TRAINED_FIXTURE = 'v7/prj_two_layers/training/golden'
vitis_hls -f v7/scripts/csim_two_layers.tcl
```
