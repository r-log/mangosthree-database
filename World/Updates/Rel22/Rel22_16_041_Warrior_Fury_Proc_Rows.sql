-- ----------------------------------------------------------------
-- The Fury warrior's proc rows (4.3.4).
--
-- Enrage (12317, 13045, 13046): "Your melee hits have a 3 / 6 / 9%
-- chance to Enrage you". The 3.3.5 row let only critical hits start
-- it (procEx 2); the 4.3.4 client data holds its chance and proc
-- flags, so the row goes and any melee hit can start it.
--
-- Rude Interruption (61216, 61221): "Successfully interrupting a
-- spell with Pummel increases your damage by 5%". The client data's
-- effect mask names the shouts, so the talent never procced; the row
-- names Pummel (6552, family 4, word 0 bit 0x8) and the interrupt
-- result (procEx 0x1000). The second rank takes the first rank's row.
--
-- Flurry's buffs (12966, 12967, 12968): "your next 3 swings". Every
-- white swing spends a charge, a missed, dodged or parried one too
-- (procEx 0x10000, trigger always); the proc flags stay the client
-- data's (melee auto attacks). The three buffs are no rank chain, so
-- each takes its own row.
-- ----------------------------------------------------------------
DROP PROCEDURE IF EXISTS `update_mangos`;

DELIMITER $$

CREATE PROCEDURE `update_mangos`()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SHOW ERRORS;
        SELECT '* UPDATE FAILED *' AS `===== Status =====`,
               @cCurResult AS `===== DB is on Version: =====`;
        RESIGNAL;
    END;

    SET @cCurVersion := (SELECT `version` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cCurStructure := (SELECT `structure` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cCurContent := (SELECT `content` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);

    SET @cOldVersion = '22';
    SET @cOldStructure = '16';
    SET @cOldContent = '040';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '041';
    SET @cNewDescription = 'Warrior_Fury_Proc_Rows';
    SET @cNewComment = 'Warrior Fury proc rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Enrage: any melee hit can start it, as the client data says.
        DELETE FROM `spell_proc_event` WHERE `entry` = 12317;

        -- Rude Interruption on Pummel's interrupt; Flurry's buffs spent by every swing.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (61216, 12966, 12967, 12968);
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`, `SpellFamilyMaskA2`, `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`, `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`, `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`) VALUES
        (12966,0,0,0,0,0,0,0,0,0,0,0,0,65536,0,0,0),
        (12967,0,0,0,0,0,0,0,0,0,0,0,0,65536,0,0,0),
        (12968,0,0,0,0,0,0,0,0,0,0,0,0,65536,0,0,0),
        (61216,0,4,8,0,0,0,0,0,0,0,0,0,4096,0,0,0);

        INSERT INTO `db_version` VALUES (@cNewVersion, @cNewStructure,
            @cNewContent, @cNewDescription, @cNewComment);
        SET @cNewResult := (SELECT `description` FROM `db_version`
            WHERE `version` = @cNewVersion AND `structure` = @cNewStructure
              AND `content` = @cNewContent);
        COMMIT;
        SELECT '* UPDATE COMPLETE *' AS `===== Status =====`,
               @cNewResult AS `===== DB is now on Version =====`;
    ELSE
        IF (@cCurResult = @cNewResult) THEN
            SELECT '* UPDATE SKIPPED *' AS `===== Status =====`,
                   @cCurResult AS `===== DB is already on Version =====`;
        ELSE
            IF (@cCurResult IS NULL) THEN
                SELECT '* UPDATE FAILED *' AS `===== Status =====`,
                       'Unable to locate DB Version Information' AS `============= Error Message =============`;
            ELSE
                SET @cCurOutput = CONCAT(@cCurVersion, '_', @cCurStructure,
                    '_', @cCurContent, ' - ', @cCurResult);
                SET @cOldOutput = CONCAT(@cOldVersion, '_', @cOldStructure,
                    '_', @cOldContent, ' - ',
                    COALESCE(@cOldResult, 'IS NOT APPLIED'));
                SELECT '* UPDATE SKIPPED *' AS `===== Status =====`,
                       @cOldOutput AS `=== Expected ===`,
                       @cCurOutput AS `===== Found Version =====`;
            END IF;
        END IF;
    END IF;
END$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
