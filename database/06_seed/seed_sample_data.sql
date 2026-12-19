USE FpsAntiCheatDB;
GO

-- 1. Hile / şikayet kategorileri
IF NOT EXISTS (SELECT 1 FROM dbo.ReportReasons)
BEGIN
    INSERT INTO dbo.ReportReasons (ReasonCode, ReasonTitle, SeverityWeight)
    VALUES
        (N'AIMBOT',     N'Otomatik Nişan / Aimbot',          3.00),
        (N'WALLHACK',   N'Duvar Arkası Görme / Wallhack',    3.00),
        (N'TRIGGERBOT', N'Otomatik Ateş / Triggerbot',       2.50),
        (N'NO_RECOIL',  N'Geri Tepme Kaldırma / No Recoil',  2.00),
        (N'SPEEDHACK',  N'Hız Hilesi / Speedhack',           2.50),
        (N'GRIEFING',   N'Takım Bozma / Griefing',           1.00);
END
GO

-- 2. Haritalar
IF NOT EXISTS (SELECT 1 FROM dbo.Maps)
BEGIN
    INSERT INTO dbo.Maps (MapName, GameMode)
    VALUES
        (N'Dust_District',  N'COMPETITIVE'),
        (N'Harbor_Dock',    N'COMPETITIVE'),
        (N'Alpine_Outpost', N'COMPETITIVE'),
        (N'Metro_Station',  N'DEATHMATCH');
END
GO

-- 3. Oyuncular (1-6 temiz, 7 aimbot şüphelisi, 8 wallhack şüphelisi)
IF NOT EXISTS (SELECT 1 FROM dbo.Players)
BEGIN
    INSERT INTO dbo.Players (Username, Email, AccountStatus, LastLoginAt)
    VALUES
        (N'Alpha_01',   N'alpha01@example.com',   N'ACTIVE', DATEADD(MINUTE, -45, SYSUTCDATETIME())),
        (N'Bravo_02',   N'bravo02@example.com',   N'ACTIVE', DATEADD(MINUTE, -30, SYSUTCDATETIME())),
        (N'Charlie_03', N'charlie03@example.com', N'ACTIVE', DATEADD(MINUTE, -20, SYSUTCDATETIME())),
        (N'Delta_04',   N'delta04@example.com',   N'ACTIVE', DATEADD(MINUTE, -15, SYSUTCDATETIME())),
        (N'Echo_05',    N'echo05@example.com',    N'ACTIVE', DATEADD(MINUTE, -10, SYSUTCDATETIME())),
        (N'Foxtrot_06', N'foxtrot06@example.com', N'ACTIVE', DATEADD(MINUTE, -5,  SYSUTCDATETIME())),
        (N'GhostAim_7', N'ghostaim7@example.com', N'ACTIVE', DATEADD(MINUTE, -2,  SYSUTCDATETIME())),
        (N'SmokeSee_8', N'smokesee8@example.com', N'ACTIVE', DATEADD(MINUTE, -1,  SYSUTCDATETIME()));

    -- Test IP ve sahte donanım hash kayıtları (RFC 5737 test IP blokları)
    INSERT INTO dbo.PlayerAccountLogs (PlayerId, IpAddress, HardwareHash)
    VALUES
        (1, '192.0.2.10',   REPLICATE('1', 64)),
        (2, '192.0.2.11',   REPLICATE('2', 64)),
        (3, '192.0.2.12',   REPLICATE('3', 64)),
        (4, '198.51.100.4', REPLICATE('4', 64)),
        (5, '198.51.100.5', REPLICATE('5', 64)),
        (6, '198.51.100.6', REPLICATE('6', 64)),
        (7, '203.0.113.77', REPLICATE('7', 64)),
        (8, '203.0.113.88', REPLICATE('8', 64));
END
GO

-- 4. Örnek maçlar
IF NOT EXISTS (SELECT 1 FROM dbo.Matches)
BEGIN
    INSERT INTO dbo.Matches (MapId, StartedAt, EndedAt, ServerRegion)
    VALUES
        (1, DATEADD(HOUR, -6, SYSUTCDATETIME()), DATEADD(HOUR, -5, SYSUTCDATETIME()), N'EU-CENTRAL'),
        (2, DATEADD(HOUR, -4, SYSUTCDATETIME()), DATEADD(HOUR, -3, SYSUTCDATETIME()), N'EU-CENTRAL'),
        (3, DATEADD(HOUR, -2, SYSUTCDATETIME()), DATEADD(HOUR, -1, SYSUTCDATETIME()), N'TR-ISTANBUL');
END
GO

-- 5. Maç telemetri özetleri
IF NOT EXISTS (SELECT 1 FROM dbo.PlayerTelemetry)
BEGIN
    INSERT INTO dbo.PlayerTelemetry (
        MatchId, PlayerId, Kills, Deaths, TotalShots, ShotsHit, Headshots,
        WallbangKills, SmokeKills, AvgReactionTimeMs, MaxFlickAngleDeg, SnapShotCount, MatchSuspicionScore
    )
    VALUES
        -- Temiz oyuncular (Maç 1)
        (1, 1, 18, 14, 210, 62, 19, 0, 0, 245.50,  58.20, 0,  8.00),
        (1, 2, 15, 16, 195, 51, 14, 1, 0, 268.00,  49.40, 0,  6.50),
        (1, 3, 21, 12, 225, 74, 25, 0, 1, 221.30,  72.10, 1, 12.00),
        -- Aimbot şüphelisi (Maç 1 ve 2)
        (1, 7, 38,  4, 110, 96, 84, 2, 1,  94.20, 164.80, 9, 91.50),
        (2, 7, 42,  3, 102, 91, 80, 1, 2,  88.70, 171.40, 11, 95.00),
        -- Wallhack şüphelisi (Maç 2 ve 3)
        (2, 8, 29,  9, 180, 82, 41, 5, 4, 162.40,  92.50, 2, 72.00),
        (3, 8, 31,  8, 175, 84, 44, 6, 5, 158.10,  98.30, 3, 76.50),
        -- Temiz oyuncular (Maç 3)
        (3, 4, 17, 15, 200, 58, 17, 0, 0, 252.80,  55.00, 0,  5.00),
        (3, 5, 14, 17, 185, 48, 12, 0, 0, 279.10,  44.70, 0,  4.50);
END
GO

-- 6. Örnek tekil maç olayları (Player 7 ve 8 için dikkat çekici vuruşlar)
IF NOT EXISTS (SELECT 1 FROM dbo.MatchEvents)
BEGIN
    INSERT INTO dbo.MatchEvents (
        MatchId, ActorPlayerId, TargetPlayerId, EventType,
        IsHeadshot, IsWallbang, IsThroughSmoke, DistanceMeters, ReactionTimeMs, FlickAngleDeg
    )
    VALUES
        (1, 1, 2, N'KILL', 0, 0, 0, 18.40, 240,  22.50),
        (1, 7, 1, N'KILL', 1, 0, 0, 34.20,  85, 158.40),
        (1, 7, 2, N'KILL', 1, 1, 0, 29.80,  91, 164.80),
        (2, 8, 4, N'KILL', 1, 1, 1, 22.10, 155,  48.20),
        (3, 8, 5, N'KILL', 0, 1, 1, 26.50, 160,  52.60);
END
GO

-- 7. Stored Procedure + Trigger testi (Player 7'ye 3 rapor -> otomatik ReviewQueue)
IF NOT EXISTS (SELECT 1 FROM dbo.PlayerReports)
BEGIN
    EXEC dbo.sp_submit_report @ReporterPlayerId = 1, @ReportedPlayerId = 7, @ReasonCode = N'AIMBOT',     @MatchId = 1, @Description = N'Her atışı headshot, imleç ani kilitleniyor.';
    EXEC dbo.sp_submit_report @ReporterPlayerId = 2, @ReportedPlayerId = 7, @ReasonCode = N'AIMBOT',     @MatchId = 1, @Description = N'İnsan dışı flick ve tepki süresi.';
    EXEC dbo.sp_submit_report @ReporterPlayerId = 3, @ReportedPlayerId = 7, @ReasonCode = N'TRIGGERBOT', @MatchId = 2, @Description = N'Köşeden çıkar çıkmaz anında ateş etti.';
    EXEC dbo.sp_submit_report @ReporterPlayerId = 4, @ReportedPlayerId = 8, @ReasonCode = N'WALLHACK',   @MatchId = 3, @Description = N'Smoke ve duvar arkasından sürekli takip etti.';
END
GO

-- 8. Tüm oyuncuların risk skorlarını hesapla
EXEC dbo.sp_evaluate_player_cheat @PlayerId = 1;
EXEC dbo.sp_evaluate_player_cheat @PlayerId = 2;
EXEC dbo.sp_evaluate_player_cheat @PlayerId = 3;
EXEC dbo.sp_evaluate_player_cheat @PlayerId = 7;
EXEC dbo.sp_evaluate_player_cheat @PlayerId = 8;
GO

-- 9. Doğrulama çıktıları
SELECT * FROM dbo.vw_player_stats_summary ORDER BY RiskScore DESC;
SELECT * FROM dbo.vw_flagged_players ORDER BY QueuePriority DESC, RiskScore DESC;
SELECT * FROM dbo.ReviewQueue;
GO