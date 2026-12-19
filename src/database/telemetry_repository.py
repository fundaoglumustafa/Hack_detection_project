from decimal import Decimal
from typing import List

from src.database.connection import get_connection


class TelemetryRepository:
    """Oyuncu telemetri geçmişi ve risk değerlendirme prosedürü erişim katmanı."""

    def get_recent_telemetry(self, player_id: int, limit: int = 10) -> List[dict]:
        query = """
            SELECT TOP (?)
                MatchId, Kills, Deaths, TotalShots, ShotsHit, Headshots,
                WallbangKills, SmokeKills, AvgReactionTimeMs,
                MaxFlickAngleDeg, SnapShotCount, MatchSuspicionScore, RecordedAt
            FROM dbo.PlayerTelemetry
            WHERE PlayerId = ?
            ORDER BY RecordedAt DESC;
        """
        with get_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(query, (limit, player_id))
            return [
                {
                    "match_id": row.MatchId,
                    "kills": row.Kills,
                    "deaths": row.Deaths,
                    "total_shots": row.TotalShots,
                    "shots_hit": row.ShotsHit,
                    "headshots": row.Headshots,
                    "wallbang_kills": row.WallbangKills,
                    "smoke_kills": row.SmokeKills,
                    "avg_reaction_time_ms": row.AvgReactionTimeMs,
                    "max_flick_angle_deg": row.MaxFlickAngleDeg,
                    "snap_shot_count": row.SnapShotCount,
                    "match_suspicion_score": row.MatchSuspicionScore,
                    "recorded_at": row.RecordedAt,
                }
                for row in cursor.fetchall()
            ]

    def evaluate_player_cheat(self, player_id: int) -> Decimal:
        query = """
            SET NOCOUNT ON;
            DECLARE @Score DECIMAL(5,2);
            EXEC dbo.sp_evaluate_player_cheat
                @PlayerId = ?,
                @CalculatedScore = @Score OUTPUT;
            SELECT @Score;
        """
        with get_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(query, (player_id,))
            row = cursor.fetchone()
            conn.commit()
            return Decimal(str(row[0]))