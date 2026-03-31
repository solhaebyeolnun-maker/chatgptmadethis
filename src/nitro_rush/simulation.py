from __future__ import annotations

from dataclasses import dataclass
from enum import Enum
from statistics import mean

from .balance import CarStats


class TrackType(str, Enum):
    CITY = "city"
    OFFROAD = "offroad"
    COASTAL = "coastal"


@dataclass(frozen=True)
class RaceContext:
    track_type: TrackType
    laps: int = 2
    weather_wet: bool = False


@dataclass(frozen=True)
class DriverProfile:
    drift_skill: float  # 0.0 ~ 1.0
    consistency: float  # 0.0 ~ 1.0


def _clamp01(value: float) -> float:
    return max(0.0, min(1.0, value))


def track_weight(track_type: TrackType) -> dict[str, float]:
    if track_type == TrackType.CITY:
        return {"top_speed": 0.30, "acceleration": 0.25, "handling": 0.30, "durability": 0.15}
    if track_type == TrackType.OFFROAD:
        return {"top_speed": 0.20, "acceleration": 0.20, "handling": 0.25, "durability": 0.35}
    return {"top_speed": 0.35, "acceleration": 0.30, "handling": 0.25, "durability": 0.10}


def race_power(stats: CarStats, ctx: RaceContext, driver: DriverProfile) -> float:
    weights = track_weight(ctx.track_type)
    base = (
        stats.top_speed * weights["top_speed"]
        + stats.acceleration * weights["acceleration"]
        + stats.handling * weights["handling"]
        + stats.durability * weights["durability"]
    )

    drift_bonus = _clamp01(driver.drift_skill) * (stats.handling * 0.05)
    consistency_bonus = _clamp01(driver.consistency) * 4.0
    wet_penalty = 0.0
    if ctx.weather_wet:
        wet_penalty = max(0.0, 6.0 - stats.handling * 0.04)

    lap_scale = 1.0 + (ctx.laps - 1) * 0.03
    return round((base + drift_bonus + consistency_bonus - wet_penalty) * lap_scale, 2)


def estimate_finish_order(
    player: CarStats,
    opponents: list[CarStats],
    ctx: RaceContext,
    player_driver: DriverProfile,
) -> int:
    """Return expected finishing position (1 is best)."""
    player_score = race_power(player, ctx, player_driver)
    opponent_scores = [
        race_power(car, ctx, DriverProfile(drift_skill=0.55, consistency=0.6)) for car in opponents
    ]
    better_count = sum(score > player_score for score in opponent_scores)
    return better_count + 1


def recommended_ai_power(player_history: list[float], target_win_rate: float = 0.55) -> float:
    """Simple dynamic difficulty target using historical race_power values."""
    if not player_history:
        raise ValueError("player_history must not be empty")
    if not 0.1 <= target_win_rate <= 0.9:
        raise ValueError("target_win_rate must be between 0.1 and 0.9")

    center = mean(player_history)
    # Higher target win-rate => lower AI power.
    adjustment = (0.6 - target_win_rate) * 12
    return round(center + adjustment, 2)
