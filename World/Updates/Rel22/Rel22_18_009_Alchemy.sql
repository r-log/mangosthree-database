-- ----------------------------------------------------------------
-- Alchemy of 4.3.4:
--  * the Transmutation Master gets extra items from the Cataclysm transmutes, the Potion and Elixir Masters from the
--    six older potions and elixir that had no row;
--  * Transmute: Living Elements gives a Transmutation Master a few more volatiles almost every time, not 14 to 16
--    more now and then;
--  * brewing no longer teaches Northrend Alchemy Research, which a trainer teaches;
--  * the Elixir and Transmutation Master quests ask for Alchemy, and the three mastery quests can be done again after
--    a mastery is unlearned;
--  * Kael'thas Sunstrider in Magisters' Terrace drops the recipes for Haste Potion and Elixir of Empowerment.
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
    SET @cOldStructure = '18';
    SET @cOldContent = '008';

    SET @cNewVersion = '22';
    SET @cNewStructure = '18';
    SET @cNewContent = '009';
    SET @cNewDescription = 'Alchemy';
    SET @cNewComment = 'alchemy of 4.3.4';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Transmutation Master (28672): the gem, bar and meta gem transmutes, up to 4 extra batches
        DELETE FROM `skill_extra_item_template` WHERE `spellId` IN (80237,80243,80244,80245,80246,80247,80248,80250,80251);
        INSERT INTO `skill_extra_item_template` (`spellId`,`requiredSpecialization`,`additionalCreateChance`,`additionalMaxNum`) VALUES
        (80237,28672,16,4),(80243,28672,16,4),(80244,28672,16,4),(80245,28672,16,4),(80246,28672,16,4),(80247,28672,16,4),
        (80248,28672,16,4),(80250,28672,16,4),(80251,28672,16,4);

        -- Living Elements: since 4.0.6 the master's extra comes (almost) every time, and is smaller
        UPDATE `skill_extra_item_template` SET `additionalCreateChance` = 100 WHERE `spellId` = 78866;

        -- Potion Master (28675) and Elixir Master (28677): older brews without a row
        DELETE FROM `skill_extra_item_template` WHERE `spellId` IN (2330,17553,17556,17579,28551,63732);
        INSERT INTO `skill_extra_item_template` (`spellId`,`requiredSpecialization`,`additionalCreateChance`,`additionalMaxNum`) VALUES
        (2330,28675,14,4),(17553,28675,14,4),(17556,28675,14,4),(17579,28675,14,4),(28551,28675,14,4),(63732,28677,14,4);

        -- Northrend Alchemy Research is a trainer's recipe: brewing taught it at the first cast
        DELETE FROM `skill_discovery_template` WHERE `spellId` = 60893 AND `reqSpell` = 0;

        -- Elixir Master and Transmutation Master ask for Alchemy, as Potion Master does
        UPDATE `quest_template` SET `RequiredSkill` = 171 WHERE `entry` IN (29481,29482);
        -- an unlearned mastery can be earned again
        UPDATE `quest_template` SET `SpecialFlags` = `SpecialFlags` | 1 WHERE `entry` IN (29067,29481,29482);

        -- Kael'thas Sunstrider (normal and heroic): Recipe: Elixir of Empowerment, Recipe: Haste Potion
        DELETE FROM `creature_loot_template` WHERE `entry` IN (24664,24857) AND `item` IN (35294,35295);
        INSERT INTO `creature_loot_template` (`entry`,`item`,`ChanceOrQuestChance`,`groupid`,`mincountOrRef`,`maxcount`,`condition_id`) VALUES
        (24664,35294,0.5,0,1,1,0),(24664,35295,0.5,0,1,1,0),(24857,35294,0.5,0,1,1,0),(24857,35295,0.5,0,1,1,0);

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
