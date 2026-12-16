-- ----------------------------------------------------------------
-- Rows the retail 4.3.4 capture (build 15595) corrects.
--
-- Permafrost (11175; 12569 and 12571 take the first rank's row):
-- every direct spell hit of the mage heals his Water Elemental, not
-- only Frostbolt, Cone of Cold and Frostfire Bolt (the retail sniff:
-- Ice Lance, Frost Nova and Fire Blast hits healed it too). The row
-- takes every school (127) and no class masks; family 3 keeps it to
-- mage spells and procEx 3 to a hit or a crit.
--
-- Water Elemental (510) at level 85: the flat part of its health
-- (3946) and mana (6400); the server adds the owner's share on top
-- (0.5316 of his maximum health, half of his maximum mana).
--
-- Felhunter (417) and Succubus (1863) at level 85: the flat part of
-- their mana (6859); the server adds 0.5316 of the owner's maximum
-- mana on top.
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
    SET @cOldContent = '043';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '044';
    SET @cNewDescription = 'Capture_Fix_Rows';
    SET @cNewComment = 'Capture fix rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Permafrost from every direct spell hit of the mage.
        UPDATE `spell_proc_event` SET `SchoolMask` = 127,
            `SpellFamilyMaskA0` = 0, `SpellFamilyMaskA1` = 0, `SpellFamilyMaskA2` = 0,
            `SpellFamilyMaskB0` = 0, `SpellFamilyMaskB1` = 0, `SpellFamilyMaskB2` = 0
            WHERE `entry` = 11175;

        -- The level 85 bases the owner's share is added to.
        UPDATE `pet_levelstats` SET `hp` = 3946, `mana` = 6400 WHERE `creature_entry` = 510 AND `level` = 85;
        UPDATE `pet_levelstats` SET `mana` = 6859 WHERE `creature_entry` IN (417, 1863) AND `level` = 85;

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
