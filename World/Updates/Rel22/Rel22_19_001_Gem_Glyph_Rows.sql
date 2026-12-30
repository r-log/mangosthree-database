-- ----------------------------------------------------------------
-- Jewelcrafting and Inscription rows of 4.3.4: the perfect gems a cut may make (new table
-- `skill_perfect_item_template`), jewelcrafting trainer lists, three designs of Magisters' Terrace, glyphs taught by
-- inscription research, gems per prospect and pigments per milling.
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
    SET @cOldContent = '009';

    SET @cNewVersion = '22';
    SET @cNewStructure = '19';
    SET @cNewContent = '001';
    SET @cNewDescription = 'Gem_Glyph_Rows';
    SET @cNewComment = 'gem, enchanting and glyph rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        -- a CREATE TABLE commits by itself, so it stands before the transaction
        CREATE TABLE IF NOT EXISTS `skill_perfect_item_template` (
          `spellId` mediumint(8) unsigned NOT NULL DEFAULT 0 COMMENT 'Gem cut spell.',
          `perfectItemType` mediumint(8) unsigned NOT NULL DEFAULT 0 COMMENT 'Perfect gem it may make instead (item entry).',
          `perfectCreateChance` float NOT NULL DEFAULT 0 COMMENT 'Chance in percent.',
          PRIMARY KEY (`spellId`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8;

        START TRANSACTION;

        -- the perfect cuts of the uncommon gems
        DELETE FROM `skill_perfect_item_template`;
        INSERT INTO `skill_perfect_item_template` (`spellId`, `perfectItemType`, `perfectCreateChance`) VALUES
        (53831,41432,20),
        (53832,41433,20),
        (53843,41439,20),
        (53844,41435,20),
        (53845,41436,20),
        (53852,41438,20),
        (53854,41447,20),
        (53856,41446,20),
        (53857,41445,20),
        (53859,41461,20),
        (53860,41450,20),
        (53861,41454,20),
        (53865,41455,20),
        (53869,41451,20),
        (53870,41456,20),
        (53871,41453,20),
        (53872,41492,20),
        (53873,41488,20),
        (53874,41483,20),
        (53875,41499,20),
        (53876,41489,20),
        (53877,41429,20),
        (53879,41487,20),
        (53880,41485,20),
        (53882,41495,20),
        (53883,41502,20),
        (53884,41486,20),
        (53885,41497,20),
        (53891,41490,20),
        (53892,41482,20),
        (53893,41498,20),
        (53894,41452,20),
        (53917,41481,20),
        (53918,41458,20),
        (53919,41476,20),
        (53920,41466,20),
        (53921,41457,20),
        (53922,41470,20),
        (53923,41469,20),
        (53924,41471,20),
        (53925,41465,20),
        (53932,41472,20),
        (53933,41474,20),
        (53934,41441,20),
        (53941,41440,20),
        (53943,41443,20),
        (54017,41437,20),
        (73222,52176,20),
        (73223,52175,20),
        (73224,52174,20),
        (73225,52173,20),
        (73226,52172,20),
        (73227,52171,20),
        (73228,52170,20),
        (73229,52169,20),
        (73230,52168,20),
        (73231,52167,20),
        (73232,52166,20),
        (73233,52165,20),
        (73234,52164,20),
        (73239,52163,20),
        (73240,52162,20),
        (73241,52161,20),
        (73242,52160,20),
        (73243,52159,20),
        (73244,52158,20),
        (73245,52157,20),
        (73246,52156,20),
        (73247,52155,20),
        (73248,52154,20),
        (73249,52153,20),
        (73250,52152,20),
        (73258,52151,20),
        (73259,52150,20),
        (73260,52149,20),
        (73262,52148,20),
        (73263,52147,20),
        (73264,52146,20),
        (73265,52145,20),
        (73266,52144,20),
        (73267,52143,20),
        (73268,52142,20),
        (73269,52141,20),
        (73270,52140,20),
        (73271,52139,20),
        (73272,52138,20),
        (73273,52137,20),
        (73274,52136,20),
        (73275,52135,20),
        (73276,52134,20),
        (73277,52133,20),
        (73278,52132,20),
        (73279,52131,20),
        (73280,52130,20),
        (73281,52129,20);

        -- jewelcrafting trainers: Brilliant Blood Garnet is a vendor's design, and these other spells belong to no
        -- jewelcrafting recipe; Stardust is theirs to teach
        DELETE FROM `npc_trainer` WHERE `reqskill` = 755 AND `spell` IN (28903,28938,34069,53834,53835,53853,53855,53862,53863,53864,53866,53867,53868,53878,53881,53886,53887,53889,53890,53916,53926,53927,53928,53930,53931,53940,53947,53953,53956,53969,53989,54007);
        DELETE FROM `npc_trainer` WHERE `spell` = 73622 AND `entry` IN (5388,15501,18751,18774,19063,19539,19775,19778,26915,26960,26982,26997,28701,33590,33614,33637,33680,46675,52586,52587,52657);
        INSERT INTO `npc_trainer` (`entry`, `spell`, `spellcost`, `reqskill`, `reqskillvalue`, `reqlevel`) VALUES
        (5388,73622,30000,755,435,0),
        (15501,73622,30000,755,435,0),
        (18751,73622,30000,755,435,0),
        (18774,73622,30000,755,435,0),
        (19063,73622,30000,755,435,0),
        (19539,73622,30000,755,435,0),
        (19775,73622,30000,755,435,0),
        (19778,73622,30000,755,435,0),
        (26915,73622,30000,755,435,0),
        (26960,73622,30000,755,435,0),
        (26982,73622,30000,755,435,0),
        (26997,73622,30000,755,435,0),
        (28701,73622,30000,755,435,0),
        (33590,73622,30000,755,435,0),
        (33614,73622,30000,755,435,0),
        (33637,73622,30000,755,435,0),
        (33680,73622,30000,755,435,0),
        (46675,73622,30000,755,435,0),
        (52586,73622,30000,755,435,0),
        (52587,73622,30000,755,435,0),
        (52657,73622,30000,755,435,0);

        -- Kael'thas in Magisters' Terrace also drops the three jewelcrafting designs
        DELETE FROM `creature_loot_template` WHERE `entry` IN (24664,24857) AND `item` IN (35304,35305,35307);
        INSERT INTO `creature_loot_template`
          (`entry`, `item`, `ChanceOrQuestChance`, `groupid`, `mincountOrRef`, `maxcount`, `condition_id`) VALUES
        (24664,35304,0.86,0,1,1,0),
        (24664,35305,0.88,0,1,1,0),
        (24664,35307,0.82,0,1,1,0),
        (24857,35304,0.86,0,1,1,0),
        (24857,35305,0.88,0,1,1,0),
        (24857,35307,0.82,0,1,1,0);

        -- glyphs inscription research teaches; Glyph of Righteousness is no trainer's
        DELETE FROM `npc_trainer` WHERE `reqskill` = 773 AND `spell` = 57032;
        DELETE FROM `skill_discovery_template` WHERE (`spellId`,`reqSpell`) IN ((57032,61288),(98398,61177),(101057,61177),(107907,61288));
        INSERT INTO `skill_discovery_template` (`spellId`, `reqSpell`, `reqSkillValue`, `chance`) VALUES
        (57032,61288,155,100),
        (98398,61177,430,100),
        (101057,61177,430,100),
        (107907,61288,105,100);

        -- the Book of Glyph Mastery asks its skill itself and its spell has none: Glyph of Vanish could never come
        UPDATE `skill_discovery_template` SET `reqSkillValue` = 0 WHERE `spellId` = 94711 AND `reqSpell` = 64323;

        -- prospecting: a green gem of Obsidium or Elementium comes singly, Pyrite gives 1 to 3 Volatile Earth
        UPDATE `prospecting_loot_template` SET `maxcount` = 1 WHERE `entry` IN (53038,52185)
          AND `item` IN (52177,52178,52179,52180,52181,52182);
        UPDATE `prospecting_loot_template` SET `maxcount` = 3 WHERE `entry` = 52183 AND `item` = 52327;

        -- milling: Azshara's Veil gives 2 to 3 pigments; item 52989 does not exist
        UPDATE `milling_loot_template` SET `maxcount` = 3 WHERE `entry` = 52985 AND `item` = 61979;
        DELETE FROM `milling_loot_template` WHERE `entry` = 52989;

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
