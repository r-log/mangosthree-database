-- ----------------------------------------------------------------
-- Death knight unholy rows (the 4.3.4 client data, build 15595).
--
-- Sudden Doom, Desecration and Death's Advance answer the events their texts
-- name, the Ebon Gargoyle can fight and be fought, and an Anti-Magic Zone does
-- not heal itself. The server's death knight scripts go with this update.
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
    SET @cOldContent = '056';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '057';
    SET @cNewDescription = 'Death_Knight_Unholy_Rows';
    SET @cNewComment = 'Death Knight unholy proc and creature rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Sudden Doom (49018, 49529, 49530) comes 1, 2 and 3 times a minute.
        -- Desecration (55666, 55667) answers Plague Strike, Scourge Strike and
        -- Necrotic Strike. Death's Advance (96269, 96270) is asked at the end
        -- of each cast; the death knight script reads the runes.
        DELETE FROM `spell_proc_event` WHERE `entry` IN
            (49018, 49529, 49530, 55666, 55667, 96269, 96270);
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`,
            `SpellFamilyMaskA0`, `SpellFamilyMaskA1`, `SpellFamilyMaskA2`,
            `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`,
            `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`,
            `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`) VALUES
            (49018, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0),
            (49529, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0),
            (49530, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0),
            (55666, 0, 15, 1, 0, 0, 134217728, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 0),
            (55667, 0, 15, 1, 0, 0, 134217728, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 0),
            (96269, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 524288, 0, 0, 0),
            (96270, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 524288, 0, 0, 0);

        -- Ebon Gargoyle: it can fight and be fought, and has no melee attack. Its
        -- health is that of its level in the newest expansion (assumed; the
        -- retail client cache holds a health factor of 1).
        UPDATE `creature_template` SET `UnitFlags` = 8, `ExtraFlags` = 131072,
            `Expansion` = 3
            WHERE `Entry` = 27829;
        -- Anti-Magic Zone: the health it lost does not come back.
        UPDATE `creature_template` SET `RegenerateStats` = 0
            WHERE `Entry` = 28306;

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
