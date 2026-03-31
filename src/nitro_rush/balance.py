from __future__ import annotations

import json
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable


@dataclass(frozen=True)
class CarStats:
    top_speed: float
    acceleration: float
    handling: float
    durability: float


@dataclass(frozen=True)
class UpgradeCosts:
    base_cost: int
    growth_rate: float
    max_level: int


@dataclass(frozen=True)
class EconomyConfig:
    avg_race_minutes: float
    active_minutes_per_day: int
    target_upgrades_per_day: int


def upgrade_cost(level: int, costs: UpgradeCosts) -> int:
    """Return the credit cost for the next level.

    Level is 0-indexed (0 means buying level 1).
    """
    if level < 0:
        raise ValueError("level must be >= 0")
    if level >= costs.max_level:
        raise ValueError("level reached max_level")

    return int(round(costs.base_cost * (costs.growth_rate**level)))


def total_upgrade_cost(target_level: int, costs: UpgradeCosts) -> int:
    """Sum the costs from level 0 to target_level - 1."""
    if target_level < 0:
        raise ValueError("target_level must be >= 0")
    if target_level > costs.max_level:
        raise ValueError("target_level must be <= max_level")
    return sum(upgrade_cost(level, costs) for level in range(target_level))


def apply_upgrade(base: CarStats, level: int, per_level_bonus: CarStats) -> CarStats:
    """Apply linear per-level stat increases."""
    if level < 0:
        raise ValueError("level must be >= 0")

    return CarStats(
        top_speed=base.top_speed + per_level_bonus.top_speed * level,
        acceleration=base.acceleration + per_level_bonus.acceleration * level,
        handling=base.handling + per_level_bonus.handling * level,
        durability=base.durability + per_level_bonus.durability * level,
    )


def estimate_races_per_day(avg_race_minutes: float, active_minutes_per_day: int = 30) -> int:
    if avg_race_minutes <= 0:
        raise ValueError("avg_race_minutes must be > 0")
    if active_minutes_per_day <= 0:
        raise ValueError("active_minutes_per_day must be > 0")
    return max(1, int(active_minutes_per_day / avg_race_minutes))


def recommended_race_reward(
    avg_race_minutes: float,
    target_upgrades_per_day: int = 3,
    active_minutes_per_day: int = 30,
    starter_costs: UpgradeCosts | None = None,
) -> int:
    """Return a recommended per-race credit reward."""
    if target_upgrades_per_day <= 0:
        raise ValueError("target_upgrades_per_day must be > 0")

    races_per_day = estimate_races_per_day(avg_race_minutes, active_minutes_per_day)
    costs = starter_costs or UpgradeCosts(base_cost=500, growth_rate=1.15, max_level=10)
    daily_budget_needed = total_upgrade_cost(target_upgrades_per_day, costs)
    return max(50, int(round(daily_budget_needed / races_per_day)))


def progression_days_to_level(
    target_level: int,
    avg_race_minutes: float,
    reward_per_race: int,
    costs: UpgradeCosts,
    active_minutes_per_day: int = 30,
) -> float:
    """Estimate days needed to reach `target_level` from 0."""
    if reward_per_race <= 0:
        raise ValueError("reward_per_race must be > 0")

    total_cost = total_upgrade_cost(target_level, costs)
    races_per_day = estimate_races_per_day(avg_race_minutes, active_minutes_per_day)
    daily_income = races_per_day * reward_per_race
    return round(total_cost / daily_income, 2)


def load_car_stats(path: str | Path) -> dict[str, CarStats]:
    """Load car definitions from JSON and map id -> CarStats."""
    data = json.loads(Path(path).read_text(encoding="utf-8"))
    cars: dict[str, CarStats] = {}

    for entry in data:
        car_id = entry["id"]
        stats = entry["stats"]
        cars[car_id] = CarStats(
            top_speed=float(stats["top_speed"]),
            acceleration=float(stats["acceleration"]),
            handling=float(stats["handling"]),
            durability=float(stats["durability"]),
        )

    return cars


def average_stat_score(cars: Iterable[CarStats]) -> float:
    """Simple aggregate score used for sanity checks during balancing."""
    cars = list(cars)
    if not cars:
        raise ValueError("cars must not be empty")

    total = 0.0
    for car in cars:
        total += car.top_speed * 0.35
        total += car.acceleration * 0.25
        total += car.handling * 0.25
        total += car.durability * 0.15
    return round(total / len(cars), 2)
