-- ----------------------------------------------------------------
-- Druid Restoration rows (the 4.3.4 client data, build 15595).
--
-- A periodic heal starts a proc only through a row that asks for it
-- (procEx 0x40000): Revitalize, Malfurion's Gift and the tier 12 set's
-- mana count heal ticks alone, the tier 3 set's and the tier 10 set's
-- bonuses count them too.
--
-- Nature's Ward (33881, 33882) is answered by its script.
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
    SET @cOldContent = '062';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '063';
    SET @cNewDescription = 'Druid_Restoration_Rows';
    SET @cNewComment = 'Druid Restoration rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Revitalize (48539), Malfurion's Gift (92363), the tier 12 set (99013); the higher ranks follow the first. A row
        -- that names a school (nature) does not ask the client's class mask: the scripts name the spells.
        DELETE FROM `spell_proc_event`
            WHERE `entry` IN (33881, 33882, 48539, 48544, 92363, 92364, 99013);
        INSERT INTO `spell_proc_event`
            (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`,
            `SpellFamilyMaskA2`, `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`,
            `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`, `procFlags`, `procEx`, `ppmRate`,
            `CustomChance`, `Cooldown`)
        VALUES
            (48539, 8, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 262144, 0, 0, 12000),
            (92363, 8, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 262144, 0, 0, 0),
            (99013, 8, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 262144, 0, 0, 0);

        -- The tier 3 set's four and six pieces (28716, 28744) and the tier 10 set's (70664); 28744 counts the direct
        -- heals too, critical ones among them. The client gives 28716 and 28744 no chance of their own: the server rolls
        -- 28716's, and 28744 always lands. 28719 asks for a critical Healing Touch or Regrowth.
        UPDATE `spell_proc_event` SET `procEx` = 262144 WHERE `entry` IN (28716, 70664);
        UPDATE `spell_proc_event` SET `procEx` = 262147 WHERE `entry` = 28744;
        UPDATE `spell_proc_event` SET `CustomChance` = 100 WHERE `entry` IN (28716, 28744);
        UPDATE `spell_proc_event`
            SET `SpellFamilyMaskA0` = 96, `SpellFamilyMaskA1` = 96, `SpellFamilyMaskA2` = 96
            WHERE `entry` = 28719;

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
