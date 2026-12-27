-- ----------------------------------------------------------------
-- Hunter Survival rows (the 4.3.4 client data, build 15595).
--
-- What starts Lock and Load, T.N.T., Thrill of the Hunt and Entrapment,
-- and the attack power of Serpent Spread's stings.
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
    SET @cOldContent = '066';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '067';
    SET @cNewDescription = 'Hunter_Survival_Rows';
    SET @cNewComment = 'Hunter Survival rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Lock and Load (56342): a Freezing or Ice Trap that caught somebody. T.N.T. (56333): the ticks of Immolation
        -- Trap, Explosive Trap and Black Arrow. The talents' amounts are the chances and their script rolls them: the
        -- later ranks take the row of the first. Thrill of the Hunt (34497): the cast of Arcane Shot, Explosive Shot
        -- or Black Arrow, whatever its result. Entrapment (19184): an Ice or Snake Trap that goes off.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (56342, 56333, 34497, 19184);
        INSERT INTO `spell_proc_event`
            (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`,
            `SpellFamilyMaskA2`, `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`,
            `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`, `procFlags`, `procEx`, `ppmRate`,
            `CustomChance`, `Cooldown`)
        VALUES
            (56342, 0, 9, 24, 0, 0, 0, 0, 0, 0, 0, 0, 2097152, 524291, 0, 0, 0),
            (56333, 0, 9, 4, 0, 0, 134217728, 0, 0, 131072, 0, 0, 262144, 0, 0, 100, 0),
            (34497, 0, 9, 2048, 0, 0, 2281701376, 0, 0, 0, 0, 0, 0, 524288, 0, 0, 0),
            (19184, 0, 9, 16, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 524288, 0, 0, 0);

        -- The stings of Serpent Spread: RAP*0.4 over five ticks, as Serpent Sting (their spell text).
        DELETE FROM `spell_bonus_data` WHERE `entry` IN (88453, 88466);
        INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`)
        VALUES
            (88453, 0, 0, 0, 0.08, 'Serpent Sting (Serpent Spread, 6 s) - RAP*0.08 a tick; spell text'),
            (88466, 0, 0, 0, 0.08, 'Serpent Sting (Serpent Spread, 9 s) - RAP*0.08 a tick; spell text');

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
