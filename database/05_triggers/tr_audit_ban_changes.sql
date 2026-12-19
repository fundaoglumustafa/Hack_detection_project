USE FpsAntiCheatDB;
GO

CREATE OR ALTER TRIGGER dbo.tr_audit_ban_changes
ON dbo.Bans
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Yeni eklenen banlar
    INSERT INTO dbo.BanAuditLogs (BanId, PlayerId, ActionType, OldIsActive, NewIsActive)
    SELECT
        i.BanId,
        i.PlayerId,
        N'ISSUED',
        NULL,
        i.IsActive
    FROM inserted i
    LEFT JOIN deleted d ON d.BanId = i.BanId
    WHERE d.BanId IS NULL;

    -- Güncellenen banlar (özellikle ban kaldırma / değiştirme)
    INSERT INTO dbo.BanAuditLogs (BanId, PlayerId, ActionType, OldIsActive, NewIsActive)
    SELECT
        i.BanId,
        i.PlayerId,
        CASE
            WHEN d.IsActive = 1 AND i.IsActive = 0 THEN N'REVOKED'
            ELSE N'UPDATED'
        END,
        d.IsActive,
        i.IsActive
    FROM inserted i
    INNER JOIN deleted d ON d.BanId = i.BanId;
END;
GO