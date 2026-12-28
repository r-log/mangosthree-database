-- ----------------------------------------------------------------
-- Class follow-up rows (the 4.3.4 client data, build 15595).
--
-- Heal gives Grace; the Ebon Imp and Snake Trap's snakes take the class stats of their level.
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
    SET @cOldContent = '072';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '073';
    SET @cNewDescription = 'Class_Followup_Rows';
    SET @cNewComment = 'Class follow-up rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Grace (47516, 47517) also comes from Heal (2050, family flag 0x400), as its text says; the client's mask leaves
        -- it out. The other bits are the client's own: Flash Heal, Greater Heal and Penance. Rank 2 takes the row of rank 1.
        UPDATE `spell_proc_event` SET `SpellFamilyMaskA0` = 7168, `SpellFamilyMaskB0` = 65536 WHERE `entry` = 47516;

        -- Ebon Imp (50675), the guardian Bane of Doom summons: health, armor and melee damage from the level 85 class
        -- stats of its expansion in place of the template's 5 health, with the damage multiplier of the Infernal (89),
        -- the warlock's other melee guardian.
        UPDATE `creature_template` SET `Expansion` = 3, `DamageMultiplier` = 0.6 WHERE `Entry` = 50675;

        -- Venomous Snake (19833) and Viper (19921), the hunter's guardians from Snake Trap: armor from the level 85 class
        -- stats of their expansion. The server writes their health, weapon damage and swing time.
        UPDATE `creature_template` SET `Expansion` = 3 WHERE `Entry` IN (19833, 19921);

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
