-- ----------------------------------------------------------------
-- Shaman totems and summons: their spells and AI names.
--
-- Totem of Tranquil Mind (47069) had no spell row and stood inert;
-- it now carries 87717. Healing Stream (3527), Stoneclaw (3579) and
-- Grounding (5925) Totems get their second spell (the glyph's
-- resistance 8185, the totem shield 55328, the glyph's reflect
-- 89523); the server casts it when the shaman qualifies. The Fire
-- and Earth Elemental Totems (15439, 15430) lose their 3.3.5 rows:
-- the shaman calls the Greater elementals himself. The two
-- elementals and the Spirit Wolf take their AI names, the elementals
-- the expansion of their level. The glyph's reflect spends its
-- charge on a reflect, as Spell Reflection's does. The update can
-- run again after a failure.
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
    SET @cOldContent = '030';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '031';
    SET @cNewDescription = 'Shaman_Totem_Rows';
    SET @cNewComment = 'Shaman totem and summon rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Totem of Tranquil Mind: its aura (87717); it had no row.
        DELETE FROM `creature_template_spells` WHERE `entry` = 47069;
        INSERT INTO `creature_template_spells` (`entry`, `spell1`, `spell2`, `spell3`, `spell4`, `spell5`, `spell6`, `spell7`, `spell8`, `spell9`, `spell10`) VALUES
            (47069, 87717, 0, 0, 0, 0, 0, 0, 0, 0, 0);

        -- Second spells: Healing Stream's glyph resistance, Stoneclaw's
        -- totem shield, Grounding's glyph reflect (was a copy of spell 1).
        UPDATE `creature_template_spells` SET `spell2` = 8185 WHERE `entry` = 3527;
        UPDATE `creature_template_spells` SET `spell2` = 55328 WHERE `entry` = 3579;
        UPDATE `creature_template_spells` SET `spell2` = 89523 WHERE `entry` = 5925;

        -- Fire and Earth Elemental Totems: the 3.3.5 summons (8985,
        -- 19704) go; the shaman calls 15438 and 15352 himself.
        DELETE FROM `creature_template_spells` WHERE `entry` IN (15430, 15439);

        -- The Greater elementals and the Spirit Wolf: their AI names.
        UPDATE `creature_template` SET `AIName` = 'FireElementalAI', `Expansion` = 3 WHERE `Entry` = 15438;
        UPDATE `creature_template` SET `AIName` = 'EarthElementalAI', `Expansion` = 3 WHERE `Entry` = 15352;
        UPDATE `creature_template` SET `AIName` = 'SpiritWolfAI' WHERE `Entry` = 29264;
        -- Grounding's glyph reflect: its charge goes on a reflect (procEx
        -- 2048), as Spell Reflection's (23920); without a row no reflect
        -- can spend it.
        DELETE FROM `spell_proc_event` WHERE `entry` = 89523;
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`, `SpellFamilyMaskA2`,
            `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`, `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`,
            `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`) VALUES
            (89523, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2048, 0, 0, 0);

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
