-- ----------------------------------------------------------------
-- Skinning in the Cataclysm zones, from the collected skinning counts of 2012 (4.3.4):
--  * a skin of Savage Leather Scraps gives 2 to 4, not 1;
--  * the stronger beasts and dragonkin give 1 to 2, 2, or more, not 1; a few lists gave up to 7 where one is usual;
--  * where leather, scraps, hide or scale add up to 100%, a skin gives exactly one of them (before: none or two);
--  * the Amani beasts of Zul'Aman lose their Outland leftovers: Knothide Leather now and then instead of Savage;
--  * the Tirisfal Bear can be skinned.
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
    SET @cOldContent = '002';

    SET @cNewVersion = '22';
    SET @cNewStructure = '18';
    SET @cNewContent = '003';
    SET @cNewDescription = 'Skinning_Amounts';
    SET @cNewComment = 'skinning amounts of 4.3.4';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Savage Leather: 1 a skin (8 lists)
        UPDATE `skinning_loot_template` SET `mincountOrRef` = 1, `maxcount` = 1
            WHERE `item` = 52976 AND `entry` IN (52224,52981,54543,54552,54553,54920,54923,55453);
        -- Savage Leather: 1 to 2 a skin (14 lists)
        UPDATE `skinning_loot_template` SET `mincountOrRef` = 1, `maxcount` = 2
            WHERE `item` = 52976 AND `entry` IN (24138,39700,42764,42767,42768,42808,43214,43873,45096,45919,46608,52413,52417,52418);
        -- Savage Leather: 2 a skin (13 lists)
        UPDATE `skinning_loot_template` SET `mincountOrRef` = 2, `maxcount` = 2
            WHERE `item` = 52976 AND `entry` IN (23584,23834,24043,24530,52085,52311,52345,52363,52498,53128,53134,53545,53617);
        -- Savage Leather: 8 to 11 a skin (1 lists)
        UPDATE `skinning_loot_template` SET `mincountOrRef` = 8, `maxcount` = 11
            WHERE `item` = 52976 AND `entry` IN (52414);
        -- Savage Leather Scraps: 2 to 4 a skin (70 lists)
        UPDATE `skinning_loot_template` SET `mincountOrRef` = 2, `maxcount` = 4
            WHERE `item` = 52977 AND `entry` IN (39418,39419,39588,39658,39700,39796,39913,39948,39964,40008,40013,40200,40219,40223,40276,
                    40309,40336,40340,40403,40466,40649,40685,40687,40755,40795,40798,40802,40819,40855,40889,
                    40912,40974,41002,41029,41030,41031,41226,41326,41520,41609,41614,41643,41645,41646,41647,
                    41922,41923,41997,42108,42112,42113,42341,42808,43966,43967,43971,43981,44209,44210,44211,
                    45321,45353,46317,46868,46910,46925,47263,48724,50058,51961);
        -- Blackened Dragonscale: 1 a skin (5 lists)
        UPDATE `skinning_loot_template` SET `mincountOrRef` = 1, `maxcount` = 1
            WHERE `item` = 52979 AND `entry` IN (54543,54552,54553,54920,54923);
        -- Blackened Dragonscale: 11 to 15 a skin (1 lists)
        UPDATE `skinning_loot_template` SET `mincountOrRef` = 11, `maxcount` = 15
            WHERE `item` = 52979 AND `entry` IN (41376);
        -- Deepsea Scale: 4 to 12 a skin (1 lists)
        UPDATE `skinning_loot_template` SET `mincountOrRef` = 4, `maxcount` = 12
            WHERE `item` = 52982 AND `entry` IN (52414);

        -- the leather, scraps, hide or scale of these lists add up to 100%: a skin gives one of them (84 lists)
        UPDATE `skinning_loot_template` SET `groupid` = 1
            WHERE `item` IN (52976,52977,52979,52980,52982) AND `entry` IN (39418,39419,39588,39625,39658,39796,39855,39913,39948,39964,40008,40013,40200,40219,40223,
                    40276,40290,40309,40336,40403,40466,40649,40685,40687,40755,40795,40798,40802,40819,40855,
                    40889,40912,40974,41002,41029,41030,41031,41095,41226,41326,41520,41609,41643,41645,41646,
                    41647,41922,41923,41997,42108,42112,42113,42181,42341,42522,42824,43966,43967,43971,43981,
                    44189,44209,44210,44211,45321,45353,46141,46317,46868,46871,46910,46925,47263,47372,47391,
                    47476,47796,47797,47835,48724,49582,50058,51714,51961);
        -- the likeliest of each takes what the others leave
        UPDATE `skinning_loot_template` SET `ChanceOrQuestChance` = 0
            WHERE `item` = 52976 AND `entry` IN (39418,39588,39625,39658,39855,40223,40290,40336,40403,40649,40685,40755,40819,40889,41095,
                    42522,42824,44189,45321,45353,46141,46317,46868,46871,46910,47372,47391,47476,47796,47797,
                    47835,49582,51714);
        UPDATE `skinning_loot_template` SET `ChanceOrQuestChance` = 0
            WHERE `item` = 52977 AND `entry` IN (39419,39796,39913,39948,39964,40008,40013,40200,40219,40276,40309,40466,40687,40795,40798,
                    40802,40855,40912,40974,41002,41029,41030,41031,41226,41326,41520,41609,41643,41645,41646,
                    41647,41922,41923,41997,42108,42112,42113,42181,42341,43966,43967,43971,43981,44209,44210,
                    44211,46925,47263,48724,50058,51961);

        -- Zul'Aman beasts: the old Outland rows. Knothide Leather comes instead of Savage Leather, the others are gone
        DELETE FROM `skinning_loot_template` WHERE `entry` = 24043 AND `item` = 21887;
        DELETE FROM `skinning_loot_template` WHERE `entry` = 24530 AND `item` = 21887;
        DELETE FROM `skinning_loot_template` WHERE `entry` = 23834 AND `item` = 29547;
        DELETE FROM `skinning_loot_template` WHERE `entry` = 24047 AND `item` = 25649;
        DELETE FROM `skinning_loot_template` WHERE `entry` = 24047 AND `item` = 25699;
        UPDATE `skinning_loot_template` SET `groupid` = 1 WHERE `item` IN (52976,52982) AND `entry` IN (23584,23834,24047,24064);
        UPDATE `skinning_loot_template` SET `ChanceOrQuestChance` = 3.3042 WHERE `item` = 21887 AND `entry` = 23584;
        UPDATE `skinning_loot_template` SET `ChanceOrQuestChance` = 3.6305 WHERE `item` = 21887 AND `entry` = 23834;
        UPDATE `skinning_loot_template` SET `ChanceOrQuestChance` = 4.3383 WHERE `item` = 21887 AND `entry` = 24047;
        UPDATE `skinning_loot_template` SET `ChanceOrQuestChance` = 10.3651 WHERE `item` = 21887 AND `entry` = 24064;
        UPDATE `skinning_loot_template` SET `ChanceOrQuestChance` = 0 WHERE `item` = 52976 AND `entry` IN (23584,23834,24047,24064);

        -- Tirisfal Bear was skinnable like the Tirisfal Stag and had no list
        DELETE FROM `skinning_loot_template` WHERE `entry` = 51962;
        INSERT INTO `skinning_loot_template` (`entry`, `item`, `ChanceOrQuestChance`, `groupid`, `mincountOrRef`, `maxcount`,
            `condition_id`) VALUES
        (51962,52976,0,1,1,1,0),
        (51962,52977,18.1818,1,2,4,0);
        UPDATE `creature_template` SET `SkinningLootId` = 51962 WHERE `entry` = 51962;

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
