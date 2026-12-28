-- ----------------------------------------------------------------
-- Everyday fault rows (the 4.3.4 client data, build 15595, retail captures and Blizzard's own notes of 2010 to 2012).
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
    SET @cOldContent = '074';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '075';
    SET @cNewDescription = 'Everyday_Fault_Rows_2';
    SET @cNewComment = 'Everyday fault rows, part two';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Backlash (34935 and its ranks): normal and critical hits, and a physical ability absorbed whole (1027 = 1|2|1024).
        UPDATE `spell_proc_event` SET `procEx` = 1027 WHERE `entry` = 34935;

        -- Binding Heal: half the threat of a normal heal (the client's text: Low threat), 0.25 a point healed.
        DELETE FROM `spell_threat` WHERE `entry` = 32546;
        INSERT INTO `spell_threat` (`entry`, `Threat`, `multiplier`, `ap_bonus`) VALUES (32546, 0, 0.5, 0);

        -- Hammerhead Shark: skinned as a plain level 25 beast (Light and Medium Leather, now and then a hide), the table of
        -- the Mottled Scytheclaw.
        UPDATE `creature_template` SET `SkinningLootId` = 1022 WHERE `Entry` = 5185;

        -- Water Elemental: health and mana are estimates between two known points, level 14 (a retail log) and level 85,
        -- on a curve of a constant ratio a level; levels 1 to 9 run in a straight line up to level 10. The owner's shares come
        -- on top of these.
        UPDATE `pet_levelstats` SET `hp` = 4, `mana` = 19 WHERE `creature_entry` = 510 AND `level` = 1;
        UPDATE `pet_levelstats` SET `hp` = 9, `mana` = 39 WHERE `creature_entry` = 510 AND `level` = 2;
        UPDATE `pet_levelstats` SET `hp` = 13, `mana` = 58 WHERE `creature_entry` = 510 AND `level` = 3;
        UPDATE `pet_levelstats` SET `hp` = 17, `mana` = 78 WHERE `creature_entry` = 510 AND `level` = 4;
        UPDATE `pet_levelstats` SET `hp` = 22, `mana` = 97 WHERE `creature_entry` = 510 AND `level` = 5;
        UPDATE `pet_levelstats` SET `hp` = 26, `mana` = 117 WHERE `creature_entry` = 510 AND `level` = 6;
        UPDATE `pet_levelstats` SET `hp` = 30, `mana` = 136 WHERE `creature_entry` = 510 AND `level` = 7;
        UPDATE `pet_levelstats` SET `hp` = 35, `mana` = 155 WHERE `creature_entry` = 510 AND `level` = 8;
        UPDATE `pet_levelstats` SET `hp` = 39, `mana` = 175 WHERE `creature_entry` = 510 AND `level` = 9;
        UPDATE `pet_levelstats` SET `hp` = 43, `mana` = 194 WHERE `creature_entry` = 510 AND `level` = 10;
        UPDATE `pet_levelstats` SET `hp` = 46, `mana` = 203 WHERE `creature_entry` = 510 AND `level` = 11;
        UPDATE `pet_levelstats` SET `hp` = 49, `mana` = 213 WHERE `creature_entry` = 510 AND `level` = 12;
        UPDATE `pet_levelstats` SET `hp` = 52, `mana` = 223 WHERE `creature_entry` = 510 AND `level` = 13;
        UPDATE `pet_levelstats` SET `hp` = 55, `mana` = 234 WHERE `creature_entry` = 510 AND `level` = 14;
        UPDATE `pet_levelstats` SET `hp` = 58, `mana` = 245 WHERE `creature_entry` = 510 AND `level` = 15;
        UPDATE `pet_levelstats` SET `hp` = 62, `mana` = 257 WHERE `creature_entry` = 510 AND `level` = 16;
        UPDATE `pet_levelstats` SET `hp` = 66, `mana` = 269 WHERE `creature_entry` = 510 AND `level` = 17;
        UPDATE `pet_levelstats` SET `hp` = 70, `mana` = 282 WHERE `creature_entry` = 510 AND `level` = 18;
        UPDATE `pet_levelstats` SET `hp` = 74, `mana` = 295 WHERE `creature_entry` = 510 AND `level` = 19;
        UPDATE `pet_levelstats` SET `hp` = 79, `mana` = 309 WHERE `creature_entry` = 510 AND `level` = 20;
        UPDATE `pet_levelstats` SET `hp` = 84, `mana` = 324 WHERE `creature_entry` = 510 AND `level` = 21;
        UPDATE `pet_levelstats` SET `hp` = 89, `mana` = 340 WHERE `creature_entry` = 510 AND `level` = 22;
        UPDATE `pet_levelstats` SET `hp` = 95, `mana` = 356 WHERE `creature_entry` = 510 AND `level` = 23;
        UPDATE `pet_levelstats` SET `hp` = 100, `mana` = 373 WHERE `creature_entry` = 510 AND `level` = 24;
        UPDATE `pet_levelstats` SET `hp` = 107, `mana` = 391 WHERE `creature_entry` = 510 AND `level` = 25;
        UPDATE `pet_levelstats` SET `hp` = 113, `mana` = 409 WHERE `creature_entry` = 510 AND `level` = 26;
        UPDATE `pet_levelstats` SET `hp` = 120, `mana` = 429 WHERE `creature_entry` = 510 AND `level` = 27;
        UPDATE `pet_levelstats` SET `hp` = 128, `mana` = 449 WHERE `creature_entry` = 510 AND `level` = 28;
        UPDATE `pet_levelstats` SET `hp` = 136, `mana` = 471 WHERE `creature_entry` = 510 AND `level` = 29;
        UPDATE `pet_levelstats` SET `hp` = 144, `mana` = 493 WHERE `creature_entry` = 510 AND `level` = 30;
        UPDATE `pet_levelstats` SET `hp` = 153, `mana` = 517 WHERE `creature_entry` = 510 AND `level` = 31;
        UPDATE `pet_levelstats` SET `hp` = 162, `mana` = 541 WHERE `creature_entry` = 510 AND `level` = 32;
        UPDATE `pet_levelstats` SET `hp` = 173, `mana` = 567 WHERE `creature_entry` = 510 AND `level` = 33;
        UPDATE `pet_levelstats` SET `hp` = 183, `mana` = 594 WHERE `creature_entry` = 510 AND `level` = 34;
        UPDATE `pet_levelstats` SET `hp` = 195, `mana` = 623 WHERE `creature_entry` = 510 AND `level` = 35;
        UPDATE `pet_levelstats` SET `hp` = 207, `mana` = 652 WHERE `creature_entry` = 510 AND `level` = 36;
        UPDATE `pet_levelstats` SET `hp` = 220, `mana` = 683 WHERE `creature_entry` = 510 AND `level` = 37;
        UPDATE `pet_levelstats` SET `hp` = 233, `mana` = 716 WHERE `creature_entry` = 510 AND `level` = 38;
        UPDATE `pet_levelstats` SET `hp` = 248, `mana` = 750 WHERE `creature_entry` = 510 AND `level` = 39;
        UPDATE `pet_levelstats` SET `hp` = 263, `mana` = 786 WHERE `creature_entry` = 510 AND `level` = 40;
        UPDATE `pet_levelstats` SET `hp` = 279, `mana` = 824 WHERE `creature_entry` = 510 AND `level` = 41;
        UPDATE `pet_levelstats` SET `hp` = 297, `mana` = 863 WHERE `creature_entry` = 510 AND `level` = 42;
        UPDATE `pet_levelstats` SET `hp` = 315, `mana` = 904 WHERE `creature_entry` = 510 AND `level` = 43;
        UPDATE `pet_levelstats` SET `hp` = 335, `mana` = 947 WHERE `creature_entry` = 510 AND `level` = 44;
        UPDATE `pet_levelstats` SET `hp` = 355, `mana` = 992 WHERE `creature_entry` = 510 AND `level` = 45;
        UPDATE `pet_levelstats` SET `hp` = 377, `mana` = 1040 WHERE `creature_entry` = 510 AND `level` = 46;
        UPDATE `pet_levelstats` SET `hp` = 401, `mana` = 1089 WHERE `creature_entry` = 510 AND `level` = 47;
        UPDATE `pet_levelstats` SET `hp` = 426, `mana` = 1141 WHERE `creature_entry` = 510 AND `level` = 48;
        UPDATE `pet_levelstats` SET `hp` = 452, `mana` = 1196 WHERE `creature_entry` = 510 AND `level` = 49;
        UPDATE `pet_levelstats` SET `hp` = 480, `mana` = 1253 WHERE `creature_entry` = 510 AND `level` = 50;
        UPDATE `pet_levelstats` SET `hp` = 510, `mana` = 1312 WHERE `creature_entry` = 510 AND `level` = 51;
        UPDATE `pet_levelstats` SET `hp` = 542, `mana` = 1375 WHERE `creature_entry` = 510 AND `level` = 52;
        UPDATE `pet_levelstats` SET `hp` = 575, `mana` = 1441 WHERE `creature_entry` = 510 AND `level` = 53;
        UPDATE `pet_levelstats` SET `hp` = 611, `mana` = 1509 WHERE `creature_entry` = 510 AND `level` = 54;
        UPDATE `pet_levelstats` SET `hp` = 649, `mana` = 1581 WHERE `creature_entry` = 510 AND `level` = 55;
        UPDATE `pet_levelstats` SET `hp` = 689, `mana` = 1657 WHERE `creature_entry` = 510 AND `level` = 56;
        UPDATE `pet_levelstats` SET `hp` = 732, `mana` = 1736 WHERE `creature_entry` = 510 AND `level` = 57;
        UPDATE `pet_levelstats` SET `hp` = 777, `mana` = 1819 WHERE `creature_entry` = 510 AND `level` = 58;
        UPDATE `pet_levelstats` SET `hp` = 825, `mana` = 1905 WHERE `creature_entry` = 510 AND `level` = 59;
        UPDATE `pet_levelstats` SET `hp` = 876, `mana` = 1996 WHERE `creature_entry` = 510 AND `level` = 60;
        UPDATE `pet_levelstats` SET `hp` = 931, `mana` = 2091 WHERE `creature_entry` = 510 AND `level` = 61;
        UPDATE `pet_levelstats` SET `hp` = 989, `mana` = 2191 WHERE `creature_entry` = 510 AND `level` = 62;
        UPDATE `pet_levelstats` SET `hp` = 1050, `mana` = 2296 WHERE `creature_entry` = 510 AND `level` = 63;
        UPDATE `pet_levelstats` SET `hp` = 1115, `mana` = 2405 WHERE `creature_entry` = 510 AND `level` = 64;
        UPDATE `pet_levelstats` SET `hp` = 1184, `mana` = 2520 WHERE `creature_entry` = 510 AND `level` = 65;
        UPDATE `pet_levelstats` SET `hp` = 1258, `mana` = 2640 WHERE `creature_entry` = 510 AND `level` = 66;
        UPDATE `pet_levelstats` SET `hp` = 1336, `mana` = 2766 WHERE `creature_entry` = 510 AND `level` = 67;
        UPDATE `pet_levelstats` SET `hp` = 1418, `mana` = 2898 WHERE `creature_entry` = 510 AND `level` = 68;
        UPDATE `pet_levelstats` SET `hp` = 1506, `mana` = 3036 WHERE `creature_entry` = 510 AND `level` = 69;
        UPDATE `pet_levelstats` SET `hp` = 1600, `mana` = 3181 WHERE `creature_entry` = 510 AND `level` = 70;
        UPDATE `pet_levelstats` SET `hp` = 1699, `mana` = 3333 WHERE `creature_entry` = 510 AND `level` = 71;
        UPDATE `pet_levelstats` SET `hp` = 1805, `mana` = 3492 WHERE `creature_entry` = 510 AND `level` = 72;
        UPDATE `pet_levelstats` SET `hp` = 1916, `mana` = 3659 WHERE `creature_entry` = 510 AND `level` = 73;
        UPDATE `pet_levelstats` SET `hp` = 2035, `mana` = 3833 WHERE `creature_entry` = 510 AND `level` = 74;
        UPDATE `pet_levelstats` SET `hp` = 2162, `mana` = 4016 WHERE `creature_entry` = 510 AND `level` = 75;
        UPDATE `pet_levelstats` SET `hp` = 2296, `mana` = 4208 WHERE `creature_entry` = 510 AND `level` = 76;
        UPDATE `pet_levelstats` SET `hp` = 2438, `mana` = 4408 WHERE `creature_entry` = 510 AND `level` = 77;
        UPDATE `pet_levelstats` SET `hp` = 2589, `mana` = 4619 WHERE `creature_entry` = 510 AND `level` = 78;
        UPDATE `pet_levelstats` SET `hp` = 2750, `mana` = 4839 WHERE `creature_entry` = 510 AND `level` = 79;
        UPDATE `pet_levelstats` SET `hp` = 2921, `mana` = 5070 WHERE `creature_entry` = 510 AND `level` = 80;
        UPDATE `pet_levelstats` SET `hp` = 3102, `mana` = 5312 WHERE `creature_entry` = 510 AND `level` = 81;
        UPDATE `pet_levelstats` SET `hp` = 3294, `mana` = 5565 WHERE `creature_entry` = 510 AND `level` = 82;
        UPDATE `pet_levelstats` SET `hp` = 3498, `mana` = 5830 WHERE `creature_entry` = 510 AND `level` = 83;
        UPDATE `pet_levelstats` SET `hp` = 3716, `mana` = 6109 WHERE `creature_entry` = 510 AND `level` = 84;

        -- Gamon: Battle Shout at the start of a fight and every 30 s, Charge at the start and every 15 s while his victim is
        -- out of melee range. The timings are estimates.
        -- His template holds the silenced flag (8192), which would refuse the shout.
        UPDATE `creature_template` SET `AIName` = 'EventAI', `UnitFlags` = `UnitFlags` & ~8192 WHERE `Entry` = 6466;
        DELETE FROM `creature_ai_scripts` WHERE `creature_id` = 6466;
        INSERT INTO `creature_ai_scripts` (`id`, `creature_id`, `event_type`, `event_inverse_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action1_type`, `action1_param1`, `action1_param2`, `action1_param3`, `action2_type`, `action2_param1`, `action2_param2`, `action2_param3`, `action3_type`, `action3_param1`, `action3_param2`, `action3_param3`, `comment`) VALUES
        (646601, 6466, 4, 0, 100, 0, 0, 0, 0, 0, 11, 81219, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Gamon - Cast Battle Shout on Aggro'),
        (646602, 6466, 0, 0, 100, 1, 30000, 30000, 30000, 30000, 11, 81219, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Gamon - Cast Battle Shout'),
        (646603, 6466, 9, 0, 100, 1, 5, 30, 15000, 15000, 11, 81574, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Gamon - Cast Charge out of melee range');

        -- Kill experience, estimates after Blizzard's hotfix notes, which give no numbers: Irestone Rumbler much less, Blackscale
        -- Raider and Blackscale Mistress less, Gnash more.
        UPDATE `creature_template` SET `ExperienceMultiplier` = 0.25 WHERE `Entry` = 42780;
        UPDATE `creature_template` SET `ExperienceMultiplier` = 0.5 WHERE `Entry` IN (45984, 45985);
        UPDATE `creature_template` SET `ExperienceMultiplier` = 1.5 WHERE `Entry` = 40987;

        -- Patriarch Fire Turtle, Unbound Blazing Elemental, Unbound Pyrelord and Unbound Smoldering Elemental drop silver, not
        -- gold (Blizzard's hotfix note), in both raid sizes. The amounts are the old numbers read as silver.
        UPDATE `creature_template` SET `MinLootGold` = 823, `MaxLootGold` = 823 WHERE `Entry` IN (53094, 54150);
        UPDATE `creature_template` SET `MinLootGold` = 783, `MaxLootGold` = 783 WHERE `Entry` IN (53116, 54562);
        UPDATE `creature_template` SET `MinLootGold` = 525, `MaxLootGold` = 525 WHERE `Entry` IN (53167, 54966);
        UPDATE `creature_template` SET `MinLootGold` = 693, `MaxLootGold` = 693 WHERE `Entry` IN (53732, 54967);

        -- Blazebound Elemental: Flameseer's Staff (75206, whose tick casts 74723) shatters it into Unbound Flame Spirits, and it
        -- is gone, with no experience for it.
        UPDATE `creature_template` SET `AIName` = 'EventAI' WHERE `Entry` = 38896;
        DELETE FROM `creature_ai_scripts` WHERE `creature_id` = 38896;
        INSERT INTO `creature_ai_scripts` (`id`, `creature_id`, `event_type`, `event_inverse_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action1_type`, `action1_param1`, `action1_param2`, `action1_param3`, `action2_type`, `action2_param1`, `action2_param2`, `action2_param3`, `action3_type`, `action3_param1`, `action3_param2`, `action3_param3`, `comment`) VALUES
        (3889601, 38896, 8, 0, 100, 0, 74723, -1, 0, 0, 41, 500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Blazebound Elemental - Despawn on Summon Unbound Flamesparks Spellhit');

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
