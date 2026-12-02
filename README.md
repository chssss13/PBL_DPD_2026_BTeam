# PBL_DPD_2026_BTeam

## daeyeon 현재 최종본: v5 / E55 DSP 198

사용자가 확정한 최종 모델은 **[package/v5](package/v5/README.md)**다. E49의 전층 reset/update 공유 GRU와 float 미세조정 95 epoch 가중치에 E55의 연산기 공유·fabric 매핑을 적용했다. 학습 계수는 런타임 입력이며 RTL 상수로 고정하지 않았다.

| 항목 | 최종 결과 |
|---|---|
| 실제 P&R 대상 | ZU7EV `xczu7ev-ffvc1156-2-e`, 15 ns OOC |
| LUT / FF / DSP / BRAM | **29,951 / 14,415 / 198 / 7.5타일** |
| WNS / WHS | **+0.042 / +0.037 ns** |
| 샘플 II / 64샘플 호출 간격 | **2 / 134클록** |
| 호출 간격 환산 처리율 | **31.8408 MSamples/s** |
| Test NMSE / EVM | **−43.841751 / −46.606741 dB** |
| Test ACLR 좌 / 우 | **−50.458822 / −48.938267 dBc** |
| Native C/RTL 검증 | 일반 7,680·계수 변경 스트레스 5,120샘플 Q12 불일치 0개 |

프로젝트 최소 정확도·15 ns·II=2·DSP≤220을 ZU7EV에서 통과했다. **정식 구현은 `package/v5/rtl/`**이며, HLS C++만 재합성하면 수동 RTL 최적화가 자동 재현되지 않는다. 최종 RTL·가중치·학습 기록·배선 보고서·배선 체크포인트를 함께 보관한다.

```powershell
python package/v5/scripts/verify_release.py
```

이 명령은 배포 파일 무결성과 보관된 증거를 확인한다. 실제 새 시뮬레이션·P&R은 [v5 README](package/v5/README.md)의 검증 범위와 재현 절차를 따른다.

**PYNQ-Z2에서는 아직 목표를 달성하지 못했다.** E58~E61의 별도 XC7Z020 실험은 타이밍 또는 II에서 탈락했으며, 위 ZU7EV 수치를 보드 동작 결과로 사용하지 않는다. [타깃별 요약](package/v5/reports/pynq_z2/summary.json)

[현재 기준 메타데이터](package/MODEL_BASELINE.json) · [배포 버전 이력](package/V5_MODELS.md) · [이전 v5.1/E43](package/v5.1/README.md) · [이전 v5.2/E44](package/v5.2/README.md)

## 이전 구현 기록: E20 공유 기준

팀 재현 자료: [E20 안내 및 실행 순서](package/results/E20_input_precompute/README.md).

- 구현 소스는 `package/results/E20_input_precompute/src_snapshot/`에 고정되어 있습니다.
- Vitis HLS / Vivado 2024.1, XCZU7EV, 목표 클록 15 ns, 내부 샘플 II=2.
- PA NMSE -45.62 dB, ACPR L/R -53.54/-50.38 dBc. 정확도 목표 통과.
- 코어 OOC 배선 후 WNS -0.844 ns, STA 환산 주기 15.844 ns. **15 ns Setup 미달**.
- 실제 LUT 59,878 / FF 52,017 / DSP 722, BRAM·URAM 0.

E20 실행 스크립트는 작업 중인 `package/src` 대신 위 고정 소스를 사용합니다. Vivado 프로젝트·체크포인트·캐시는 재생성하며 공유 커밋에 포함하지 않습니다.
