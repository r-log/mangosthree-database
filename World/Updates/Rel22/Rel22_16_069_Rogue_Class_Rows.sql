-- ----------------------------------------------------------------
-- Rogue class rows (the 4.3.4 client data, build 15595).
--
-- What starts two glyphs, two tier 10 bonuses, Clean Escape and the
-- stacks of Combat Readiness.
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
    SET @cOldContent = '068';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '069';
    SET @cNewDescription = 'Rogue_Class_Rows';
    SET @cNewComment = 'Rogue class rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Combat Readiness (74001): one stack a second at most; the client's flags stay. Glyph of Backstab (56800): a
        -- critical Backstab, which the client's effect mask does not name. Mayhem (70803, tier 10, four pieces):
        -- Eviscerate, Expose Armor, Rupture, Kidney Shot and Envenom that land. The energy of Tricks of the Trade
        -- (70805, tier 10, two pieces, second effect): once, at the end of its cast.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (56800, 70803, 70805, 74001);
        INSERT INTO `spell_proc_event`
            (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`,
            `SpellFamilyMaskA2`, `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`,
            `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`, `procFlags`, `procEx`, `ppmRate`,
            `CustomChance`, `Cooldown`)
        VALUES
            (56800, 0, 8, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0),
            (70803, 0, 8, 3801088, 0, 0, 8, 0, 0, 0, 0, 0, 0, 16387, 0, 0, 0),
            (70805, 0, 8, 0, 0, 0, 0, 131072, 0, 0, 0, 0, 16384, 524288, 0, 0, 0),
            (74001, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1000);

        -- Glyph of Sinister Strike: every hit, not a critical alone.
        UPDATE `spell_proc_event` SET `procEx` = 3 WHERE `entry` = 56821;

        -- Clean Escape: the client gives no chance.
        UPDATE `spell_proc_event` SET `CustomChance` = 100 WHERE `entry` = 23582;

        -- The old interrupt of Deadly Throw: no player can have it.
        DELETE FROM `spell_proc_event` WHERE `entry` = 32748;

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
