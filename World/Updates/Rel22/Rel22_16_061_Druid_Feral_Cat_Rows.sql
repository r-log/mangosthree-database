-- ----------------------------------------------------------------
-- Druid Feral Cat rows (the 4.3.4 client data, build 15595).
--
-- Leader of the Pack (17007) heals on a melee critical strike, once in
-- 6 seconds. Fury Swipes (48532 and its ranks) strikes once in 3 seconds.
--
-- Infected Wounds follows Ravage too, beside Shred and Maul.
--
-- Symbols of Unending Life (26107): a dodged finisher gives its energy
-- as a missed, parried or blocked one does.
--
-- Pounce Bleed (9007) takes 3% of attack power a tick.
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
    SET @cOldContent = '060';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '061';
    SET @cNewDescription = 'Druid_Feral_Cat_Rows';
    SET @cNewComment = 'Druid Feral Cat rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- The melee critical strike, and the two cooldowns.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (17007, 48532);
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`,
            `SpellFamilyMaskA0`, `SpellFamilyMaskA1`, `SpellFamilyMaskA2`,
            `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`,
            `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`,
            `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`) VALUES
            (17007, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 6000),
            (48532, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3000);

        -- Ravage 0x10000 beside Shred 0x8000 and Maul 0x800.
        UPDATE `spell_proc_event`
        SET `SpellFamilyMaskA0` = 100352, `SpellFamilyMaskA1` = 100352,
            `SpellFamilyMaskA2` = 100352
        WHERE `entry` = 48483;

        -- A dodge (16) beside miss, parry and block.
        UPDATE `spell_proc_event` SET `procEx` = 116 WHERE `entry` = 26107;

        -- King of the Jungle and Maim Interrupt: the client gives them no chance of their own, so the row does.
        UPDATE `spell_proc_event` SET `CustomChance` = 100 WHERE `entry` IN (44835, 48492);

        -- Pounce Bleed.
        DELETE FROM `spell_bonus_data` WHERE `entry` = 9007;
        INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`,
            `ap_bonus`, `ap_dot_bonus`, `comments`)
        VALUES (9007, 0, 0, 0, 0.03,
            'Druid - Pounce Bleed, 3% of attack power a tick');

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
