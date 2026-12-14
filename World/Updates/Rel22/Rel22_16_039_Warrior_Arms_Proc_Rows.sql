-- ----------------------------------------------------------------
-- Warrior Arms proc rows (4.3.4).
--
-- Taste for Blood (56636): its Overpower window comes at most once
-- every 5 s, as its 4.3.4 text says; the row held 6 s.
-- Lambs to the Slaughter (84583) and Wrecking Crew (46867): only
-- Mortal Strike starts them, a hit for Slaughter and a critical
-- strike for the Enrage. With no row (Lambs) or a row with no
-- spell family (Wrecking Crew) any melee ability started them.
-- Battle Trance (12322): only Mortal Strike, Bloodthirst and Shield
-- Slam hits, at the talent's own chance; the old row gave 2 procs a
-- minute from any melee hit.
-- Incite (50685): only Heroic Strike critical strikes.
-- Higher ranks take their first rank's row.
-- Sudden Death's buff (52437), Juggernaut (64976) and the Glyph of
-- Piercing Howl (58372) lose their 3.3.5 rows: in 4.3.4 none of
-- them holds a proc effect.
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
    SET @cOldContent = '038';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '039';
    SET @cNewDescription = 'Warrior_Arms_Proc_Rows';
    SET @cNewComment = 'Warrior Arms proc rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Taste for Blood: at most once every 5 s.
        UPDATE `spell_proc_event` SET `Cooldown` = 5000 WHERE `entry` = 56636;

        -- Lambs to the Slaughter, Wrecking Crew, Battle Trance, Incite: their abilities only.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (84583, 46867, 12322, 50685);
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`, `SpellFamilyMaskA2`, `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`, `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`, `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`) VALUES
        (12322,0,4,33554432,0,0,1536,0,0,0,0,0,0,0,0,0,0),
        (46867,0,4,33554432,0,0,0,0,0,0,0,0,0,2,0,0,0),
        (50685,0,4,0,64,0,0,0,0,0,0,0,0,2,0,0,0),
        (84583,0,4,33554432,0,0,0,0,0,0,0,0,0,0,0,0,0);

        -- Sudden Death's buff, Juggernaut, Glyph of Piercing Howl: no proc effect in 4.3.4.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (52437, 64976, 58372);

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
