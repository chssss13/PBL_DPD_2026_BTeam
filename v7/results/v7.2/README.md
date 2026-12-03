# v7.2 · 상태 갱신 DSP 통합

v7.1의 2층 최종 RTL을 기준으로 한다. 배선 후 최악 경로는 파이프라인 enable 레지스터에서 상태 갱신 연산기 `U611`과 순환 연산을 거쳐 GRU 게이트 입력 레지스터에 도착한다. WNS는 −0.660 ns이며, `U611–U615`는 LUT로 구현됐다. [v7.1 타이밍](../v7.1/evidence/timing_summary.rpt) · [v7.1 자원](../v7.1/evidence/utilization_hierarchical.rpt)

상태 갱신 10곳에서 곱셈, 후보 상태 덧셈, 반올림 상수 덧셈을 DSP 연산으로 통합한다. v7.1이 사용한 DSP 214개와 상한 220개의 차이 안에서 `U611–U615`에 DSP가 배정되는지 확인한다. 파이프라인 스케줄과 출력 비트 범위를 유지했고, v7.1 가중치로 RTL 출력과 II를 대조한다.

```powershell
python v6/scripts/fuse_state_rounding.py v7/prj_v71_rtl/rtl v7/prj_v72_state_dsp/rtl --state-count 10
vivado -mode batch -source v5/scripts/route_v52_pynq.tcl -tclargs v7/prj_v72_state_dsp/rtl v7/prj_v72_state_dsp/routed
```

## 배선 및 검증 결과

ZU7EV 배선 후 LUT 12,751개, FF 11,590개, DSP 215개, BRAM 25타일, WNS +0.073 ns로 15 ns를 충족했다. v7.1 대비 WNS는 0.733 ns 개선됐다. RTL 출력 7,680쌍이 기존 고정소수점 C-sim과 일치했고 블록 내 II=2를 확인했다. [타이밍](evidence/timing_summary.rpt) · [자원](evidence/utilization.rpt) · [RTL 검증](evidence/rtl_compare.txt)

같은 출력의 PA 평가에서 NMSE −43.19 dB, 좌·우 ACPR −51.61 / −48.80 dBc였다. NMSE는 팀 기준에 0.29 dB 미달했다. [v7.1 정확도](../v7.1/evidence/pa_csim.txt)
