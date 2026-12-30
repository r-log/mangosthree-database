-- ----------------------------------------------------------------
-- Tailoring and Engineering rows of 4.3.4: two cloaks and the shaman's goggles at their trainers, four goggles for
-- money and Engineering only, the specialization quests repeatable, recipes that drop or no longer drop.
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
    SET @cOldStructure = '19';
    SET @cOldContent = '002';

    SET @cNewVersion = '22';
    SET @cNewStructure = '19';
    SET @cNewContent = '003';
    SET @cNewDescription = 'Cloth_Engineer_Rows';
    SET @cNewComment = 'tailoring and engineering rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- a specialization of Engineering can be unlearned and its quest done again
        UPDATE `quest_template` SET `SpecialFlags` = `SpecialFlags` | 1 WHERE `entry` IN (29475,29477);

        -- Lavender Mageweave Shirt is bought as a pattern, no trainer teaches it
        DELETE FROM `npc_trainer` WHERE `entry` = 9584 AND `spell` = 12075;

        -- Wispcloak and Deathchill Cloak, and the goggles of the shaman
        DELETE FROM `npc_trainer` WHERE `spell` IN (56016,56017,41315,41316,56487,81720);
        INSERT INTO `npc_trainer` (`entry`, `spell`, `spellcost`, `reqskill`, `reqskillvalue`, `reqlevel`) VALUES
        (26914,56016,100000,197,415,0),
        (26914,56017,100000,197,420,0),
        (28699,56016,100000,197,415,0),
        (28699,56017,100000,197,420,0),
        (1676,41315,50000,202,350,0),
        (1702,41315,50000,202,350,0),
        (3290,41315,50000,202,350,0),
        (3494,41315,50000,202,350,0),
        (5174,41315,50000,202,350,0),
        (5518,41315,50000,202,350,0),
        (8736,41315,50000,202,350,0),
        (11017,41315,50000,202,350,0),
        (11025,41315,50000,202,350,0),
        (11031,41315,50000,202,350,0),
        (11037,41315,50000,202,350,0),
        (16667,41315,50000,202,350,0),
        (16726,41315,50000,202,350,0),
        (17222,41315,50000,202,350,0),
        (17634,41315,50000,202,350,0),
        (17637,41315,50000,202,350,0),
        (18752,41315,50000,202,350,0),
        (18775,41315,50000,202,350,0),
        (19576,41315,50000,202,350,0),
        (24868,41315,50000,202,350,0),
        (25099,41315,50000,202,350,0),
        (25277,41315,50000,202,350,0),
        (26907,41315,50000,202,350,0),
        (26955,41315,50000,202,350,0),
        (26991,41315,50000,202,350,0),
        (28697,41315,50000,202,350,0),
        (33586,41315,50000,202,350,0),
        (33611,41315,50000,202,350,0),
        (33634,41315,50000,202,350,0),
        (33677,41315,50000,202,350,0),
        (45545,41315,50000,202,350,0),
        (52636,41315,50000,202,350,0),
        (52651,41315,50000,202,350,0),
        (1676,41316,50000,202,350,0),
        (1702,41316,50000,202,350,0),
        (3290,41316,50000,202,350,0),
        (3494,41316,50000,202,350,0),
        (5174,41316,50000,202,350,0),
        (5518,41316,50000,202,350,0),
        (8736,41316,50000,202,350,0),
        (11017,41316,50000,202,350,0),
        (11025,41316,50000,202,350,0),
        (11031,41316,50000,202,350,0),
        (11037,41316,50000,202,350,0),
        (16667,41316,50000,202,350,0),
        (16726,41316,50000,202,350,0),
        (17222,41316,50000,202,350,0),
        (17634,41316,50000,202,350,0),
        (17637,41316,50000,202,350,0),
        (18752,41316,50000,202,350,0),
        (18775,41316,50000,202,350,0),
        (19576,41316,50000,202,350,0),
        (24868,41316,50000,202,350,0),
        (25099,41316,50000,202,350,0),
        (25277,41316,50000,202,350,0),
        (26907,41316,50000,202,350,0),
        (26955,41316,50000,202,350,0),
        (26991,41316,50000,202,350,0),
        (28697,41316,50000,202,350,0),
        (33586,41316,50000,202,350,0),
        (33611,41316,50000,202,350,0),
        (33634,41316,50000,202,350,0),
        (33677,41316,50000,202,350,0),
        (45545,41316,50000,202,350,0),
        (52636,41316,50000,202,350,0),
        (52651,41316,50000,202,350,0),
        (1676,56487,150000,202,440,0),
        (1702,56487,150000,202,440,0),
        (3290,56487,150000,202,440,0),
        (3494,56487,150000,202,440,0),
        (5174,56487,150000,202,440,0),
        (5518,56487,150000,202,440,0),
        (8736,56487,150000,202,440,0),
        (11017,56487,150000,202,440,0),
        (11025,56487,150000,202,440,0),
        (11031,56487,150000,202,440,0),
        (11037,56487,150000,202,440,0),
        (16667,56487,150000,202,440,0),
        (16726,56487,150000,202,440,0),
        (17222,56487,150000,202,440,0),
        (17634,56487,150000,202,440,0),
        (17637,56487,150000,202,440,0),
        (18752,56487,150000,202,440,0),
        (18775,56487,150000,202,440,0),
        (19576,56487,150000,202,440,0),
        (24868,56487,150000,202,440,0),
        (25099,56487,150000,202,440,0),
        (25277,56487,150000,202,440,0),
        (26907,56487,150000,202,440,0),
        (26955,56487,150000,202,440,0),
        (26991,56487,150000,202,440,0),
        (28697,56487,150000,202,440,0),
        (33586,56487,150000,202,440,0),
        (33611,56487,150000,202,440,0),
        (33634,56487,150000,202,440,0),
        (33677,56487,150000,202,440,0),
        (45545,56487,150000,202,440,0),
        (52636,56487,150000,202,440,0),
        (52651,56487,150000,202,440,0),
        (1676,81720,240000,202,525,0),
        (1702,81720,240000,202,525,0),
        (3290,81720,240000,202,525,0),
        (3494,81720,240000,202,525,0),
        (5174,81720,240000,202,525,0),
        (5518,81720,240000,202,525,0),
        (8736,81720,240000,202,525,0),
        (11017,81720,240000,202,525,0),
        (11025,81720,240000,202,525,0),
        (11031,81720,240000,202,525,0),
        (11037,81720,240000,202,525,0),
        (16667,81720,240000,202,525,0),
        (16726,81720,240000,202,525,0),
        (17222,81720,240000,202,525,0),
        (17634,81720,240000,202,525,0),
        (17637,81720,240000,202,525,0),
        (18752,81720,240000,202,525,0),
        (18775,81720,240000,202,525,0),
        (19576,81720,240000,202,525,0),
        (24868,81720,240000,202,525,0),
        (25099,81720,240000,202,525,0),
        (25277,81720,240000,202,525,0),
        (26907,81720,240000,202,525,0),
        (26955,81720,240000,202,525,0),
        (26991,81720,240000,202,525,0),
        (28697,81720,240000,202,525,0),
        (33586,81720,240000,202,525,0),
        (33611,81720,240000,202,525,0),
        (33634,81720,240000,202,525,0),
        (33677,81720,240000,202,525,0),
        (45545,81720,240000,202,525,0),
        (52636,81720,240000,202,525,0),
        (52651,81720,240000,202,525,0);

        -- four goggles two trainers gave for nothing, to anyone
        UPDATE `npc_trainer` SET `spellcost` = 50000, `reqskill` = 202 WHERE `entry` IN (52636,52651) AND `spell` = 41314;
        UPDATE `npc_trainer` SET `spellcost` = 150000, `reqskill` = 202 WHERE `entry` IN (52636,52651) AND `spell` = 56574;
        UPDATE `npc_trainer` SET `spellcost` = 125000, `reqskill` = 202 WHERE `entry` IN (52636,52651) AND `spell` = 61482;
        UPDATE `npc_trainer` SET `spellcost` = 240000, `reqskill` = 202 WHERE `entry` IN (52636,52651) AND `spell` = 81716;

        -- four patterns of Magisters' Terrace and the Discombobulator Ray's schematic
        DELETE FROM `creature_loot_template` WHERE `entry` IN (24664,24857) AND `item` IN (35308,35309,35310,35311);
        DELETE FROM `creature_loot_template` WHERE `entry` = 7800 AND `item` = 4413;
        INSERT INTO `creature_loot_template` (`entry`, `item`, `ChanceOrQuestChance`, `groupid`, `mincountOrRef`,
            `maxcount`, `condition_id`) VALUES
        (24664,35308,0.6,0,1,1,0),
        (24664,35309,0.7,0,1,1,0),
        (24664,35310,0.69,0,1,1,0),
        (24664,35311,0.72,0,1,1,0),
        (24857,35308,0.6,0,1,1,0),
        (24857,35309,0.7,0,1,1,0),
        (24857,35310,0.69,0,1,1,0),
        (24857,35311,0.72,0,1,1,0),
        (7800,4413,0.5,0,1,1,0);

        -- Knot Thimblejack's Cache of Dire Maul went with 4.0.3a: its spawn and what it held. 18518 and 18519 are
        -- removed by the smithing and leatherworking update.
        DELETE FROM `gameobject` WHERE `guid` = 71524 AND `id` = 179501;
        DELETE FROM `gameobject_loot_template` WHERE `entry` = 179501 AND `item` NOT IN (18518,18519);
        UPDATE `gameobject_template` SET `data1` = 0 WHERE `entry` = 179501;
        -- the end of Free Knot! brought the chest up
        DELETE FROM `db_scripts` WHERE `script_type` = 1 AND `id` = 5525 AND `datalong` = 71524;
        UPDATE `quest_template` SET `CompleteScript` = 0 WHERE `entry` IN (5525,7429) AND `CompleteScript` = 5525;

        -- Rustic Workman's Shirt drops with the other Northrend shirts, far more rarely
        DELETE FROM `conditions` WHERE `condition_entry` = 57851;
        INSERT INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`) VALUES
        (57851,28,55999,42178);
        DELETE FROM `reference_loot_template` WHERE `entry` = 42172 AND `item` = 42178;
        INSERT INTO `reference_loot_template` (`entry`, `item`, `ChanceOrQuestChance`, `groupid`, `mincountOrRef`,
            `maxcount`, `condition_id`) VALUES
        (42172,42178,1.3,0,1,1,57851);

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
