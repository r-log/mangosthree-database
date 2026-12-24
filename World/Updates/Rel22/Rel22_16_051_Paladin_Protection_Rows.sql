-- ----------------------------------------------------------------
-- Paladin Protection proc rows (the 4.3.4 client data, build 15595,
-- and the ability texts).
--
-- Seal of Righteousness takes every school and the white swings, the
-- melee-class and the harmful magic hits; the paladin script picks
-- the attacks. Sacred Duty and Judgements of the Just lose their rows,
-- the paladin script decides what rolls them. Grand Crusader,
-- Reckoning, the Glyph of Dazing Shield and Vindication get rows. A
-- block or a dodge, not a parry, gives Sanctuary its mana. Holy
-- Shield causes no threat of its own.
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
    SET @cOldContent = '050';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '051';
    SET @cNewDescription = 'Paladin_Protection_Rows';
    SET @cNewComment = 'Paladin Protection proc rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Seal of Righteousness: any school, white swings, melee-class
        -- and harmful magic hits; the paladin script picks the attacks.
        UPDATE `spell_proc_event` SET `SchoolMask` = 127, `procFlags` = 65812
         WHERE `entry` = 20154;

        -- Sacred Duty and Judgements of the Just: the paladin script
        -- decides what rolls them.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (53695, 53709);

        -- Grand Crusader (75806, higher rank through the chain): a landed
        -- Crusader Strike or Hammer of the Righteous.
        -- Reckoning (20177, the same): a blocked attack.
        -- Glyph of Dazing Shield (56414): each hit of Avenger's Shield.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (20177, 56414, 75806);
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`,
            `SpellFamilyMaskA0`, `SpellFamilyMaskA1`, `SpellFamilyMaskA2`,
            `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`,
            `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`,
            `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`) VALUES
            (20177, 0,  0,     0, 0, 0,      0, 0, 0, 0, 0, 0,  0, 64, 0, 0, 0),
            (56414, 0, 10, 16384, 0, 0,      0, 0, 0, 0, 0, 0, 16,  3, 0, 0, 0),
            (75806, 0, 10,     0, 0, 0, 294912, 0, 0, 0, 0, 0,  0,  3, 0, 0, 0);

        -- Sanctuary (20911, higher ranks through the chain): mana for a
        -- block or a dodge, not for a parry (procEx 112 becomes 80).
        UPDATE `spell_proc_event` SET `procEx` = 80 WHERE `entry` = 20911;

        -- Vindication: a landed Crusader Strike or Hammer of the Righteous.
        DELETE FROM `spell_proc_event` WHERE `entry` = 26016;
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`,
            `SpellFamilyMaskA0`, `SpellFamilyMaskA1`, `SpellFamilyMaskA2`,
            `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`,
            `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`,
            `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`) VALUES
            (26016, 0, 10, 0, 0, 0, 294912, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0);

        -- Holy Shield causes no threat of its own.
        DELETE FROM `spell_threat` WHERE `entry` = 20925;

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
