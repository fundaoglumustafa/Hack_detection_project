USE FpsAntiCheatDB;
GO

CREATE OR ALTER PROCEDURE dbo.sp_submit_report
    @ReporterPlayerId   INT,
    @ReportedPlayerId   INT,
    @ReasonCode         NVARCHAR(30),
    @MatchId            INT = NULL,
    @Description        NVARCHAR(500) = NULL,
    @NewReportId        BIGINT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @ReporterPlayerId = @ReportedPlayerId
        THROW 50001, N'Oyuncu kendisini raporlayamaz.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Players WHERE PlayerId = @ReporterPlayerId)
        THROW 50002, N'Raporlayan oyuncu ID bulunamadı.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Players WHERE PlayerId = @ReportedPlayerId)
        THROW 50003, N'Raporlanan oyuncu ID bulunamadı.', 1;

    IF @MatchId IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Matches WHERE MatchId = @MatchId)
        THROW 50004, N'Belirtilen maç ID bulunamadı.', 1;

    DECLARE @ReasonId INT;
    SELECT @ReasonId = ReasonId
    FROM dbo.ReportReasons
    WHERE ReasonCode = @ReasonCode;

    IF @ReasonId IS NULL
        THROW 50005, N'Geçersiz rapor nedeni kodu.', 1;

    -- Son 24 saat içinde aynı oyuncudan aynı hedefe mükerrer rapor engeli
    IF EXISTS (
        SELECT 1
        FROM dbo.PlayerReports
        WHERE ReporterPlayerId = @ReporterPlayerId
          AND ReportedPlayerId = @ReportedPlayerId
          AND CreatedAt >= DATEADD(HOUR, -24, SYSUTCDATETIME())
          AND ReportStatus IN (N'OPEN', N'IN_REVIEW')
    )
        THROW 50006, N'Bu oyuncu için son 24 saat içinde zaten açık bir raporunuz bulunuyor.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.PlayerReports (
            ReporterPlayerId,
            ReportedPlayerId,
            MatchId,
            ReasonId,
            Description,
            ReportStatus
        )
        VALUES (
            @ReporterPlayerId,
            @ReportedPlayerId,
            @MatchId,
            @ReasonId,
            NULLIF(LTRIM(RTRIM(@Description)), N''),
            N'OPEN'
        );

        SET @NewReportId = SCOPE_IDENTITY();

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO