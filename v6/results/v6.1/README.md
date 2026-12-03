# v6.1 · DSP 상한 220개 적용

v6.1은 v5.1의 v4.7 최종 RTL에 Vivado 합성 옵션 `-max_dsp 220`만 적용한 구성이다. ZU7EV, 15 ns, 기존 샘플 루프 II=2 조건에서 배치·배선했다. DSP 220개를 사용했고 배선 후 WNS는 −1.537 ns로 15 ns에 미달했다.

기준 구성의 최악 경로는 FEx 역수 ROM에서 GRU 게이트 입력 레지스터의 CE까지이며, FEx 곱셈기 `U785`의 LUT·캐리 로직을 지난다. [기준 배선 후 자원](../../../v5/results/v5.1/evidence/dsp220/routed/utilization.rpt) · [기준 배선 후 타이밍](../../../v5/results/v5.1/evidence/dsp220/routed/timing_summary.rpt)

## 비교 실험 · U785 DSP 지정

v6.1에서 `U785`에 `use_dsp = "yes"`를 추가한 실험이다. Vivado는 이 인스턴스에 DSP 1개를 배정했고, 해당 계층의 배선 후 LUT는 468개에서 245개로 줄었다.

| ZU7EV 배치·배선 후 | LUT | FF | DSP | BRAM 타일 | WNS |
|---|---:|---:|---:|---:|---:|
| v6.1 · DSP 상한 220 | 50,235 | 19,845 | 220 | 7.5 | −1.537 ns |
| 비교 실험 · U785 DSP 지정 | 50,237 | 19,819 | 220 | 7.5 | −1.839 ns |

비교 실험의 합성 WNS는 −1.353 ns였고, 배선 후에는 기준보다 0.302 ns 악화돼 15 ns 목표에 미달했다. 배선 후 최악 경로는 파이프라인 enable 레지스터에서 GRU 게이트 입력 레지스터 D 핀까지다. 아래 명령은 비교 실험을 재현한다. [배선 타이밍](evidence/timing_summary.rpt) · [계층별 자원](evidence/utilization_hierarchical.rpt)

```powershell
python v6/scripts/prepare_v61_dsp_mapping.py v5/prj_v61_dsp_mapping/rtl
vivado -mode batch -source v5/scripts/route_v52_pynq.tcl -tclargs v5/prj_v61_dsp_mapping/rtl v5/prj_v61_dsp_mapping/routed
```
