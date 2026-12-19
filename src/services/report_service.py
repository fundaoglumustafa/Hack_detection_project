from typing import List, Optional
import pyodbc

from src.database.player_repository import PlayerRepository
from src.database.report_repository import ReportRepository
from src.models.player import FlaggedPlayer, PlayerStats
from src.models.report import ReportReason, ReportRequest, ReportResult
from src.utils.logger import get_logger
from src.utils.validators import validate_report_inputs

logger = get_logger(__name__)


def _extract_sql_message(exc: pyodbc.Error) -> str:
    """pyodbc hata metninden SQL Server THROW mesajını sade biçimde ayıklar."""
    raw = str(exc)
    marker = "[SQL Server]"
    if marker in raw:
        return raw.split(marker)[-1].strip(" ()'\"")
    return "Veritabanı işlemi sırasında beklenmeyen bir hata oluştu."


class ReportService:
    """Oyuncu arama, rapor doğrulama ve MSSQL'e güvenli kayıt servisi."""

    def __init__(
        self,
        player_repo: Optional[PlayerRepository] = None,
        report_repo: Optional[ReportRepository] = None,
    ) -> None:
        self._player_repo = player_repo or PlayerRepository()
        self._report_repo = report_repo or ReportRepository()

    def get_reasons(self) -> List[ReportReason]:
        return self._report_repo.list_reasons()

    def find_player(self, player_id: int) -> Optional[PlayerStats]:
        return self._player_repo.get_player_stats(player_id)

    def get_flagged_players(self, limit: int = 50) -> List[FlaggedPlayer]:
        return self._player_repo.list_flagged_players(limit=limit)

    def submit_report(self, request: ReportRequest) -> ReportResult:
        try:
            cleaned_description = validate_report_inputs(
                reporter_player_id=request.reporter_player_id,
                reported_player_id=request.reported_player_id,
                reason_code=request.reason_code,
                description=request.description,
            )
            sanitized_request = ReportRequest(
                reporter_player_id=request.reporter_player_id,
                reported_player_id=request.reported_player_id,
                reason_code=request.reason_code.strip(),
                match_id=request.match_id,
                description=cleaned_description,
            )
            report_id = self._report_repo.submit_report(sanitized_request)
            logger.info(
                "Rapor kaydedildi | report_id=%s reporter=%s reported=%s reason=%s",
                report_id,
                sanitized_request.reporter_player_id,
                sanitized_request.reported_player_id,
                sanitized_request.reason_code,
            )
            return ReportResult(
                success=True,
                message=f"Raporunuz başarıyla kaydedildi (Rapor No: #{report_id}).",
                report_id=report_id,
            )
        except ValueError as exc:
            return ReportResult(success=False, message=str(exc))
        except pyodbc.Error as exc:
            logger.warning("Rapor MSSQL hatası: %s", exc)
            return ReportResult(success=False, message=_extract_sql_message(exc))