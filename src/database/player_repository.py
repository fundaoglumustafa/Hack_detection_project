from typing import List, Optional

from src.database.connection import get_connection
from src.models.player import FlaggedPlayer, PlayerStats


class PlayerRepository:
    """Oyuncu istatistikleri ve şüpheli oyuncu listesi için MSSQL erişim katmanı."""

    def get_player_stats(self, player_id: int) -> Optional[PlayerStats]:
        query = """
            SELECT
                PlayerId, Username, AccountStatus, TrustFactor, RiskScore,
                MatchCount, TotalKills, TotalDeaths, KdRatio, AccuracyPercent,
                HeadshotPercent, TotalWallbangKills, TotalSmokeKills,
                TotalSnapShots, AvgReactionTimeMs, MaxFlickAngleDeg,
                TotalReports, OpenReports, LastLoginAt
            FROM dbo.vw_player_stats_summary
            WHERE PlayerId = ?;
        """
        with get_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(query, (player_id,))
            row = cursor.fetchone()
            if not row:
                return None

            return PlayerStats(
                player_id=row.PlayerId,
                username=row.Username,
                account_status=row.AccountStatus,
                trust_factor=row.TrustFactor,
                risk_score=row.RiskScore,
                match_count=row.MatchCount,
                total_kills=row.TotalKills,
                total_deaths=row.TotalDeaths,
                kd_ratio=row.KdRatio,
                accuracy_percent=row.AccuracyPercent,
                headshot_percent=row.HeadshotPercent,
                total_wallbang_kills=row.TotalWallbangKills,
                total_smoke_kills=row.TotalSmokeKills,
                total_snap_shots=row.TotalSnapShots,
                avg_reaction_time_ms=row.AvgReactionTimeMs,
                max_flick_angle_deg=row.MaxFlickAngleDeg,
                total_reports=row.TotalReports,
                open_reports=row.OpenReports,
                last_login_at=row.LastLoginAt,
            )

    def list_flagged_players(self, limit: int = 50) -> List[FlaggedPlayer]:
        query = """
            SELECT TOP (?)
                PlayerId, Username, AccountStatus, RiskScore, TrustFactor,
                MatchCount, KdRatio, AccuracyPercent, HeadshotPercent,
                AvgReactionTimeMs, TotalWallbangKills, TotalSmokeKills,
                OpenReports, TotalReports, QueuePriority, PendingQueueCount,
                FirstQueuedAt
            FROM dbo.vw_flagged_players
            ORDER BY QueuePriority DESC, RiskScore DESC, OpenReports DESC;
        """
        with get_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(query, (limit,))
            rows = cursor.fetchall()

            return [
                FlaggedPlayer(
                    player_id=row.PlayerId,
                    username=row.Username,
                    account_status=row.AccountStatus,
                    risk_score=row.RiskScore,
                    trust_factor=row.TrustFactor,
                    match_count=row.MatchCount,
                    kd_ratio=row.KdRatio,
                    accuracy_percent=row.AccuracyPercent,
                    headshot_percent=row.HeadshotPercent,
                    avg_reaction_time_ms=row.AvgReactionTimeMs,
                    total_wallbang_kills=row.TotalWallbangKills,
                    total_smoke_kills=row.TotalSmokeKills,
                    open_reports=row.OpenReports,
                    total_reports=row.TotalReports,
                    queue_priority=row.QueuePriority,
                    pending_queue_count=row.PendingQueueCount,
                    first_queued_at=row.FirstQueuedAt,
                )
                for row in rows
            ]