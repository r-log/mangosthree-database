-- ----------------------------------------------------------------
-- Druid Balance rows (the 4.3.4 client data, build 15595).
--
-- Nature's Grace starts from the spells its script names, not from any
-- critical strike. Moonkin Form's 24905 triggers nothing.
--
-- Gladiator's Wildhide, four pieces: a critical strike against the druid,
-- once in 6 seconds (46832, effect 2). Tier 12, two pieces: a Wrath or
-- Starfire cast, once in 45 seconds; the client's class mask names neither.
--
-- Fungal Growth's two creatures are passive, not selectable and level 85.
--
-- A treant (1964) does not start as a fleeing unit.
--
-- Solar Beam silences who stands in the beam, whether the druid sees them
-- or not: 81261 asks for no line of sight (64).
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
    SET @cOldContent = '059';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '060';
    SET @cNewDescription = 'Druid_Balance_Rows';
    SET @cNewComment = 'Druid Balance rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Nature's Grace is started by the spells its script names.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (16880, 24905);

        -- The critical strike and the cast's end, each with its cooldown. A
        -- school mask keeps the client's class mask out of 46832.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (46832, 99019);
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`,
            `SpellFamilyMaskA0`, `SpellFamilyMaskA1`, `SpellFamilyMaskA2`,
            `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`,
            `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`,
            `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`) VALUES
            (46832, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 6000),
            (99019, 0, 7, 5, 5, 5, 0, 0, 0, 0, 0, 0, 0, 524288, 0, 0, 45000);

        -- Fungal Growth's creatures.
        UPDATE `creature_template`
        SET `UnitFlags` = 33554968, `MinLevel` = 85, `MaxLevel` = 85
        WHERE `Entry` IN (43484, 43497);

        -- Force of Nature's treants.
        UPDATE `creature_template` SET `UnitFlags` = 0 WHERE `Entry` = 1964;

        -- Solar Beam's silence.
        DELETE FROM `disables` WHERE `sourceType` = 0 AND `entry` = 81261;
        INSERT INTO `disables` (`sourceType`, `entry`, `flags`, `data`, `comment`)
        VALUES (0, 81261, 64, 0, 'Solar Beam silence: no line of sight');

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
