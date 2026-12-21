-- ----------------------------------------------------------------
-- Paladin Retribution proc rows (the 4.3.4 client data, build 15595).
--
-- Eye for an Eye (9799) and The Art of War (53486): both rows took
-- critical hits only (procEx 2). Eye for an Eye procs on any
-- harmful magic hit that deals damage, and The Art of War on any
-- landed auto-attack, so both rows go and the client's own proc
-- data applies to each; their other ranks inherit the same.
--
-- Communion (31876): the row is the 3.3.5 Judgement one. In 4.3.4
-- the spell's effect 0 is no aura, so the row goes.
--
-- Pursuit of Justice (26022): a stun, fear or root that deals no
-- damage reaches a proc only when the row's procEx holds
-- PROC_EX_HIT_WITHOUT_DAMAGE. The row takes NORMAL_HIT (1),
-- CRITICAL_HIT (2) and HIT_WITHOUT_DAMAGE (16384), 16387, and keeps
-- every other column 0 (procFlags 0 keeps the client's). The second
-- rank (26023) inherits it.
--
-- 32733: the aura that Pursuit of Justice's and Blessed Life's Holy
-- Power gain spells (89024, 89023) name as their excluded caster
-- aura and trigger by their effect 1. The client data has no record
-- of it, so the server holds it here: a hidden 8 second aura on the
-- caster (duration index 31, 8000 ms), with Forbearance's marker
-- (61988) attributes less the negative flag (a helpful marker, never
-- a harmful aura). It is the shared 8 second limit of the gain.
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
    SET @cOldContent = '046';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '047';
    SET @cNewDescription = 'Paladin_Ret_Proc_Rows';
    SET @cNewComment = 'Paladin Retribution proc rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Eye for an Eye and The Art of War: the client's proc data applies.
        -- Communion: the 3.3.5 Judgement row has no effect in 4.3.4.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (9799, 53486, 31876);

        -- Pursuit of Justice: a stun, fear or root that deals no damage reaches it.
        DELETE FROM `spell_proc_event` WHERE `entry` = 26022;
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`,
            `SpellFamilyMaskA2`, `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`, `SpellFamilyMaskC0`,
            `SpellFamilyMaskC1`, `SpellFamilyMaskC2`, `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`)
            VALUES (26022, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 16387, 0, 0, 0);

        -- The hidden 8 second aura on the caster that limits the Holy Power gain.
        DELETE FROM `spell_template` WHERE `id` = 32733;
        INSERT INTO `spell_template` (`id`, `attr`, `attr_ex`, `attr_ex2`, `attr_ex3`, `proc_flags`, `proc_chance`,
            `duration_index`, `effect0`, `effect0_implicit_target_a`, `effect0_implicit_target_b`, `effect0_radius_idx`,
            `effect0_apply_aura_name`, `effect0_misc_value`, `effect0_misc_value_b`, `effect0_trigger_spell`, `comments`)
            VALUES (32733, 536870912, 197768, 4, 0, 0, 101, 31, 6, 1, 0, 0, 4, 0, 0, 0, 'Holy Power gain limiter - 89023, 89024');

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
