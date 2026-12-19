USE FpsAntiCheatDB;
GO

CREATE OR ALTER PROCEDURE dbo.sp_issue_ban
    @PlayerId       INT,
    @ReasonCode     NVARCHAR(30),
    @BanType        NVARCHAR(20),
    @DurationHours  INT = NULL,
    @IssuedBy       NVARCHAR(60) = N'SYSTEM',
    @Notes          NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Players WHERE PlayerId = @PlayerId)
        THROW 50020, N'Banlanacak oyuncu ID bulunamadı.', 1;

    IF @BanType NOT IN (N'TEMPORARY', N'PERMANENT')
        THROW 50021, N'BanType yalnızca TEMPORARY veya PERMANENT olabilir.', 1;

    IF @BanType = N'TEMPORARY' AND (@DurationHours IS NULL OR @DurationHours <= 0)
        THROW 50022, N'Geçici ban için pozitif bir DurationHours değeri gereklidir.', 1;

    DECLARE @ReasonId INT;
    SELECT @ReasonId = ReasonId
    FROM dbo.ReportReasons
    WHERE ReasonCode = @ReasonCode;

    IF @ReasonId IS NULL
        THROW 50023, N'Geçersiz ban nedeni kodu.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Bans WHERE PlayerId = @PlayerId AND IsActive = 1)
        THROW 50024, N'Bu oyuncunun zaten aktif bir ban kaydı bulunuyor.', 1;

    DECLARE @Now DATETIME2(0) = SYSUTCDATETIME();
    DECLARE @ExpiresAt DATETIME2(0) = CASE
        WHEN @BanType = N'TEMPORARY' THEN DATEADD(HOUR, @DurationHours, @Now)
        ELSE NULL
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.Bans (PlayerId, ReasonId, BanType, IsActive, IssuedBy, Notes, IssuedAt, ExpiresAt)
        VALUES (@PlayerId, @ReasonId, @BanType, 1, @IssuedBy, @Notes, @Now, @ExpiresAt);

        UPDATE dbo.Players
        SET AccountStatus = CASE WHEN @BanType = N'PERMANENT' THEN N'BANNED' ELSE N'SUSPENDED' END,
            TrustFactor   = 0.00
        WHERE PlayerId = @PlayerId;

        UPDATE dbo.PlayerReports
        SET ReportStatus = N'RESOLVED_BANNED'
        WHERE ReportedPlayerId = @PlayerId
          AND ReportStatus IN (N'OPEN', N'IN_REVIEW');

        UPDATE dbo.ReviewQueue
        SET QueueStatus = N'CLOSED',
            ReviewedAt  = @Now
        WHERE PlayerId = @PlayerId
          AND QueueStatus IN (N'PENDING', N'IN_PROGRESS');

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO