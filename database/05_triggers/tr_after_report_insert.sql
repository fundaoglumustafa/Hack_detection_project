USE FpsAntiCheatDB;
GO

CREATE OR ALTER TRIGGER dbo.tr_after_report_insert
ON dbo.PlayerReports
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Etkilenen oyuncuların risk skorunu güncelle
    UPDATE p
    SET p.RiskScore = dbo.fn_calculate_risk_score(p.PlayerId)
    FROM dbo.Players p
    INNER JOIN (
        SELECT DISTINCT ReportedPlayerId
        FROM inserted
    ) i ON i.ReportedPlayerId = p.PlayerId;

    -- Açık rapor sayısı >= 3 olan ve henüz incelemede/banlı olmayan oyuncuları kuyruğa al
    ;WITH ThresholdPlayers AS (
        SELECT
            pr.ReportedPlayerId AS PlayerId,
            COUNT(*)            AS OpenReportCount
        FROM dbo.PlayerReports pr
        INNER JOIN (
            SELECT DISTINCT ReportedPlayerId
            FROM inserted
        ) i ON i.ReportedPlayerId = pr.ReportedPlayerId
        INNER JOIN dbo.Players p ON p.PlayerId = pr.ReportedPlayerId
        WHERE pr.ReportStatus IN (N'OPEN', N'IN_REVIEW')
          AND p.AccountStatus <> N'BANNED'
        GROUP BY pr.ReportedPlayerId
        HAVING COUNT(*) >= 3
    )
    INSERT INTO dbo.ReviewQueue (PlayerId, TriggerSource, PriorityLevel, QueueStatus)
    SELECT
        tp.PlayerId,
        N'REPORT_THRESHOLD',
        CASE WHEN tp.OpenReportCount >= 5 THEN 4 ELSE 3 END,
        N'PENDING'
    FROM ThresholdPlayers tp
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.ReviewQueue rq
        WHERE rq.PlayerId = tp.PlayerId
          AND rq.QueueStatus IN (N'PENDING', N'IN_PROGRESS')
    );

    -- Kuyruğa alınan ACTIVE oyuncuları UNDER_REVIEW durumuna çek
    UPDATE p
    SET p.AccountStatus = N'UNDER_REVIEW'
    FROM dbo.Players p
    INNER JOIN (
        SELECT DISTINCT ReportedPlayerId
        FROM inserted
    ) i ON i.ReportedPlayerId = p.PlayerId
    INNER JOIN dbo.ReviewQueue rq ON rq.PlayerId = p.PlayerId
    WHERE p.AccountStatus = N'ACTIVE'
      AND rq.QueueStatus = N'PENDING';
END;
GO