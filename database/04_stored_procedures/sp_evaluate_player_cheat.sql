USE FpsAntiCheatDB;
GO

CREATE OR ALTER PROCEDURE dbo.sp_evaluate_player_cheat
    @PlayerId           INT,
    @CalculatedScore    DECIMAL(5,2) = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Players WHERE PlayerId = @PlayerId)
        THROW 50010, N'Değerlendirilecek oyuncu ID bulunamadı.', 1;

    DECLARE @CurrentStatus NVARCHAR(20);
    SELECT @CurrentStatus = AccountStatus
    FROM dbo.Players
    WHERE PlayerId = @PlayerId;

    SET @CalculatedScore = dbo.fn_calculate_risk_score(@PlayerId);

    DECLARE @NewTrustFactor DECIMAL(5,2) = 100.00 - (@CalculatedScore * 0.80);
    IF @NewTrustFactor < 0.00   SET @NewTrustFactor = 0.00;
    IF @NewTrustFactor > 100.00 SET @NewTrustFactor = 100.00;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE dbo.Players
        SET RiskScore   = @CalculatedScore,
            TrustFactor = @NewTrustFactor,
            AccountStatus = CASE
                WHEN @CurrentStatus = N'BANNED' THEN N'BANNED'
                WHEN @CalculatedScore >= 65.00 AND @CurrentStatus = N'ACTIVE' THEN N'UNDER_REVIEW'
                ELSE @CurrentStatus
            END
        WHERE PlayerId = @PlayerId;

        -- Risk eşiği aşıldıysa ve aktif inceleme kaydı yoksa kuyruğa ekle
        IF @CalculatedScore >= 65.00
           AND @CurrentStatus <> N'BANNED'
           AND NOT EXISTS (
               SELECT 1
               FROM dbo.ReviewQueue
               WHERE PlayerId = @PlayerId
                 AND QueueStatus IN (N'PENDING', N'IN_PROGRESS')
           )
        BEGIN
            INSERT INTO dbo.ReviewQueue (PlayerId, TriggerSource, PriorityLevel, QueueStatus)
            VALUES (
                @PlayerId,
                N'TELEMETRY_ANOMALY',
                CASE WHEN @CalculatedScore >= 85.00 THEN 5 ELSE 4 END,
                N'PENDING'
            );
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO