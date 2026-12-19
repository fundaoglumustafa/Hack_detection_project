USE FpsAntiCheatDB;
GO

-- Oyuncu risk ve durum sorgularını hızlandırmak için
CREATE INDEX IX_Players_Status_RiskScore
    ON dbo.Players (AccountStatus, RiskScore DESC);

-- Raporlama ve inceleme sorguları için
CREATE INDEX IX_PlayerReports_Reported_CreatedAt
    ON dbo.PlayerReports (ReportedPlayerId, CreatedAt DESC)
    INCLUDE (ReasonId, ReportStatus);

CREATE INDEX IX_PlayerReports_Status
    ON dbo.PlayerReports (ReportStatus)
    WHERE ReportStatus IN (N'OPEN', N'IN_REVIEW');

-- Telemetri ve maç olay sorguları için
CREATE INDEX IX_PlayerTelemetry_Player_RecordedAt
    ON dbo.PlayerTelemetry (PlayerId, RecordedAt DESC)
    INCLUDE (MatchSuspicionScore, Headshots, TotalShots, AvgReactionTimeMs);

CREATE INDEX IX_MatchEvents_Match_Actor
    ON dbo.MatchEvents (MatchId, ActorPlayerId, EventType);

-- İnceleme kuyruğu ve aktif ban sorguları için
CREATE INDEX IX_ReviewQueue_Pending
    ON dbo.ReviewQueue (QueueStatus, PriorityLevel DESC, CreatedAt ASC)
    WHERE QueueStatus = N'PENDING';

CREATE INDEX IX_Bans_ActivePlayer
    ON dbo.Bans (PlayerId, IsActive)
    WHERE IsActive = 1;
GO