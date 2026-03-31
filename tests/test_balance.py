from pathlib import Path

from nitro_rush.balance import (
    CarStats,
    UpgradeCosts,
    apply_upgrade,
    average_stat_score,
    estimate_races_per_day,
    load_car_stats,
    progression_days_to_level,
    recommended_race_reward,
    total_upgrade_cost,
    upgrade_cost,
)
from nitro_rush.simulation import (
    DriverProfile,
    RaceContext,
    TrackType,
    estimate_finish_order,
    race_power,
    recommended_ai_power,
)


def test_upgrade_cost_progression():
    costs = UpgradeCosts(base_cost=500, growth_rate=1.2, max_level=10)
    assert upgrade_cost(0, costs) == 500
    assert upgrade_cost(1, costs) == 600
    assert upgrade_cost(2, costs) == 720


def test_total_upgrade_cost():
    costs = UpgradeCosts(base_cost=100, growth_rate=1.5, max_level=5)
    assert total_upgrade_cost(3, costs) == 475


def test_apply_upgrade():
    base = CarStats(180, 65, 70, 60)
    bonus = CarStats(1.5, 0.7, 0.5, 0.8)
    upgraded = apply_upgrade(base, level=4, per_level_bonus=bonus)
    assert upgraded.top_speed == 186.0
    assert upgraded.acceleration == 67.8
    assert upgraded.handling == 72.0
    assert upgraded.durability == 63.2


def test_estimate_races_per_day():
    assert estimate_races_per_day(avg_race_minutes=4, active_minutes_per_day=30) == 7


def test_recommended_race_reward_reasonable():
    reward = recommended_race_reward(avg_race_minutes=4)
    assert 200 <= reward <= 300


def test_progression_days_to_level():
    costs = UpgradeCosts(base_cost=500, growth_rate=1.15, max_level=10)
    reward = recommended_race_reward(avg_race_minutes=4, starter_costs=costs)
    days = progression_days_to_level(
        target_level=5,
        avg_race_minutes=4,
        reward_per_race=reward,
        costs=costs,
    )
    assert 1.5 <= days <= 2.5


def test_load_car_stats_and_average_score():
    cars = load_car_stats(Path("data/cars.json"))
    assert len(cars) == 8
    score = average_stat_score(cars.values())
    assert score > 95


def test_race_power_city_track():
    car = CarStats(top_speed=185, acceleration=70, handling=75, durability=60)
    ctx = RaceContext(track_type=TrackType.CITY, laps=2, weather_wet=False)
    driver = DriverProfile(drift_skill=0.7, consistency=0.8)
    power = race_power(car, ctx, driver)
    assert power > 100


def test_estimate_finish_order():
    cars = load_car_stats(Path("data/cars.json"))
    player = cars["nitro_zenith"]
    opponents = [v for k, v in cars.items() if k != "nitro_zenith"]
    ctx = RaceContext(track_type=TrackType.COASTAL, laps=2, weather_wet=False)
    driver = DriverProfile(drift_skill=0.6, consistency=0.7)
    rank = estimate_finish_order(player, opponents, ctx, driver)
    assert 1 <= rank <= 3


def test_recommended_ai_power():
    ai_target = recommended_ai_power([102.3, 104.7, 101.5], target_win_rate=0.55)
    assert 100 <= ai_target <= 110
