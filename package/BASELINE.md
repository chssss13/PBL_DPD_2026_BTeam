# 현재 기준본: v5 최종본

2026-11-30 사용자 지시로 **E55 DSP198 후보**를 v5 최종 구현으로 고정했습니다. 정식 경로는 [v5](v5/README.md), 메타데이터는 [MODEL_BASELINE.json](MODEL_BASELINE.json)과 [V5_BASELINE.json](V5_BASELINE.json)입니다.

ZU7EV 15ns OOC 검증 결과는 DSP198 / LUT29951 / FF14415 / BRAM7.5, WNS+0.042ns, WHS+0.037ns입니다. II2, 정상상태64샘플 지연144클록·간격134클록을 유지합니다. NMSE -43.841751dB, EVM -46.606741dB, ACLR 좌/우 -50.458822/-48.938267dBc입니다.

런타임 가중치 입력을 유지하며 E49 validation 선택 float95 계수를 사용합니다. E54 PReLU14 및 E57 후속 QAT는 포함하지 않습니다. 프로젝트 최소 정확도는 통과했지만 v4.7 정확도와 같은 모델은 아닙니다. 사용자가 이 후보를 최종본으로 선택했습니다.

PYNQ-Z2 타깃 재구현 E58~E61은 종료됐으며 15ns·II=2·DSP≤220을 동시에 만족한 후보는 없습니다. [타깃별 요약](v5/reports/pynq_z2/summary.json)에 별도 기록합니다. ZU7EV 검증을 PYNQ-Z2 검증으로 표시하지 않습니다.

이전 v4.7은 과거 [v5.2/E44](v5.2/README.md)를 기준본으로 부르던 이름입니다. 과거 v5.1/v5.2 배포는 보존합니다. 이전 기준 메타데이터와 안내는 v5/reference/previous_*에 보존했습니다.
