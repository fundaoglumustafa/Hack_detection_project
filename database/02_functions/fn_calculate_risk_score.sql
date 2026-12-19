USE FpsAntiCheatDB;
GO

CREATE OR ALTER FUNCTION dbo.fn_calculate_risk_score (@PlayerId INT)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @Score DECIMAL(7,2) = 0.00;

    DECLARE @HeadshotRate     DECIMAL(6,4) = 0.0;
    DECLARE @AvgReactionMs    DECIMAL(7,2) = NULL;
    DECLARE @WallbangAndSmoke INT = 0;
    DECLARE @SnapShots        INT = 0;
    DECLARE @WeightedReports  DECIMAL(7,2) = 0.0;

    -- Telemetri özetini al
    SELECT
        @HeadshotRate = CASE
            WHEN SUM(ShotsHit) > 0 THEN CAST(SUM(Headshots) AS DECIMAL(10,4)) / SUM(ShotsHit)
            ELSE 0.0
        END,
        @AvgReactionMs    = AVG(AvgReactionTimeMs),
        @WallbangAndSmoke = ISNULL(SUM(WallbangKills + SmokeKills), 0),
        @SnapShots        = ISNULL(SUM(SnapShotCount), 0)
    FROM dbo.PlayerTelemetry
    WHERE PlayerId = @PlayerId;

    -- Açık/incelemedeki şikayetlerin ağırlıklı toplamını al
    SELECT
        @WeightedReports = ISNULL(SUM(r.SeverityWeight), 0.0)
    FROM dbo.PlayerReports pr
    INNER JOIN dbo.ReportReasons r ON r.ReasonId = pr.ReasonId
    WHERE pr.ReportedPlayerId = @PlayerId
      AND pr.ReportStatus IN (N'OPEN', N'IN_REVIEW');

    -- 1. Headshot oranı katkısı (maks 35 puan)
    IF @HeadshotRate >= 0.75
        SET @Score += 35.00;
    ELSE IF @HeadshotRate >= 0.55
        SET @Score += 20.00;
    ELSE IF @HeadshotRate >= 0.40
        SET @Score += 8.00;

    -- 2. İnsan dışı tepki süresi katkısı (maks 25 puan)
    IF @AvgReactionMs IS NOT NULL
    BEGIN
        IF @AvgReactionMs < 130.00
            SET @Score += 25.00;
        ELSE IF @AvgReactionMs < 180.00
            SET @Score += 12.00;
    END

    -- 3. Duvar arkası + smoke içi kill katkısı (maks 15 puan)
    SET @Score += CASE
        WHEN @WallbangAndSmoke * 3.0 > 15.0 THEN 15.0
        ELSE @WallbangAndSmoke * 3.0
    END;

    -- 4. Ani açı değişimi (snap/flick) katkısı (maks 10 puan)
    SET @Score += CASE
        WHEN @SnapShots * 2.0 > 10.0 THEN 10.0
        ELSE @SnapShots * 2.0
    END;

    -- 5. Oyuncu şikayetleri katkısı (maks 15 puan)
    SET @Score += CASE
        WHEN @WeightedReports * 2.5 > 15.0 THEN 15.0
        ELSE @WeightedReports * 2.5
    END;

    -- 0.00 - 100.00 aralığına sabitle
    IF @Score > 100.00 SET @Score = 100.00;
    IF @Score < 0.00   SET @Score = 0.00;

    RETURN CAST(@Score AS DECIMAL(5,2));
END;
GO