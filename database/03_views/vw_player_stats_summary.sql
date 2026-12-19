USE FpsAntiCheatDB;
GO

CREATE OR ALTER VIEW dbo.vw_player_stats_summary
AS
WITH TelemetryAgg AS (
    SELECT
        PlayerId,
        COUNT(*)                                    AS MatchCount,
        SUM(Kills)                                  AS TotalKills,
        SUM(Deaths)                                 AS TotalDeaths,
        SUM(TotalShots)                             AS TotalShots,
        SUM(ShotsHit)                               AS TotalHits,
        SUM(Headshots)                              AS TotalHeadshots,
        SUM(WallbangKills)                          AS TotalWallbangKills,
        SUM(SmokeKills)                             AS TotalSmokeKills,
        SUM(SnapShotCount)                          AS TotalSnapShots,
        AVG(AvgReactionTimeMs)                      AS AvgReactionTimeMs,
        MAX(MaxFlickAngleDeg)                       AS MaxFlickAngleDeg,
        AVG(MatchSuspicionScore)                    AS AvgSuspicionScore
    FROM dbo.PlayerTelemetry
    GROUP BY PlayerId
),
ReportAgg AS (
    SELECT
        ReportedPlayerId AS PlayerId,
        COUNT(*)                                                        AS TotalReports,
        SUM(CASE WHEN ReportStatus IN (N'OPEN', N'IN_REVIEW') THEN 1 ELSE 0 END) AS OpenReports
    FROM dbo.PlayerReports
    GROUP BY ReportedPlayerId
)
SELECT
    p.PlayerId,
    p.Username,
    p.AccountStatus,
    p.TrustFactor,
    p.RiskScore,
    ISNULL(t.MatchCount, 0)         AS MatchCount,
    ISNULL(t.TotalKills, 0)         AS TotalKills,
    ISNULL(t.TotalDeaths, 0)        AS TotalDeaths,
    CAST(
        ISNULL(t.TotalKills, 0) * 1.0 / NULLIF(t.TotalDeaths, 0)
        AS DECIMAL(6,2)
    )                               AS KdRatio,
    CAST(
        ISNULL(t.TotalHits, 0) * 100.0 / NULLIF(t.TotalShots, 0)
        AS DECIMAL(5,2)
    )                               AS AccuracyPercent,
    CAST(
        ISNULL(t.TotalHeadshots, 0) * 100.0 / NULLIF(t.TotalHits, 0)
        AS DECIMAL(5,2)
    )                               AS HeadshotPercent,
    ISNULL(t.TotalWallbangKills, 0) AS TotalWallbangKills,
    ISNULL(t.TotalSmokeKills, 0)    AS TotalSmokeKills,
    ISNULL(t.TotalSnapShots, 0)     AS TotalSnapShots,
    CAST(t.AvgReactionTimeMs AS DECIMAL(7,2)) AS AvgReactionTimeMs,
    t.MaxFlickAngleDeg,
    ISNULL(r.TotalReports, 0)       AS TotalReports,
    ISNULL(r.OpenReports, 0)        AS OpenReports,
    p.LastLoginAt
FROM dbo.Players p
LEFT JOIN TelemetryAgg t ON t.PlayerId = p.PlayerId
LEFT JOIN ReportAgg r    ON r.PlayerId = p.PlayerId;
GO