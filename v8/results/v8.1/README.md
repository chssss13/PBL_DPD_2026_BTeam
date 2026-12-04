# v8.1 · v5.1 코어의 14 ns 타이밍 개선

[main v5.1](../../../implementation/README.md)의 고정소수점 RTL을 사용해 ZU7EV 코어 단독의 배치·배선을 수행한다. 목표 주기는 14.000 ns이며, 샘플 루프 II=2는 v5.1 RTL의 스케줄을 계승한다.

## 배치·배선 결과

| 구현 | 제약 (ns) | Setup WNS (ns) | Hold WHS (ns) | LUT | FF | DSP | BRAM 타일 |
|---|---:|---:|---:|---:|---:|---:|---:|
| [v5.1 기준](../../../implementation/v5.1/reports/timing_summary.rpt) | 15.000 | +0.515 | +0.019 | 15,527 | 12,660 | 228 | 7.5 |
| [v8.1 면적 중심 비교](reports/area/timing_summary.rpt) | 14.000 | +0.008 | +0.019 | 15,646 | 12,694 | 228 | 7.5 |
| **[v8.1 타이밍 중심](reports/timing/timing_summary.rpt)** | **14.000** | **+0.053** | **+0.029** | **16,553** | **12,599** | **228** | **7.5** |

타이밍 중심 후보는 setup·hold 위반과 배선 오류가 모두 0개다. 최악 setup 경로는 FEx 역제곱근 ROM의 `q0_reg_6`에서 GRU 게이트 입력 레지스터 `select_ln306_23_reg_85398_reg[13]/CE`까지다. 데이터 지연은 13.796 ns이며 로직 8.466 ns와 배선 5.330 ns로 구성된다. [자원](reports/timing/utilization.rpt) · [배선 상태](reports/timing/route_status.rpt)

## 재현

타이밍 중심 후보는 Vivado 2024.1에서 14 ns 제약을 합성부터 적용하고, `PerformanceOptimized` 합성, `Explore` 배치·배선, `AggressiveExplore` 물리 최적화를 사용한다. 면적 중심 후보는 `AreaOptimized_high` 합성 후 14 ns 제약을 적용하고 기본 배치·배선을 수행한다.

```powershell
vivado -mode batch -source v8/results/v8.1/route.tcl -tclargs v8/prj_v81_timing14
vivado -mode batch -source v8/results/v8.1/route.tcl -tclargs v8/prj_v81_area14 area
```

출력 폴더에 클럭, setup·hold 타이밍, 상위 setup 경로, 자원, 배선 상태 보고서와 배선 체크포인트가 생성된다. 검증 범위는 코어 단독 배치·배선까지다.
