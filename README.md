# chatgptmadethis

3D 자동차 게임의 밸런스/경제/레이스 시뮬레이션을 코드로 검증하기 위한 저장소입니다.

## 구성

- `src/nitro_rush/balance.py`
  - 차량 스탯 모델
  - 강화 비용 곡선 계산
  - 일일 플레이타임 기준 레이스 보상 추천
  - 목표 강화 레벨까지 예상 소요 일수 계산
  - 차량 JSON 로딩 및 평균 스탯 점수 계산
- `src/nitro_rush/simulation.py`
  - 트랙 타입별 레이스 파워 계산
  - 예상 순위 추정
  - 플레이어 히스토리 기반 AI 난이도 추천
- `src/nitro_rush/cli.py`
  - 밸런스/시뮬레이션 결과를 빠르게 확인하는 CLI
- `data/cars.json`
  - 출시 초기 차량 샘플 데이터(8종)
- `tests/test_balance.py`
  - 밸런스 + 시뮬레이션 단위 테스트

## 실행

```bash
python -m pip install -U pytest
PYTHONPATH=src pytest -q
```

## CLI 예시

```bash
PYTHONPATH=src python -m nitro_rush.cli \
  --cars data/cars.json \
  --avg-race-min 4 \
  --target-level 5 \
  --player-car nitro_zenith \
  --track coastal
```
