from dataclasses import dataclass
from decimal import Decimal
from typing import Optional


@dataclass(frozen=True)
class ReportReason:
    reason_id: int
    reason_code: str
    reason_title: str
    severity_weight: Decimal


@dataclass(frozen=True)
class ReportRequest:
    reporter_player_id: int
    reported_player_id: int
    reason_code: str
    match_id: Optional[int] = None
    description: Optional[str] = None


@dataclass(frozen=True)
class ReportResult:
    success: bool
    message: str
    report_id: Optional[int] = None