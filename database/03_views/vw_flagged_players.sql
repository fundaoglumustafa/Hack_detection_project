USE FpsAntiCheatDB;
GO

CREATE OR ALTER VIEW dbo.vw_flagged_players
AS
WITH PendingQueue AS (
    SELECT
        PlayerId,
        MAX(PriorityLevel) AS MaxPriorityLevel,
        MIN(CreatedAt)     AS FirstQueuedAt,
        COUNT(*)           AS PendingQueueCount
    FROM dbo.ReviewQueue
    WHERE QueueStatus IN (N'PENDING', N'IN_PROGRESS')
    GROUP BY PlayerId
)
SELECT
    s.PlayerId,
    s.Username,
    s.AccountStatus,
    s.RiskScore,
    s.TrustFactor,
    s.MatchCount,
    s.KdRatio,
    s.AccuracyPercent,
    s.HeadshotPercent,
    s.AvgReactionTimeMs,
    s.TotalWallbangKills,
    s.TotalSmokeKills,
    s.OpenReports,
    s.TotalReports,
    ISNULL(q.MaxPriorityLevel, 0)  AS QueuePriority,
    ISNULL(q.PendingQueueCount, 0) AS PendingQueueCount,
    q.FirstQueuedAt
FROM dbo.vw_player_stats_summary s
LEFT JOIN PendingQueue q ON q.PlayerId = s.PlayerId
WHERE s.AccountStatus = N'UNDER_REVIEW'
   OR s.RiskScore >= 50.00
   OR s.OpenReports >= 3
   OR q.PendingQueueCount > 0;
GO