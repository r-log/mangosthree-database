-- ----------------------------------------------------------------
-- The Protection warrior's proc and threat rows (4.3.4).
--
-- Shield Specialization (12298, 12724, 12725): patch 4.0.1 "extra
-- Rage when you block instead of ... on block, dodge or parry". The
-- row keeps a block alone (procEx 64; it was 112: block, dodge or
-- parry). Higher ranks take the first rank's row.
--
-- Shield Mastery (29598, 84607, 84608): "causes your Shield Block to
-- also reduce magic damage taken". With no row any positive cast or
-- melee-class spell hit of the warrior started 97954; the new row
-- names Shield Block (word 0 0x1000) on effect 2, the trigger.
--
-- Hold the Line (84604, 84621): "following a successful parry". With
-- no row the client's Revenge mask let a hit start it and never a
-- parry; the new row takes a parry alone (procEx 32).
--
-- Safeguard (46945, 46949): "the target of your Intervene". The
-- client's Revenge mask and flag never fired; the new row names
-- Intervene (word 1 0x10000) and the successful positive-spell flag.
--
-- Thunderstruck (80979, 80980): "your Thunder Clap". With no row any
-- damaging melee or area hit added a stack; the new row names Thunder
-- Clap (word 0 0x80) on effect 1, the trigger.
--
-- Sentinel (29144): "+50% additional Rage from attacking targets not
-- targeting you". The new row takes every white swing that pays rage
-- (a hit, crit, dodge, parry or block; procEx 115); the server's
-- Sentinel script adds the rage.
--
-- Gag Order (12311, 12958): "Your Pummel and Heroic Throw". Its row named
-- Pummel by the 3.3.5 mask (word 0 0x800); the 4.3.4 client data gives
-- Pummel 6552 word 0 0x8, so Pummel never silenced. The row keeps Heroic
-- Throw (word 1 0x1) and names Pummel by 0x8. The second rank takes the
-- first rank's row.
--
-- Warbringer (57499): its 3.3.5 row named Charge, Intercept and
-- Intervene on every effect. The 4.3.4 data names Intervene alone,
-- and the server frees the warrior at Intervene's cast, so the row
-- goes.
--
-- Devastate (20243): patch 4.0.3a "Devastate no longer generates
-- bonus threat"; its spell_threat row (5% of attack power) goes.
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
    SET @cOldContent = '042';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '043';
    SET @cNewDescription = 'Warrior_Prot_Proc_Rows';
    SET @cNewComment = 'Warrior Prot proc rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Shield Specialization on a block alone.
        UPDATE `spell_proc_event` SET `procEx` = 64 WHERE `entry` = 12298;

        -- Shield Mastery, Hold the Line, Safeguard, Thunderstruck and Sentinel.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (29144, 29598, 46945, 80979, 84604);
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`, `SpellFamilyMaskA2`, `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`, `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`, `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`) VALUES
        (29144,0,0,0,0,0,0,0,0,0,0,0,0,115,0,0,0),
        (29598,0,4,0,0,4096,0,0,0,0,0,0,0,0,0,0,0),
        (46945,0,4,0,0,0,65536,0,0,0,0,0,16384,0,0,0,0),
        (80979,0,4,0,128,0,0,0,0,0,0,0,0,0,0,0,0),
        (84604,0,0,0,0,0,0,0,0,0,0,0,0,32,0,0,0);

        -- Gag Order from Pummel (word 0 0x8) and Heroic Throw (word 1 0x1).
        UPDATE `spell_proc_event` SET `SpellFamilyMaskA0` = 8, `SpellFamilyMaskA1` = 8, `SpellFamilyMaskA2` = 8
            WHERE `entry` = 12311;

        -- Warbringer's Wrath masks; Devastate's bonus threat.
        DELETE FROM `spell_proc_event` WHERE `entry` = 57499;
        DELETE FROM `spell_threat` WHERE `entry` = 20243;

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
