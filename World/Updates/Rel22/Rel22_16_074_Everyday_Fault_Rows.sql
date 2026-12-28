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
    SET @cOldContent = '073';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '074';
    SET @cNewDescription = 'Everyday_Fault_Rows';
    SET @cNewComment = 'Everyday fault rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- EventAI action 17 writes only UNIT_FIELD_POWER1 (27); the rows below carried older field numbers.
        -- Velinde Starsong kneels at spawn (stand state 8).
        UPDATE `creature_ai_scripts` SET `action1_type` = 47, `action1_param1` = 8, `action1_param2` = 0 WHERE `id` = 394601;
        -- Exhausted Vrykul sit while out of combat (stand state 1).
        UPDATE `creature_ai_scripts` SET `action1_type` = 47, `action1_param1` = 1, `action1_param2` = 0 WHERE `id` = 3014602;
        -- Churn turns hostile again after two minutes: back to its template faction.
        UPDATE `creature_ai_scripts` SET `action1_type` = 2, `action1_param1` = 0, `action1_param2` = 0 WHERE `id` = 2541807;
        -- Obsidian Eradicator and Nullifier are kept at 0 mana out of combat.
        UPDATE `creature_ai_scripts` SET `action1_param1` = 27 WHERE `id` IN (1526201, 1531201);
        -- Obsidian Eradicator is back at 0 mana after Shock Blast.
        UPDATE `creature_ai_scripts` SET `action2_param1` = 27 WHERE `id` = 1526204;

        -- A subdued drake hatchling evades when the Subdued aura runs out: the aura script of Subdued (46675, effect 0).
        DELETE FROM `script_binding` WHERE `ScriptName` = 'aura_spell_drake_subdued' AND `bind` = 46675;
        INSERT INTO `script_binding` (`type`, `ScriptName`, `bind`, `data`) VALUES (5, 'aura_spell_drake_subdued', 46675, 0);

        -- Shaman totems: the retail 4.3.4 captures show unit flags 8 (added by the engine at the summon) on totems,
        -- and 2056 on the Grounding Totem, so the rows carry no 0x10 / 0x8 of their own.
        UPDATE `creature_template` SET `UnitFlags` = 0 WHERE `Entry` IN (2523, 2630, 3527, 3573, 5873, 5874, 5927, 5929, 5950, 6112, 15439, 15447);
        UPDATE `creature_template` SET `UnitFlags` = 2048 WHERE `Entry` = 5925;
        -- The Fire Elemental Totem stands on the ground (InhabitType 3 added the flying bit).
        UPDATE `creature_template` SET `InhabitType` = 1 WHERE `Entry` = 15439;

        -- Twelve bosses of older content have no resistances: no 4.3.4 source holds the old values.
        UPDATE `creature_template` SET `ResistanceHoly` = 0, `ResistanceFire` = 0, `ResistanceNature` = 0, `ResistanceFrost` = 0, `ResistanceShadow` = 0, `ResistanceArcane` = 0
        WHERE `Entry` IN (2425, 3516, 10184, 11981, 11983, 12017, 12056, 15691, 19514, 22917, 22997, 36538);
        -- Warsong Gulch, Arathi Basin and Eye of the Storm start with the client's own minimum a side (BattlemasterList.dbc).
        UPDATE `battleground_template` SET `MinPlayersPerTeam` = 5 WHERE `id` = 2;
        UPDATE `battleground_template` SET `MinPlayersPerTeam` = 8 WHERE `id` IN (3, 7);

        -- Proc rows with a chance of 0 for spells the client gives no chance: they never fired.
        -- Elune's Wrath is spent by the next Starfire; Meteor Fists splits its holder's melee hit.
        UPDATE `spell_proc_event` SET `CustomChance` = 100 WHERE `entry` IN (64823, 66808, 68160);

        -- the row of a script that is gone
        DELETE FROM `spell_proc_event` WHERE `entry` = 29441;

        -- Hunter rares of Mount Hyjal and the Molten Front ignore Taunt and Distracting Shot (ExtraFlags 256).
        UPDATE `creature_template` SET `ExtraFlags` = `ExtraFlags` | 256 WHERE `Entry` IN (50815, 50959, 54318, 54319, 54320, 54321, 54322, 54323, 54324, 54338);

        -- Creatures that give no experience (ExtraFlags 64): Deep Murloc Drudge (and heroic), farm creatures.
        UPDATE `creature_template` SET `ExtraFlags` = `ExtraFlags` | 64 WHERE `Entry` IN (39960, 49066, 3252, 25582, 28108, 30698, 31152, 36660, 40066, 42916, 44076, 45616, 45618, 45642, 45648, 45649, 46561, 46838);

        -- Farm creatures that give no loot: the quest drops stay.
        DELETE FROM `creature_loot_template` WHERE `entry` IN (3252, 28108, 30698, 40066, 42916, 44076, 45616, 45618, 45642, 45648, 45649, 46838) AND `ChanceOrQuestChance` >= 0;
        -- Those with no quest drop have no loot table and no money left.
        UPDATE `creature_template` SET `LootId` = 0 WHERE `Entry` IN (30698, 42916, 45616, 45618, 45642, 45648, 45649);
        UPDATE `creature_template` SET `MinLootGold` = 0, `MaxLootGold` = 0 WHERE `Entry` IN (42916, 45616, 45618, 45642, 45648, 45649);
        -- Silithid Swarmer cannot be skinned; Wailing Weed cannot be gathered or picked.
        DELETE FROM `skinning_loot_template` WHERE `entry` IN (3252, 40066);
        UPDATE `creature_template` SET `SkinningLootId` = 0 WHERE `Entry` IN (3252, 40066);
        DELETE FROM `pickpocketing_loot_template` WHERE `entry` = 40066;
        UPDATE `creature_template` SET `PickpocketLootId` = 0 WHERE `Entry` = 40066;

        -- Stone Bat, Crushcog Sentry-Bot and Crushcog Battle Suit cannot be skinned.
        DELETE FROM `skinning_loot_template` WHERE `entry` IN (42523, 42291, 42226);
        UPDATE `creature_template` SET `SkinningLootId` = 0 WHERE `Entry` IN (42523, 42291, 42226);
        -- Young and Mangy Nightsaber are skinned as the other nightsabers of Teldrassil.
        UPDATE `creature_template` SET `SkinningLootId` = 2033 WHERE `Entry` IN (2031, 2032);
        -- Drained Venomblood Scorpid is skinned as the Venomblood Scorpid.
        UPDATE `creature_template` SET `SkinningLootId` = 45859 WHERE `Entry` = 47750;

        -- Twilight Defiler, Twilight Heretic and Fallen Hero's Spirit have no pockets to pick.
        DELETE FROM `pickpocketing_loot_template` WHERE `entry` IN (32149, 44680, 44681);
        UPDATE `creature_template` SET `PickpocketLootId` = 0 WHERE `Entry` IN (32149, 44680, 44681);

        -- The heroic Shadow Charger and Fel Steed, level 85, share the skins of their low-level selves: tables of their own.
        DELETE FROM `skinning_loot_template` WHERE `entry` IN (48967, 48968);
        INSERT INTO `skinning_loot_template` (`entry`, `item`, `ChanceOrQuestChance`, `groupid`, `mincountOrRef`, `maxcount`, `condition_id`) VALUES
        (48967, 52976, 100, 0, 1, 1, 0),
        (48968, 52976, 100, 0, 1, 1, 0);
        UPDATE `creature_template` SET `SkinningLootId` = `Entry` WHERE `Entry` IN (48967, 48968);

        -- Low-level creatures give no Cataclysm leather or scales.
        DELETE FROM `skinning_loot_template` WHERE `entry` IN (3864, 3865, 5185, 12123, 34350, 34351, 36047, 36206, 37740, 41293, 44110, 45664, 48191, 48192) AND `item` IN (52976, 52980, 52982);
        -- Hammerhead Shark had nothing else.
        UPDATE `creature_template` SET `SkinningLootId` = 0 WHERE `Entry` = 5185;

        -- No epic loot from the non-elite creatures of Zul'Aman and Zul'Gurub.
        DELETE FROM `creature_loot_template` WHERE `entry` IN (23586, 24047, 24064, 52089, 52323, 52373, 52375, 52376, 52377, 52379, 52434, 52435, 52436, 52437, 53021) AND `item` IN (67129, 67130, 67131, 67132, 67133, 67134, 67135, 67136, 67137, 67138, 67139, 67140, 67141, 67142, 67143, 67144, 67145, 67146, 67147, 67148, 67149, 67150, 69796, 69797, 69798, 69799, 69800, 69801, 69802, 69803);
        -- Reference 31318 is all epics.
        DELETE FROM `creature_loot_template` WHERE `entry` IN (23586, 24047, 24064) AND `item` = 31318 AND `mincountOrRef` = -31318;
        -- Reference 23802 holds epics among others: the three get the others only, at the same chance for each.
        DELETE FROM `reference_loot_template` WHERE `entry` = 238021;
        INSERT INTO `reference_loot_template` (`entry`, `item`, `ChanceOrQuestChance`, `groupid`, `mincountOrRef`, `maxcount`, `condition_id`)
        SELECT 238021, `item`, `ChanceOrQuestChance`, `groupid`, `mincountOrRef`, `maxcount`, `condition_id` FROM `reference_loot_template`
        WHERE `entry` = 23802 AND `item` IN (22926, 23802, 24164, 24165, 24166, 24167, 24168, 24169, 24170, 24171, 25905, 25906, 25907, 25909, 28279, 28280, 32411);
        UPDATE `creature_loot_template` SET `item` = 238021, `mincountOrRef` = -238021, `ChanceOrQuestChance` = 0.3333 WHERE `entry` IN (23586, 24047, 24064) AND `item` = 23802 AND `mincountOrRef` = -23802;

        -- The Prophet Skeram, Lord Kri, Princess Yauj and Vem give no reputation.
        DELETE FROM `creature_onkill_reputation` WHERE `creature_id` IN (15263, 15511, 15543, 15544);
        -- Fallen Warrior, Wrathbone Sorcerer and Wrathbone Reaver (and heroic) give no reputation.
        DELETE FROM `creature_onkill_reputation` WHERE `creature_id` IN (36841, 37728, 37729, 37612, 37730, 37731);

        -- Elemental Goo always drops from elementals for the daily quest.
        UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -100 WHERE `item` = 52506 AND `entry` IN (38896, 39344, 39370, 39373, 39414, 39415, 39706, 39844, 39939, 39994, 40004, 40021, 40023, 40033, 40170, 40229, 40272, 40273, 40464, 40709, 40841, 40925, 40998, 42210, 42475, 42527, 42766, 42780, 42789, 42810, 42925, 43026, 43254, 43258, 43374, 43480, 43876, 44011, 44076, 44220, 44257, 44259, 44683, 45084, 45358, 45477, 45755, 45912, 45915, 45917, 45922, 46327, 46328, 46329, 46838, 46911, 46991, 47081, 47150, 47151, 47226, 47728, 48015, 48016, 48533, 49642, 51672, 52107, 52219, 52300, 52503, 52504, 52663, 52794, 52816, 53264);
        -- Wandering Soul always drops the Cursed Femur.
        UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -100 WHERE `entry` = 46586 AND `item` = 62808;
        -- Balboa drops no Basalt Rockling.
        DELETE FROM `creature_loot_template` WHERE `entry` = 35759 AND `item` = 49765;
        -- Neferset Looter drops Design: Figurine - Demon Panther, at the chance of its other designs.
        DELETE FROM `creature_loot_template` WHERE `entry` = 48627 AND `item` = 52500;
        INSERT INTO `creature_loot_template` (`entry`, `item`, `ChanceOrQuestChance`, `groupid`, `mincountOrRef`, `maxcount`, `condition_id`) VALUES (48627, 52500, 0.05, 0, 1, 1, 0);

        -- Wake of Destruction asks for 10 naga.
        UPDATE `quest_template` SET `ReqCreatureOrGOCount1` = 10 WHERE `entry` = 25887;
        -- Bario Matalli and Shazdar sell Cocoa Beans.
        DELETE FROM `npc_vendor` WHERE `entry` IN (49701, 49737) AND `item` = 62786;
        INSERT INTO `npc_vendor` (`entry`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `condition_id`) VALUES (49701, 62786, 0, 0, 0, 0), (49737, 62786, 0, 0, 0, 0);
        -- Corpse Dust and Infernal Stone are not sold.
        DELETE FROM `npc_vendor` WHERE `item` IN (37201, 5565);
        DELETE FROM `npc_vendor_template` WHERE `item` IN (37201, 5565);
        -- Kilix the Unraveler no longer offers All Things in Good Time.
        DELETE FROM `quest_relations` WHERE `actor` = 0 AND `entry` = 26653 AND `quest` = 13190 AND `role` = 0;
        -- Journey to Undercity for the Horde but blood elves (who have their own): High Executor Mavren gives it after The Lady's Necklace.
        UPDATE `quest_template` SET `PrevQuestId` = 9175, `RequiredRaces` = 434 WHERE `entry` = 9177;
        DELETE FROM `quest_relations` WHERE `actor` = 0 AND `entry` = 16252 AND `quest` = 9177 AND `role` = 0;
        INSERT INTO `quest_relations` (`actor`, `entry`, `quest`, `role`) VALUES (0, 16252, 9177, 0);

        -- Sulfuron Spire waters fish as their zone does, without Volatile Fire.
        DELETE FROM `fishing_loot_template` WHERE `entry` = 5039;
        INSERT INTO `fishing_loot_template` (`entry`, `item`, `ChanceOrQuestChance`, `groupid`, `mincountOrRef`, `maxcount`, `condition_id`)
        SELECT 5039, `item`, `ChanceOrQuestChance`, `groupid`, `mincountOrRef`, `maxcount`, `condition_id` FROM `fishing_loot_template` WHERE `entry` = 616 AND `item` <> 52325;

        -- Deepsea Sagefish schools stand where the Algaefin Rockfish schools were; one place already had both.
        DELETE FROM `gameobject` WHERE `guid` = 215558 AND `id` = 202781;
        UPDATE `gameobject` SET `id` = 208311 WHERE `id` = 202781;

        -- Impsy is immune to Enslave Demon (charm).
        UPDATE `creature_template` SET `MechanicImmuneMask` = `MechanicImmuneMask` | 1 WHERE `Entry` = 47339;
        -- Twilight Juggernaut is immune to Death Grip (grip).
        UPDATE `creature_template` SET `MechanicImmuneMask` = `MechanicImmuneMask` | 32 WHERE `Entry` = 41031;
        -- Tank, Problim and Cavern Crawler are immune to crowd control (the loss of control and movement mechanics).
        UPDATE `creature_template` SET `MechanicImmuneMask` = `MechanicImmuneMask` | 617299667 WHERE `Entry` IN (46608, 47593, 51478);

        -- Alchemy masteries on Cataclysm recipes: potions for the Potion Master (28675), elixirs and flasks for the Elixir
        -- Master (28677), chances as the Northrend rows of the same mastery.
        DELETE FROM `skill_extra_item_template` WHERE `spellId` IN (80269,80477,80478,80480,80481,80482,80484,80487,80488,80490,80491,80492,80493,80494,80495,80496,80497,80498,80719,80720,80721,80723,80724,80725,80726,93935,94162);
        INSERT INTO `skill_extra_item_template` (`spellId`,`requiredSpecialization`,`additionalCreateChance`,`additionalMaxNum`) VALUES
        (80269,28675,14,4),(80478,28675,14,4),(80481,28675,14,4),(80482,28675,14,4),(80487,28675,14,4),(80490,28675,14,4),
        (80494,28675,14,4),(80495,28675,14,4),(80496,28675,14,4),(80498,28675,14,4),(80725,28675,14,4),(80726,28675,14,4),
        (93935,28675,14,4),
        (80477,28677,17,4),(80480,28677,17,4),(80484,28677,17,4),(80488,28677,17,4),(80491,28677,17,4),(80492,28677,17,4),
        (80493,28677,17,4),(80497,28677,17,4),
        (80719,28677,17,8),(80720,28677,17,8),(80721,28677,17,8),(80723,28677,17,8),(80724,28677,17,8),(94162,28677,17,8);


        -- Darkmoon Card: Volcano: the client's own flags (spell damage, periodic damage), not a melee swing; cooldown kept.
        UPDATE `spell_proc_event` SET `procFlags`=0 WHERE `entry`=89088;

        -- Darkmoon Card: Tsunami and Fall of Mortality hear heal over time ticks beside direct heals (procEx 0x40003), with
        -- the client's proc flags; a school mask keeps Fall of Mortality's paladin class mask from filtering the heals out.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (89183,91186,92333);
        INSERT INTO `spell_proc_event` (`entry`,`SchoolMask`,`SpellFamilyName`,`SpellFamilyMaskA0`,`SpellFamilyMaskA1`,`SpellFamilyMaskA2`,`SpellFamilyMaskB0`,`SpellFamilyMaskB1`,`SpellFamilyMaskB2`,`SpellFamilyMaskC0`,`SpellFamilyMaskC1`,`SpellFamilyMaskC2`,`procFlags`,`procEx`,`ppmRate`,`CustomChance`,`Cooldown`) VALUES
        (89183,0,0,0,0,0,0,0,0,0,0,0,0,262147,0,0,0),
        (91186,127,0,0,0,0,0,0,0,0,0,0,0,262147,0,0,45000),
        (92333,127,0,0,0,0,0,0,0,0,0,0,0,262147,0,0,75000);

        -- Binding Heal: low threat, half of a normal heal's (spell text "Low threat", era threat guide).
        DELETE FROM `spell_threat` WHERE `entry` = 32546;
        INSERT INTO `spell_threat` (`entry`, `Threat`, `multiplier`, `ap_bonus`) VALUES (32546, 0, 0.5, 0);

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
