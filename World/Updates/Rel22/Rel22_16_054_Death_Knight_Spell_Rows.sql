-- ----------------------------------------------------------------
-- Death knight spell rows (the 4.3.4 client data, build 15595).
--
-- Chains of Ice deals damage only with its glyph, so the death knight
-- script adds the attack power share, and the row that would add it a
-- second time goes. Dark Simulacrum's ward answers a finished cast. The
-- Risen Ghoul regains energy and has new base health and weapon damage. The
-- server's death knight scripts go with this update.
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
    SET @cOldContent = '053';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '054';
    SET @cNewDescription = 'Death_Knight_Spell_Rows';
    SET @cNewComment = 'Death Knight spell and ghoul rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Chains of Ice (45524) deals damage only with its glyph: the
        -- death knight script adds the attack power share.
        DELETE FROM `spell_bonus_data` WHERE `entry` = 45524;

        -- Dark Simulacrum's ward (77606) goes off when the marked enemy
        -- finishes a cast, whether the spell then hits or not. The flags
        -- are the client's with the melee and ranged spells added, which
        -- cost mana too.
        DELETE FROM `spell_proc_event` WHERE `entry` = 77606;
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`,
            `SpellFamilyMaskA0`, `SpellFamilyMaskA1`, `SpellFamilyMaskA2`,
            `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`,
            `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`,
            `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`) VALUES
            (77606, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 87312, 524288, 0, 0, 0);

        -- The Risen Ghoul (26125) regains energy: flag 2 beside its
        -- health's flag 1.
        UPDATE `creature_template` SET `RegenerateStats` = `RegenerateStats` | 2
            WHERE `Entry` = 26125;

        -- Its base health at level 85, from a retail capture of 15595.
        UPDATE `pet_levelstats` SET `hp` = 14921
            WHERE `creature_entry` = 26125 AND `level` = 85;

        -- At levels 55 to 84 it is the base health of its unit class,
        -- which at level 85 is the captured 14921.
        UPDATE `pet_levelstats` AS p
            JOIN `creature_template_classlevelstats` AS c
              ON c.`Level` = p.`level` AND c.`Class` = 4
            SET p.`hp` = c.`BaseHealthExp2`
            WHERE p.`creature_entry` = 26125 AND p.`level` BETWEEN 55 AND 84;

        -- Its weapon at level 85 (an assumption: the figure of the 4.3.3
        -- simulator of the era). The server scales it by the ghoul's level.
        UPDATE `creature_template` SET `MinLevel` = 85, `MaxLevel` = 85,
            `MinMeleeDmg` = 622.43, `MaxMeleeDmg` = 933.64
            WHERE `Entry` = 26125;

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
