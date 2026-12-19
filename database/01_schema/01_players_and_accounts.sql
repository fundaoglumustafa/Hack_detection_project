USE FpsAntiCheatDB;
GO

CREATE TABLE dbo.Players (
    PlayerId        INT IDENTITY(1,1)   NOT NULL,
    Username        NVARCHAR(50)        NOT NULL,
    Email           NVARCHAR(120)       NOT NULL,
    AccountStatus   NVARCHAR(20)        NOT NULL CONSTRAINT DF_Players_Status DEFAULT N'ACTIVE',
    TrustFactor     DECIMAL(5,2)        NOT NULL CONSTRAINT DF_Players_TrustFactor DEFAULT 100.00,
    RiskScore       DECIMAL(5,2)        NOT NULL CONSTRAINT DF_Players_RiskScore DEFAULT 0.00,
    CreatedAt       DATETIME2(0)        NOT NULL CONSTRAINT DF_Players_CreatedAt DEFAULT SYSUTCDATETIME(),
    LastLoginAt     DATETIME2(0)        NULL,

    CONSTRAINT PK_Players PRIMARY KEY (PlayerId),
    CONSTRAINT UQ_Players_Username UNIQUE (Username),
    CONSTRAINT UQ_Players_Email UNIQUE (Email),
    CONSTRAINT CK_Players_AccountStatus CHECK (AccountStatus IN (N'ACTIVE', N'UNDER_REVIEW', N'SUSPENDED', N'BANNED')),
    CONSTRAINT CK_Players_TrustFactor CHECK (TrustFactor BETWEEN 0.00 AND 100.00),
    CONSTRAINT CK_Players_RiskScore CHECK (RiskScore BETWEEN 0.00 AND 100.00)
);
GO

CREATE TABLE dbo.PlayerAccountLogs (
    LogId           BIGINT IDENTITY(1,1) NOT NULL,
    PlayerId        INT                  NOT NULL,
    IpAddress       VARCHAR(45)          NOT NULL,
    HardwareHash    CHAR(64)             NOT NULL,
    LoggedInAt      DATETIME2(0)         NOT NULL CONSTRAINT DF_PlayerAccountLogs_LoggedInAt DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_PlayerAccountLogs PRIMARY KEY (LogId),
    CONSTRAINT FK_PlayerAccountLogs_Players FOREIGN KEY (PlayerId) REFERENCES dbo.Players(PlayerId)
);
GO