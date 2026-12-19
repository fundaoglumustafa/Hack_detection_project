USE FpsAntiCheatDB;
GO

-- Hile / şikayet kategorileri
CREATE TABLE dbo.ReportReasons (
    ReasonId        INT IDENTITY(1,1) NOT NULL,
    ReasonCode      NVARCHAR(30)      NOT NULL,
    ReasonTitle     NVARCHAR(80)      NOT NULL,
    SeverityWeight  DECIMAL(4,2)      NOT NULL CONSTRAINT DF_ReportReasons_Weight DEFAULT 1.00,

    CONSTRAINT PK_ReportReasons PRIMARY KEY (ReasonId),
    CONSTRAINT UQ_ReportReasons_Code UNIQUE (ReasonCode),
    CONSTRAINT CK_ReportReasons_Weight CHECK (SeverityWeight > 0)
);
GO

-- Python arayüzünden gönderilen oyuncu raporları
CREATE TABLE dbo.PlayerReports (
    ReportId            BIGINT IDENTITY(1,1) NOT NULL,
    ReporterPlayerId    INT                  NOT NULL,
    ReportedPlayerId    INT                  NOT NULL,
    MatchId             INT                  NULL,
    ReasonId            INT                  NOT NULL,
    Description         NVARCHAR(500)        NULL,
    ReportStatus        NVARCHAR(20)         NOT NULL CONSTRAINT DF_PlayerReports_Status DEFAULT N'OPEN',
    CreatedAt           DATETIME2(0)         NOT NULL CONSTRAINT DF_PlayerReports_CreatedAt DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_PlayerReports PRIMARY KEY (ReportId),
    CONSTRAINT FK_PlayerReports_Reporter FOREIGN KEY (ReporterPlayerId) REFERENCES dbo.Players(PlayerId),
    CONSTRAINT FK_PlayerReports_Reported FOREIGN KEY (ReportedPlayerId) REFERENCES dbo.Players(PlayerId),
    CONSTRAINT FK_PlayerReports_Match FOREIGN KEY (MatchId) REFERENCES dbo.Matches(MatchId),
    CONSTRAINT FK_PlayerReports_Reason FOREIGN KEY (ReasonId) REFERENCES dbo.ReportReasons(ReasonId),
    CONSTRAINT CK_PlayerReports_NotSelf CHECK (ReporterPlayerId <> ReportedPlayerId),
    CONSTRAINT CK_PlayerReports_Status CHECK (ReportStatus IN (N'OPEN', N'IN_REVIEW', N'RESOLVED_CLEAN', N'RESOLVED_BANNED', N'DISMISSED'))
);
GO

-- Şüpheli oyuncu inceleme kuyruğu
CREATE TABLE dbo.ReviewQueue (
    QueueId         BIGINT IDENTITY(1,1) NOT NULL,
    PlayerId        INT                  NOT NULL,
    TriggerSource   NVARCHAR(30)         NOT NULL,
    PriorityLevel   TINYINT              NOT NULL CONSTRAINT DF_ReviewQueue_Priority DEFAULT 2,
    QueueStatus     NVARCHAR(20)         NOT NULL CONSTRAINT DF_ReviewQueue_Status DEFAULT N'PENDING',
    CreatedAt       DATETIME2(0)         NOT NULL CONSTRAINT DF_ReviewQueue_CreatedAt DEFAULT SYSUTCDATETIME(),
    ReviewedAt      DATETIME2(0)         NULL,

    CONSTRAINT PK_ReviewQueue PRIMARY KEY (QueueId),
    CONSTRAINT FK_ReviewQueue_Players FOREIGN KEY (PlayerId) REFERENCES dbo.Players(PlayerId),
    CONSTRAINT CK_ReviewQueue_Source CHECK (TriggerSource IN (N'REPORT_THRESHOLD', N'TELEMETRY_ANOMALY', N'MANUAL')),
    CONSTRAINT CK_ReviewQueue_Priority CHECK (PriorityLevel BETWEEN 1 AND 5),
    CONSTRAINT CK_ReviewQueue_Status CHECK (QueueStatus IN (N'PENDING', N'IN_PROGRESS', N'CLOSED'))
);
GO

-- Ban kayıtları
CREATE TABLE dbo.Bans (
    BanId           BIGINT IDENTITY(1,1) NOT NULL,
    PlayerId        INT                  NOT NULL,
    ReasonId        INT                  NOT NULL,
    BanType         NVARCHAR(20)         NOT NULL,
    IsActive        BIT                  NOT NULL CONSTRAINT DF_Bans_IsActive DEFAULT 1,
    IssuedBy        NVARCHAR(60)         NOT NULL CONSTRAINT DF_Bans_IssuedBy DEFAULT N'SYSTEM',
    Notes           NVARCHAR(500)        NULL,
    IssuedAt        DATETIME2(0)         NOT NULL CONSTRAINT DF_Bans_IssuedAt DEFAULT SYSUTCDATETIME(),
    ExpiresAt       DATETIME2(0)         NULL,

    CONSTRAINT PK_Bans PRIMARY KEY (BanId),
    CONSTRAINT FK_Bans_Players FOREIGN KEY (PlayerId) REFERENCES dbo.Players(PlayerId),
    CONSTRAINT FK_Bans_Reason FOREIGN KEY (ReasonId) REFERENCES dbo.ReportReasons(ReasonId),
    CONSTRAINT CK_Bans_Type CHECK (BanType IN (N'TEMPORARY', N'PERMANENT')),
    CONSTRAINT CK_Bans_Expiry CHECK (
        (BanType = N'PERMANENT' AND ExpiresAt IS NULL)
        OR (BanType = N'TEMPORARY' AND ExpiresAt IS NOT NULL AND ExpiresAt > IssuedAt)
    )
);
GO

-- Ban değişiklik geçmişi (trigger ile doldurulacak bağımsız audit tablosu)
CREATE TABLE dbo.BanAuditLogs (
    AuditId         BIGINT IDENTITY(1,1) NOT NULL,
    BanId           BIGINT               NOT NULL,
    PlayerId        INT                  NOT NULL,
    ActionType      NVARCHAR(20)         NOT NULL,
    OldIsActive     BIT                  NULL,
    NewIsActive     BIT                  NOT NULL,
    LoggedAt        DATETIME2(0)         NOT NULL CONSTRAINT DF_BanAuditLogs_LoggedAt DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_BanAuditLogs PRIMARY KEY (AuditId)
);
GO