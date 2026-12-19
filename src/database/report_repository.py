from typing import List

from src.database.connection import get_connection
from src.models.report import ReportReason, ReportRequest


class ReportRepository:
    """Şikayet kategorileri ve oyuncu raporlama işlemleri için MSSQL erişim katmanı."""

    def list_reasons(self) -> List[ReportReason]:
        query = """
            SELECT ReasonId, ReasonCode, ReasonTitle, SeverityWeight
            FROM dbo.ReportReasons
            ORDER BY SeverityWeight DESC, ReasonTitle ASC;
        """
        with get_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(query)
            return [
                ReportReason(
                    reason_id=row.ReasonId,
                    reason_code=row.ReasonCode,
                    reason_title=row.ReasonTitle,
                    severity_weight=row.SeverityWeight,
                )
                for row in cursor.fetchall()
            ]

    def submit_report(self, request: ReportRequest) -> int:
        query = """
            SET NOCOUNT ON;
            DECLARE @NewReportId BIGINT;
            EXEC dbo.sp_submit_report
                @ReporterPlayerId = ?,
                @ReportedPlayerId = ?,
                @ReasonCode = ?,
                @MatchId = ?,
                @Description = ?,
                @NewReportId = @NewReportId OUTPUT;
            SELECT @NewReportId;
        """
        with get_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(
                query,
                (
                    request.reporter_player_id,
                    request.reported_player_id,
                    request.reason_code,
                    request.match_id,
                    request.description,
                ),
            )
            row = cursor.fetchone()
            conn.commit()
            return int(row[0])

    def list_reports_for_player(self, reported_player_id: int, limit: int = 20) -> List[dict]:
        query = """
            SELECT TOP (?)
                pr.ReportId,
                pr.ReporterPlayerId,
                pr.MatchId,
                rr.ReasonTitle,
                pr.Description,
                pr.ReportStatus,
                pr.CreatedAt
            FROM dbo.PlayerReports pr
            INNER JOIN dbo.ReportReasons rr ON rr.ReasonId = pr.ReasonId
            WHERE pr.ReportedPlayerId = ?
            ORDER BY pr.CreatedAt DESC;
        """
        with get_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(query, (limit, reported_player_id))
            return [
                {
                    "report_id": row.ReportId,
                    "reporter_player_id": row.ReporterPlayerId,
                    "match_id": row.MatchId,
                    "reason_title": row.ReasonTitle,
                    "description": row.Description,
                    "status": row.ReportStatus,
                    "created_at": row.CreatedAt,
                }
                for row in cursor.fetchall()
            ]