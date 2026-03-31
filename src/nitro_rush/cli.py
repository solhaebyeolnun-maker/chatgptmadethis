from __future__ import annotations

import argparse

from .balance import UpgradeCosts, average_stat_score, load_car_stats, progression_days_to_level, recommended_race_reward
from .simulation import DriverProfile, RaceContext, TrackType, estimate_finish_order, race_power


def main() -> None:
    parser = argparse.ArgumentParser(description="Nitro Rush 밸런스 계산기")
    parser.add_argument("--cars", default="data/cars.json", help="차량 데이터 JSON 경로")
    parser.add_argument("--avg-race-min", type=float, default=4.0, help="평균 레이스 분")
    parser.add_argument("--target-level", type=int, default=5, help="목표 강화 레벨")
    parser.add_argument("--player-car", default="street_sprinter", help="플레이어 차량 id")
    parser.add_argument("--track", choices=["city", "offroad", "coastal"], default="city", help="트랙 타입")
    args = parser.parse_args()

    cars = load_car_stats(args.cars)
    costs = UpgradeCosts(base_cost=500, growth_rate=1.15, max_level=10)
    reward = recommended_race_reward(avg_race_minutes=args.avg_race_min, starter_costs=costs)
    days = progression_days_to_level(
        target_level=args.target_level,
        avg_race_minutes=args.avg_race_min,
        reward_per_race=reward,
        costs=costs,
    )

    player = cars[args.player_car]
    opponents = [v for k, v in cars.items() if k != args.player_car]
    context = RaceContext(track_type=TrackType(args.track), laps=2, weather_wet=False)
    driver = DriverProfile(drift_skill=0.65, consistency=0.72)
    player_power = race_power(player, context, driver)
    expected_rank = estimate_finish_order(player, opponents, context, driver)

    print(f"cars loaded: {len(cars)}")
    print(f"average stat score: {average_stat_score(cars.values())}")
    print(f"recommended reward per race: {reward} credits")
    print(f"estimated days to level {args.target_level}: {days}")
    print(f"player race power ({args.track}): {player_power}")
    print(f"expected finish rank: {expected_rank}/{len(cars)}")


if __name__ == "__main__":
    main()
