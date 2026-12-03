# v7.1 · v4.7 기반 2층 ResGRU

v4.7의 연산 구조에서 세 번째 ResGRU 블록을 제거하고, 2층의 residual 출력을 최종 FC에 연결한다. 두 층의 hidden size는 5이며, 기존 FEx와 고정소수점 형식을 사용한다.

## 초기학습 및 정확도

DPD는 무작위 초기화하고 PA 대리모델은 고정했다. FP32, seed 4574, frame 50, stride 1, batch 64, AdamW, 시작 학습률 0.001로 100 epoch를 학습했다. 검증 평균 ACLR로 epoch 100을 선택했다. [학습 설정](training/config.json) · [검증 이력](training/history.json) · [선택 가중치](training/best.pt)

| 테스트 7,680쌍 | NMSE (dB) | EVM (dB) | ACPR 좌 / 우 (dBc) |
|---|---:|---:|---:|
| v7.1 고정소수점 HLS C-sim → PA | −43.19 | −46.63 | −51.61 / −48.80 |
| 팀 통과 기준 | ≤ −43.48 | | ≤ −50.39 / ≤ −47.83 |

기존 2층 고정소수점 C-sim 출력과 동일 가중치·입력으로 비교했다. I/Q 7,680쌍과 출력 15,360워드가 모두 일치했으며 최대 차이는 0 Q12 LSB다. [PA 평가](evidence/pa_csim.txt) · [샘플 비교](evidence/csim_compare.txt)

## RTL 구현

2층 HLS RTL에 v4.7의 FIFO 깊이 1, 제어 공유, 입력 준비 블록의 보관 레지스터 제거, 1층 입력 가중치 직접 전달과 2층 입력·순환 가중치 전달 단계 우회를 적용했다. FIFO 395채널은 13개 제어 그룹으로 묶었고 가중치 전달 경로 225곳을 변경했다. [FIFO 변경 기록](evidence/fifo_audit.json) · [가중치 전달 기록](evidence/forwarding_audit.json)

XSim에서 I/Q 7,680쌍의 출력이 C-sim과 비트 단위로 일치했다. 블록 안에서 입력 I/Q는 2클럭마다 처리했고, 출력은 한 클럭에 한 워드씩 기록했다. [RTL 검증](evidence/rtl_compare.txt)

| ZU7EV · 15 ns 배선 후 | LUT | FF | DSP | BRAM 타일 | WNS |
|---|---:|---:|---:|---:|---:|
| v7.1 | 14,378 | 12,054 | 214 | 26.5 | −0.660 ns |

배치는 완료됐으며 배선 오류는 0건이다. 15 ns 셋업 타이밍은 0.660 ns 미달했다. [자원 리포트](evidence/utilization.rpt) · [타이밍 리포트](evidence/timing_summary.rpt)
