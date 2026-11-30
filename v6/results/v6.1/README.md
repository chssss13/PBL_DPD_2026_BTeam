# v6.1 · DSP 매핑과 15 ns 타이밍

비교 기준은 v4.7 최종 RTL을 사용하는 v5.1에 DSP 상한 220개를 적용한 구성이다. ZU7EV, 15 ns, II=2 조건에서 배치·배선 후 LUT·FF·DSP·BRAM과 타이밍을 비교한다. 기능 검증에는 v5.1 채택 가중치를 사용한다.

기준 구성의 최악 경로는 FEx 역수 ROM에서 GRU 게이트 입력 레지스터의 CE까지이며, FEx 곱셈기 `U785`의 LUT·캐리 로직을 지난다. [기준 배선 후 자원](../../../v5/results/v5.1/evidence/dsp220/routed/utilization.rpt) · [기준 배선 후 타이밍](../../../v5/results/v5.1/evidence/dsp220/routed/timing_summary.rpt)

첫 후보는 `U785`의 합성 속성에 `use_dsp = "yes"`를 추가했다. Vivado는 이 인스턴스에 DSP 1개를 배정했고, 해당 계층의 배선 후 LUT는 468개에서 245개로 줄었다.

| ZU7EV 배치·배선 후 | LUT | FF | DSP | BRAM 타일 | WNS |
|---|---:|---:|---:|---:|---:|
| v5.1 · DSP 상한 220 | 50,235 | 19,845 | 220 | 7.5 | −1.537 ns |
| v6.1 · 첫 DSP 매핑 후보 | 50,237 | 19,819 | 220 | 7.5 | −1.839 ns |

첫 후보의 합성 WNS는 −1.353 ns였고, 배선 후에는 기준보다 0.302 ns 악화돼 15 ns 목표에 미달했다. 배선 후 최악 경로는 파이프라인 enable 레지스터에서 GRU 게이트 입력 레지스터 D 핀까지다. [배선 타이밍](evidence/timing_summary.rpt) · [계층별 자원](evidence/utilization_hierarchical.rpt)

```powershell
python v6/scripts/prepare_v61_dsp_mapping.py v5/prj_v61_dsp_mapping/rtl
vivado -mode batch -source v5/scripts/route_v52_pynq.tcl -tclargs v5/prj_v61_dsp_mapping/rtl v5/prj_v61_dsp_mapping/routed
```
