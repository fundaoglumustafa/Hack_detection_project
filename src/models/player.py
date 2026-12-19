from dataclasses import dataclass
from datetime import datetime
from decimal import Decimal
from typing import Optional


@dataclass(frozen=True)
class PlayerStats:
    player_id: int
    username: str
    account_status: str
    trust_factor: Decimal
    risk_score: Decimal
    match_count: int
    total_kills: int
    total_deaths: int
    kd_ratio: Optional[Decimal]
    accuracy_percent: Optional[Decimal]
    headshot_percent: Optional[Decimal]
    total_wallbang_kills: int
    total_smoke_kills: int
    total_snap_shots: int
    avg_reaction_time_ms: Optional[Decimal]
    max_flick_angle_deg: Optional[Decimal]
    total_reports: int
    open_reports: int
    last_login_at: Optional[datetime]


@dataclass(frozen=True)
class FlaggedPlayer:
    player_id: int
    username: str
    account_status: str
    risk_score: Decimal
    trust_factor: Decimal
    match_count: int
    kd_ratio: Optional[Decimal]
    accuracy_percent: Optional[Decimal]
    headshot_percent: Optional[Decimal]
    avg_reaction_time_ms: Optional[Decimal]
    total_wallbang_kills: int
    total_smoke_kills: int
    open_reports: int
    total_reports: int
    queue_priority: int
    pending_queue_count: int
    first_queued_at: Optional[datetime]