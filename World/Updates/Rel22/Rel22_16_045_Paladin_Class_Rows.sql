-- ----------------------------------------------------------------
-- Paladin class rows (the retail 4.3.4 capture, build 15595).
--
-- Seal of Truth (31801): Censure lands from white swings and every
-- single-target attack, Holy ones included (Crusader Strike, Hammer
-- of Wrath, Exorcism, Judgement of Truth). The row's school 1 kept
-- the Holy attacks out; it takes every school (127), and its proc
-- flags stay the client's.
--
-- Seal of Justice (20164): it strikes at every qualifying hit, from
-- the same attacks as Seal of Truth (24 procs against 34 qualifying
-- hits in the capture). The row takes Seal of Truth's client proc
-- flags (65812) and drops its 5 procs a minute.
--
-- 61988: the hidden aura retail places beside Forbearance (25771)
-- for 60 s, every time (10 of 10 in the capture). The client's
-- Divine Shield, Hand of Protection and Lay on Hands name it as the
-- aura that refuses them; the client data has no record of it, so
-- the server holds it here, with Forbearance's attributes and
-- target.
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
    SET @cOldContent = '044';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '045';
    SET @cNewDescription = 'Paladin_Class_Rows';
    SET @cNewComment = 'Paladin class rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Seal of Truth from every single-target attack, Holy ones included.
        UPDATE `spell_proc_event` SET `SchoolMask` = 127 WHERE `entry` = 31801;

        -- Seal of Justice at every qualifying hit, from Seal of Truth's attacks.
        UPDATE `spell_proc_event` SET `procFlags` = 65812, `ppmRate` = 0 WHERE `entry` = 20164;

        -- The hidden aura beside Forbearance.
        DELETE FROM `spell_template` WHERE `id` = 61988;
        INSERT INTO `spell_template` (`id`, `attr`, `attr_ex`, `attr_ex2`, `attr_ex3`, `proc_flags`, `proc_chance`,
            `duration_index`, `effect0`, `effect0_implicit_target_a`, `effect0_implicit_target_b`, `effect0_radius_idx`,
            `effect0_apply_aura_name`, `effect0_misc_value`, `effect0_misc_value_b`, `effect0_trigger_spell`, `comments`)
            VALUES (61988, 603979776, 197768, 4, 0, 0, 101, 3, 6, 25, 0, 0, 4, 0, 0, 0, 'Forbearance marker - beside 25771');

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
