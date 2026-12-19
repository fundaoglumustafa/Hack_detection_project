USE FpsAntiCheatDB;
GO

CREATE TABLE dbo.PlayerTelemetry (
    TelemetryId         BIGINT IDENTITY(1,1) NOT NULL,
    MatchId             INT                  NOT NULL,
    PlayerId            INT                  NOT NULL,
    Kills               INT                  NOT NULL CONSTRAINT DF_Telemetry_Kills DEFAULT 0,
    Deaths              INT                  NOT NULL CONSTRAINT DF_Telemetry_Deaths DEFAULT 0,
    TotalShots          INT                  NOT NULL CONSTRAINT DF_Telemetry_TotalShots DEFAULT 0,
    ShotsHit            INT                  NOT NULL CONSTRAINT DF_Telemetry_ShotsHit DEFAULT 0,
    Headshots           INT                  NOT NULL CONSTRAINT DF_Telemetry_Headshots DEFAULT 0,
    WallbangKills       INT                  NOT NULL CONSTRAINT DF_Telemetry_Wallbang DEFAULT 0,
    SmokeKills          INT                  NOT NULL CONSTRAINT DF_Telemetry_Smoke DEFAULT 0,
    AvgReactionTimeMs   DECIMAL(7,2)         NULL,
    MaxFlickAngleDeg    DECIMAL(6,2)         NULL,
    SnapShotCount       INT                  NOT NULL CONSTRAINT DF_Telemetry_SnapShots DEFAULT 0,
    MatchSuspicionScore DECIMAL(5,2)         NOT NULL CONSTRAINT DF_Telemetry_Suspicion DEFAULT 0.00,
    RecordedAt          DATETIME2(0)         NOT NULL CONSTRAINT DF_Telemetry_RecordedAt DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_PlayerTelemetry PRIMARY KEY (TelemetryId),
    CONSTRAINT UQ_PlayerTelemetry_MatchPlayer UNIQUE (MatchId, PlayerId),
    CONSTRAINT FK_PlayerTelemetry_Matches FOREIGN KEY (MatchId) REFERENCES dbo.Matches(MatchId),
    CONSTRAINT FK_PlayerTelemetry_Players FOREIGN KEY (PlayerId) REFERENCES dbo.Players(PlayerId),
    CONSTRAINT CK_PlayerTelemetry_Shots CHECK (ShotsHit <= TotalShots AND Headshots <= ShotsHit),
    CONSTRAINT CK_PlayerTelemetry_NonNegative CHECK (
        Kills >= 0 AND Deaths >= 0 AND TotalShots >= 0 AND ShotsHit >= 0
        AND Headshots >= 0 AND WallbangKills >= 0 AND SmokeKills >= 0 AND SnapShotCount >= 0
    ),
    CONSTRAINT CK_PlayerTelemetry_Suspicion CHECK (MatchSuspicionScore BETWEEN 0.00 AND 100.00)
);
GO