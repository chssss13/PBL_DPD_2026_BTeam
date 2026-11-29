# v5.2 · 전층 reset 공유와 PYNQ-Z2 구현

[v5.1 채택 가중치](../v5.1/weights/dpd.pt)에서 시작한다. GRU 세 층에서 reset을 계산하는 입력·순환 경로를 제거하고, 후보 상태 식의 reset 자리에 같은 뉴런의 update 값 (z_t)를 사용한다. 초기화할 때 기존 각 층의 update·candidate 파라미터를 이어받는다.

## 재학습과 정확도

주 비교는 메모 권장 설정으로 재실행한다. PA와 데이터 분할을 고정하고 frame 50, batch 64, seed 4574, AdamW와 MSE, 시작 학습률 0.00025, 최대 100 epoch를 적용한다. 체크포인트는 검증 평균 ACLR로 선택한다. 메모에 명시되지 않은 stride는 1로 두고, v5.2의 출발점인 v5.1 채택 가중치에서 전층 reset 공유에 필요한 계수를 이어받는다. QAT에는 가중치·bias와 중간 고정소수점 연산을 반영한다. 같은 조건의 FP32 미세조정을 함께 실행해 두 체크포인트를 HLS C-sim 출력 7,680샘플과 동일 PA 모델로 평가한다.

이전에 실행한 가중치·bias 전용 QAT는 검증 NMSE로 선택한 비교 실험이다.

## 하드웨어 비교 조건

v4.7 최종 RTL의 전층 게이트 공유 변환을 사용한다. 1·2층은 reset 곱셈에 update 출력을 직접 연결하고, 3층은 이전 reset 시점에 update를 계산해 상태 갱신에도 재사용한다.

기존 버전과 비교할 때는 기존 스크립트의 `xczu7ev-ffvc1156-2-e`, 15 ns, II=2 조건을 사용한다. DSP 220개는 PYNQ-Z2의 자원 예산에서 가져온 합성 상한이다. 실제 보드에서의 자원과 배선 후 타이밍은 `xc7z020clg400-1`로 별도 구현해 확인한다.

```powershell
python v5/scripts/train_week9_qat.py share_all qat v5/prj_v52_memo/qat --epochs 100 --stride 1 --init-dpd v5/results/v5.1/weights/dpd.pt
python v5/scripts/train_week9_qat.py share_all float v5/prj_v52_memo/float --epochs 100 --stride 1 --init-dpd v5/results/v5.1/weights/dpd.pt
python v5/scripts/prepare_v47_shared_rtl.py all v5/prj_v52_pynq/rtl
vivado -mode batch -source v5/scripts/route_v52_pynq.tcl -tclargs v5/prj_v52_pynq/rtl v5/prj_v52_pynq/zu7ev
vivado -mode batch -source v5/scripts/route_v52_pynq.tcl -tclargs v5/prj_v52_pynq/rtl v5/prj_v52_pynq/pynq xc7z020clg400-1
```

## 중간 결과

가중치·bias 전용 QAT의 고정소수점 C-sim PA 결과는 NMSE −31.21 dB, EVM −33.25 dB, 좌·우 ACPR −39.25 / −40.20 dBc다. 메모 권장 설정으로 실행하는 QAT와 FP32 비교는 진행 중이다. 각 학습에서 검증 평균 ACLR로 체크포인트를 고른 뒤, 동일 C-sim PA 평가에서 좌·우 ACPR 기준을 충족한 후보 중 NMSE가 가장 낮은 후보를 채택 대상으로 삼는다. [기존 방식 PA 결과](evidence/pa.txt) · [기존 방식 가중치](evidence/dpd.pt) · [검증 이력](evidence/validation.json)

| 타깃 | 단계 | LUT | FF | DSP | BRAM 타일 | 15 ns 타이밍 |
|---|---|---:|---:|---:|---:|---|
| ZU7EV | 배치·배선 완료 | 39,111 | 16,179 | 180 | 7.5 | WNS +0.115 ns |
| PYNQ-Z2 | 합성 완료 | 46,437 | 16,274 | 180 / 220 | 7.5 | 배치 실패로 배선 후 WNS 미측정 |

[ZU7EV 자원](evidence/zu7ev/utilization.rpt) · [ZU7EV 타이밍](evidence/zu7ev/timing_summary.rpt) · [PYNQ-Z2 합성 자원](evidence/utilization_synth.rpt)
