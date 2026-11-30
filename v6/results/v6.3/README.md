# v6.3 · FEx 직접 조회와 공유 곱셈 폭 축소

[v6.2의 FEx 직접 조회 후보](../v6.2/README.md#fex-진폭세제곱-진폭-직접-조회)를 기반으로 한다. 역수, 진폭, 세제곱 진폭을 같은 ROM에서 조회해 기존 진폭·세제곱 진폭 곱셈 경로를 대체한다.

직접 조회와 별도로 바꾼 부분은 공유 곱셈기 `U651`의 두 번째 입력이다. 두 활성 슬롯에서 14비트 가중치를 29비트로 부호 확장해 전달하므로, 곱셈 직전에는 원래 14비트만 연결한다. 첫 번째 입력 15비트와 signed 곱의 출력 29비트는 유지한다.

두 후보를 ZU7EV·15 ns·DSP 상한 220개 조건에서 구현한다. 직접 조회 대비 배선 후 타이밍과 자원 차이, 전체 코어 출력 일치는 확인 중이다.

```powershell
python v6/scripts/narrow_fex_rom_weight.py v5/prj_v62_fex_rom/rtl v5/prj_v63_fex_rom_width/rtl
vivado -mode batch -source v5/scripts/route_v52_pynq.tcl -tclargs v5/prj_v63_fex_rom_width/rtl v5/prj_v63_fex_rom_width/routed
```

## tanh 출력 등록 후보

FEx 직접 조회 테이블을 고정소수점 HLS 모델에 적용하고 `tanh_comb`의 지연을 0에서 1클럭으로 바꿔 상태 갱신 앞에 순차 경계를 둔다. HLS가 관련 데이터와 제어를 다시 스케줄한다. 이 후보는 HLS에서 RTL을 재생성하므로 v4.7 수동 RTL 최적화와 구분해 해석한다.

v5.1 가중치로 C-sim 출력 7,680샘플을 비교한 결과 기존 출력과 일치했다. ZU7EV·15 ns·DSP 상한 220개 조건의 배선 후 WNS는 +0.131 ns였다. LUT 51,604개, FF 43,595개, DSP 220개, BRAM 22타일을 사용했다.

HLS에서 샘플 루프 II는 3으로 늘었다. 15 ns에서 처리율은 기존 II=2의 33.33 MSps에서 22.22 MSps로 줄어, 기존 처리율 조건에 미달했다.

## 상태 갱신 반올림 통합 후보

II=2의 FEx 직접 조회 RTL에서 출발했다. 세현 T1과 같은 방식으로 세 층의 상태 갱신 15곳에 `z × (h_prev − n) + (n << 12) + 2048` DSP 추론식을 적용했다. 기존 후단의 `n` 덧셈과 반올림 올림을 제거하고 같은 출력 비트를 사용한다. 파이프라인 레지스터와 제어 스케줄은 유지했다.

곱의 하위 12비트 4,096개 패턴과 부호 경계 사례에서 이전 산술과 일치했다. ZU7EV 배선 후 WNS는 +0.140 ns, TNS는 0 ns로 15 ns를 통과했다. LUT 47,850개, FF 19,835개, DSP 220개, BRAM 22타일을 사용했고, `U820`에는 DSP 1개가 매핑됐다. 기존 II=2 스케줄을 유지하도록 수정했으며 전체 RTL 출력과 샘플 수락 간격은 시뮬레이션 확인 전이다.

[배선 타이밍](evidence/state_round/timing_summary.rpt) · [배선 자원](evidence/state_round/utilization.rpt) · [배선 상태](evidence/state_round/route_status.rpt)

```powershell
python v6/scripts/fuse_state_rounding.py v5/prj_v62_fex_rom/rtl v5/prj_v63_state_round/rtl
vivado -mode batch -source v5/scripts/route_v52_pynq.tcl -tclargs v5/prj_v63_state_round/rtl v5/prj_v63_state_round/routed
```
