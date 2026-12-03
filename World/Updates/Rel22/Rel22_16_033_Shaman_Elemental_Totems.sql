-- ----------------------------------------------------------------
-- Shaman Elemental totems: Totemic Wrath and Earth's Grasp.
--
-- Searing (2523), Magma (5929) and Flametongue (5950) Totems and the
-- Fire Elemental Totem (15439) carry Totemic Wrath's aura (77747) as
-- their second spell. The Fire Elemental Totem's row comes back with
-- no first spell: the shaman calls the Greater Fire Elemental
-- himself. The Earthbind Totem (2630) carries Earth's Grasp's root
-- (64695) as its second spell. The server casts a second spell only
-- when the shaman holds the talent. Earth's Grasp's 3.3.5 proc row
-- (51483) goes: the talent is no proc in 4.3.4. The update can run
-- again after a failure.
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
    SET @cOldContent = '032';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '033';
    SET @cNewDescription = 'Shaman_Elemental_Totems';
    SET @cNewComment = 'Shaman Elemental totem rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Totemic Wrath: the fire totems' second spell, the talent's aura.
        UPDATE `creature_template_spells` SET `spell2` = 77747 WHERE `entry` IN (2523, 5929, 5950);
        DELETE FROM `creature_template_spells` WHERE `entry` = 15439;
        INSERT INTO `creature_template_spells` (`entry`, `spell1`, `spell2`, `spell3`, `spell4`, `spell5`, `spell6`, `spell7`, `spell8`, `spell9`, `spell10`) VALUES
            (15439, 0, 77747, 0, 0, 0, 0, 0, 0, 0, 0);

        -- Earth's Grasp: the Earthbind Totem's second spell, the root.
        UPDATE `creature_template_spells` SET `spell2` = 64695 WHERE `entry` = 2630;

        -- Earth's Grasp's 3.3.5 proc row goes.
        DELETE FROM `spell_proc_event` WHERE `entry` = 51483;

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
