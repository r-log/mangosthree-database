-- ----------------------------------------------------------------
-- Lord Melenas (2038) and Warrior-Matic NX-01 (38518).
--
-- Lord Melenas: Rake (event 203804) becomes an in-combat timer of phase 2 alone, first after 13 to 18 s and then
-- every 13 to 18 s. The timer counts only in a phase the event is allowed in, so it runs from the shift into the cat.
-- The shift itself (203803) was disabled in phase 1, the phase his aggro row sets, so he never shifted; it is now
-- disabled in phases 0 and 2. Rake is cast free: his unit class holds no energy, so its cost would refuse it always.
--
-- Warrior-Matic NX-01: it takes an EventAI and one row, Thunder Clap (69304) every 8 to 12 s of combat, the first
-- after 8 to 11 s. Its trainer role and npc flags stay.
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
    SET @cOldStructure = '17';
    SET @cOldContent = '001';

    SET @cNewVersion = '22';
    SET @cNewStructure = '17';
    SET @cNewContent = '002';
    SET @cNewDescription = 'Melenas_And_NX01_Casts';
    SET @cNewComment = 'the Rake and Thunder Clap of two creatures';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        UPDATE `creature_ai_scripts` SET `event_type` = 0, `event_inverse_phase_mask` = 3, `event_param1` = 13000,
            `event_param2` = 18000, `event_param3` = 13000, `event_param4` = 18000,
            `action1_param3` = 2 WHERE `id` = 203804;

        UPDATE `creature_ai_scripts` SET `event_inverse_phase_mask` = 5 WHERE `id` = 203803;

        UPDATE `creature_template` SET `AIName` = 'EventAI' WHERE `Entry` = 38518;

        DELETE FROM `creature_ai_scripts` WHERE `creature_id` = 38518;
        INSERT INTO `creature_ai_scripts` (`id`, `creature_id`, `event_type`, `event_inverse_phase_mask`,
            `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`,
            `action1_type`, `action1_param1`, `action1_param2`, `action1_param3`, `action2_type`, `action2_param1`,
            `action2_param2`, `action2_param3`, `action3_type`, `action3_param1`, `action3_param2`, `action3_param3`,
            `comment`) VALUES
        (3851801,38518,0,0,100,1,8000,11000,8000,12000,11,69304,0,0,0,0,0,0,0,0,0,0,'Warrior-Matic NX-01 - Cast Thunder Clap');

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
