-- ----------------------------------------------------------------
-- The Fury warrior's tier 4-6 proc rows (4.3.4).
--
-- Bloodsurge (46913, 46914, 46915): "Your Bloodthirst hits have a
-- 10 / 20 / 30% chance". The 3.3.5 row also named Heroic Strike and
-- Whirlwind, which patch 4.0.1 took out; the row names Bloodthirst
-- alone (family 4, word 1 0x400). Higher ranks take the first
-- rank's row.
--
-- Bloodsurge's buff (46916): "your next Slam". The old row let a
-- Bloodthirst crit spend it and never a Slam; with no row the buff's
-- own Slam mask decides, and the server's Slam script picks the hit
-- that spends it.
--
-- Meat Cleaver (12329, 12950): "Dealing damage with Cleave or
-- Whirlwind". The new row names Cleave (word 0 0x400000) and
-- Whirlwind (word 1 0x4). The second rank takes the first rank's row.
--
-- Furious Attacks (46910): "Your auto attacks have a chance". The
-- text names no chance and the client data's 100 is a placeholder;
-- the row sets 5.5 procs a minute.
--
-- Die by the Sword (81913, 81914): "cannot occur more often than
-- once every 2 min". The row takes any school, the second rank's
-- proc flags (taken melee, ranged, spell, area and periodic hits)
-- and a 120 s cooldown. The second rank takes the first rank's row.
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
    SET @cOldContent = '041';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '042';
    SET @cNewDescription = 'Warrior_Fury_Tier_Rows';
    SET @cNewComment = 'Warrior Fury tier rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Bloodsurge from Bloodthirst alone; its buff decided by its own Slam mask.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (46913, 46916, 12329, 46910, 81913);
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`, `SpellFamilyMaskA2`, `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`, `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`, `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`) VALUES
        (12329,0,4,4194304,0,0,4,0,0,0,0,0,0,0,0,0,0),
        (46910,0,0,0,0,0,0,0,0,0,0,0,0,0,5.5,0,0),
        (46913,0,4,0,0,0,1024,0,0,0,0,0,0,0,0,0,0),
        (81913,127,0,0,0,0,0,0,0,0,0,0,664232,0,0,0,120000);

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
