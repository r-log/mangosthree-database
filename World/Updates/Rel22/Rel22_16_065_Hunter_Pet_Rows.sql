-- ----------------------------------------------------------------
-- Hunter pet rows (the 4.3.4 client data, build 15595).
--
-- The base health of a hunter's pet, and the pet passives and talents
-- that start with its Basic Attacks (Bite, Claw, Smack) or with its
-- critical strikes.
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
    SET @cOldContent = '064';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '065';
    SET @cNewDescription = 'Hunter_Pet_Rows';
    SET @cNewComment = 'Hunter pet rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- A hunter's pet has the warrior's base health of its level: 198 at 10, 1006 at 31, 6141 at 85 (retail
        -- captures). The rows of levels 1 to 69 had it already.
        UPDATE `pet_levelstats` p
            JOIN `creature_template_classlevelstats` s ON s.`Level` = p.`level` AND s.`Class` = 1
            SET p.`hp` = s.`BaseHealthExp0`
            WHERE p.`creature_entry` = 1;

        -- Ferocious Inspiration (34460): the pet carries its own passive.
        DELETE FROM `spell_pet_auras` WHERE `spell` = 34460;
        INSERT INTO `spell_pet_auras` (`spell`, `effectId`, `pet`, `aura`) VALUES (34460, 0, 0, 75447);

        -- 20784: the Frenzy of a hunter's pet, at every Basic Attack; its owner's talent holds the chance. 34666: the
        -- mark of the pet's critical strike that Wolverine Bite waits for. 61680: Culling the Herd, at a critical
        -- Basic Attack. 53514: Owl's Focus, and 53515, the free Basic Attack it gives. The later ranks take the row
        -- of the first.
        DELETE FROM `spell_proc_event`
            WHERE `entry` IN (20784, 34666, 53514, 53515, 61680);
        INSERT INTO `spell_proc_event`
            (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`,
            `SpellFamilyMaskA2`, `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`,
            `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`, `procFlags`, `procEx`, `ppmRate`,
            `CustomChance`, `Cooldown`)
        VALUES
            (20784, 0, 9, 524288, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 100, 0),
            (34666, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 100, 0),
            (53514, 0, 9, 524288, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
            (53515, 0, 9, 524288, 524288, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
            (61680, 0, 9, 524288, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0);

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
