USE FpsAntiCheatDB;
GO

-- Haritalar tablosu
CREATE TABLE dbo.Maps (
    MapId       INT IDENTITY(1,1) NOT NULL,
    MapName     NVARCHAR(50)      NOT NULL,
    GameMode    NVARCHAR(30)      NOT NULL CONSTRAINT DF_Maps_GameMode DEFAULT N'COMPETITIVE',

    CONSTRAINT PK_Maps PRIMARY KEY (MapId),
    CONSTRAINT UQ_Maps_MapName UNIQUE (MapName)
);
GO

-- Maçlar tablosu
CREATE TABLE dbo.Matches (
    MatchId         INT IDENTITY(1,1) NOT NULL,
    MapId           INT               NOT NULL,
    StartedAt       DATETIME2(0)      NOT NULL,
    EndedAt         DATETIME2(0)      NULL,
    ServerRegion    NVARCHAR(20)      NOT NULL CONSTRAINT DF_Matches_Region DEFAULT N'EU-CENTRAL',

    CONSTRAINT PK_Matches PRIMARY KEY (MatchId),
    CONSTRAINT FK_Matches_Maps FOREIGN KEY (MapId) REFERENCES dbo.Maps(MapId),
    CONSTRAINT CK_Matches_Dates CHECK (EndedAt IS NULL OR EndedAt >= StartedAt)
);
GO

-- Maç içi tekil olaylar (ateş etme, isabet, kill, wallbang, smoke içi kill vb.)
CREATE TABLE dbo.MatchEvents (
    EventId             BIGINT IDENTITY(1,1) NOT NULL,
    MatchId             INT                  NOT NULL,
    ActorPlayerId       INT                  NOT NULL,
    TargetPlayerId      INT                  NULL,
    EventType           NVARCHAR(30)         NOT NULL,
    IsHeadshot          BIT                  NOT NULL CONSTRAINT DF_MatchEvents_IsHeadshot DEFAULT 0,
    IsWallbang          BIT                  NOT NULL CONSTRAINT DF_MatchEvents_IsWallbang DEFAULT 0,
    IsThroughSmoke      BIT                  NOT NULL CONSTRAINT DF_MatchEvents_IsThroughSmoke DEFAULT 0,
    DistanceMeters      DECIMAL(6,2)         NULL,
    ReactionTimeMs      INT                  NULL,
    FlickAngleDeg       DECIMAL(6,2)         NULL,
    OccurredAt          DATETIME2(3)         NOT NULL CONSTRAINT DF_MatchEvents_OccurredAt DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_MatchEvents PRIMARY KEY (EventId),
    CONSTRAINT FK_MatchEvents_Matches FOREIGN KEY (MatchId) REFERENCES dbo.Matches(MatchId),
    CONSTRAINT FK_MatchEvents_ActorPlayer FOREIGN KEY (ActorPlayerId) REFERENCES dbo.Players(PlayerId),
    CONSTRAINT FK_MatchEvents_TargetPlayer FOREIGN KEY (TargetPlayerId) REFERENCES dbo.Players(PlayerId),
    CONSTRAINT CK_MatchEvents_Type CHECK (EventType IN (N'KILL', N'ASSIST', N'DAMAGE', N'SHOT_FIRED', N'SHOT_HIT')),
    CONSTRAINT CK_MatchEvents_Distance CHECK (DistanceMeters IS NULL OR DistanceMeters >= 0),
    CONSTRAINT CK_MatchEvents_Reaction CHECK (ReactionTimeMs IS NULL OR ReactionTimeMs >= 0),
    CONSTRAINT CK_MatchEvents_Flick CHECK (FlickAngleDeg IS NULL OR FlickAngleDeg BETWEEN 0 AND 180)
);
GO