# v6.4 · GRU 게이트 입력 APoT

v6.3의 상태 갱신 통합 RTL과 v5.1 채택 가중치에서 출발한다. 세 층의 reset·update 입력 가중치 (W_{ir}, W_{iz}) 150개에 최대 두 항의 APoT를 적용한다. 가중치 정수 코드 기준 시프트 후보는 3, 5, 7, 9, 10, 11, 12다.

게이트 입력만 처리하는 RTL 곱셈기 48개를 시프트 선택·가산 방식으로 바꾼다. 이 블록에는 88개 가중치 포트를 통해 APoT 코드를 런타임에 전달한다. 다른 연산과 공유하는 곱셈기 62개에는 기존 곱셈 연산기를 사용하고, 해당 슬롯의 게이트 가중치는 같은 APoT 양자화 값을 일반 고정소수점 코드로 전달한다.

학습은 100 epoch 미세조정으로 진행한다. 검증 세 정확도 기준을 통과한 후보 중 NMSE로 체크포인트를 선택한다. Lut·FF·DSP·BRAM·WNS는 ZU7EV, 15 ns, DSP 상한 220개 조건의 배치·배선 결과로 평가한다. 최종 체크포인트에서 고정소수점 C-sim → PA 평가와 RTL 출력 비교를 수행한다.

```powershell
python v6/scripts/prepare_v64_gate_apot.py v5/prj_v63_state_round/rtl v5/prj_v64_gate_apot
vivado -mode batch -source v5/scripts/route_v52_pynq.tcl -tclargs v5/prj_v64_gate_apot/rtl v5/prj_v64_gate_apot/routed
python v6/scripts/export_v64_gate_apot.py v6/results/v6.4/training/best.pt v5/prj_v64_gate_apot/mapping.json v5/prj_v64_gate_apot_final/golden
```

## 최종 결과

100 epoch 미세조정에서 epoch 99를 선택했다. 고정소수점 C-sim → PA 테스트에서 NMSE −45.05 dB, EVM −48.72 dB, 좌·우 ACPR −52.61 / −49.60 dBc로 세 정확도 기준을 통과했다. 최종 가중치의 RTL 출력 7,680쌍은 C-sim과 일치했고 블록 내 II=2를 확인했다. [학습 결과](training/summary.json) · [PA 평가](evidence/pa_csim.txt) · [RTL 검증](evidence/rtl_compare.txt)

ZU7EV 배선 후 LUT 41,560개, FF 19,083개, DSP 220개, BRAM 22타일, WNS +0.238 ns로 15 ns를 충족했다. [자원](evidence/utilization.rpt) · [타이밍](evidence/timing_summary.rpt)
