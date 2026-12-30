-- ----------------------------------------------------------------
-- Echo Isles, the troll starting quests: what stopped them, and what comes after Young and Vicious.
--
-- After Young and Vicious the next givers were there but could not be seen: Tortunga, Morakki and Jornun carry an
-- invisibility only the detection spell 65018 sees through, and no row gave it. Swiftclaw needs 49416 the same way,
-- Zuni 60922. The Proving Pit's option had no NPC flag, so it was never shown. The training targets counted only
-- the first hit. Tameable beasts carried the mark of a player's own creature, which shows a neutral crab as red.
-- echo_isles.cpp scripts the rest: the pit, the whistle, the raptor rope and the ride to the cove.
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
    SET @cOldContent = '003';

    SET @cNewVersion = '22';
    SET @cNewStructure = '18';
    SET @cNewContent = '004';
    SET @cNewDescription = 'Echo_Isles_Quests';
    SET @cNewComment = 'the troll starting quests carry on';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- what the scripts say
        DELETE FROM `script_texts` WHERE `entry` BETWEEN -1001417 AND -1001401;
        INSERT INTO `script_texts` (`entry`, `content_default`, `sound`, `type`, `language`, `emote`, `comment`) VALUES
        (-1001401,'Get in the pit and show us your stuff, boy.',0,0,0,0,'npc_darkspear_jailor SAY_JAILOR_BOY'),
        (-1001402,'Get in the pit and show us your stuff, girl.',0,0,0,0,'npc_darkspear_jailor SAY_JAILOR_GIRL'),
        (-1001403,'The Jailor opens the cage.',0,2,0,0,'npc_darkspear_jailor EMOTE_JAILOR_OPENS'),
        (-1001404,'I sshal ssslaughter you, Darksspear runt!',0,0,0,0,'npc_captive_spitescale_scout SAY_SCOUT_1'),
        (-1001405,'I sshal tasste your blood, landling.',0,0,0,0,'npc_captive_spitescale_scout SAY_SCOUT_2'),
        (-1001406,'The Sssea Witch will kill you all.',0,0,0,0,'npc_captive_spitescale_scout SAY_SCOUT_3'),
        (-1001407,'They sssend you to your death, youngling.',0,0,0,0,'npc_captive_spitescale_scout SAY_SCOUT_4'),
        (-1001408,'%s waves its horn at you.',0,2,0,0,'npc_lost_bloodtalon_hatchling EMOTE_HATCHLING_1'),
        (-1001409,'%s bobbles after you happily.',0,2,0,0,'npc_lost_bloodtalon_hatchling EMOTE_HATCHLING_2'),
        (-1001410,'%s taps his little claws on the ground as he runs to you.',0,2,0,0,'npc_lost_bloodtalon_hatchling EMOTE_HATCHLING_3'),
        (-1001411,'%s yips in appreciation.',0,2,0,0,'npc_lost_bloodtalon_hatchling EMOTE_HATCHLING_4'),
        (-1001412,'%s bounces up and down.',0,2,0,0,'npc_lost_bloodtalon_hatchling EMOTE_HATCHLING_5'),
        (-1001413,'%s skips after you.',0,2,0,0,'npc_lost_bloodtalon_hatchling EMOTE_HATCHLING_6'),
        (-1001414,'%s lets out a little screech.',0,2,0,0,'npc_lost_bloodtalon_hatchling EMOTE_HATCHLING_7'),
        (-1001415,'%s almost falls on his face in excitement.',0,2,0,0,'npc_lost_bloodtalon_hatchling EMOTE_HATCHLING_8'),
        (-1001416,'Swiftclaw isn\'t stopping! Steer him back to the raptor pens near Darkspear Hold.',0,5,0,0,'spell_raptor_rope EMOTE_SWIFTCLAW_RUNS'),
        (-1001417,'Not so fast! Save some for me, mon!',0,0,0,0,'npc_jornun SAY_ZUNI_SAVE_SOME');

        -- which creatures and spells the scripts are for
        DELETE FROM `script_binding` WHERE `ScriptName` IN ('npc_bloodtalon_thrasher_ride', 'npc_captive_spitescale_scout', 'npc_darkspear_jailor', 'npc_jornun', 'npc_lost_bloodtalon_hatchling', 'npc_swiftclaw_ridden', 'spell_bloodtalon_whistle', 'spell_raptor_rope');
        INSERT INTO `script_binding` (`type`, `ScriptName`, `bind`, `data`) VALUES
        (0,'npc_bloodtalon_thrasher_ride',38991,0),
        (0,'npc_captive_spitescale_scout',38142,0),
        (0,'npc_darkspear_jailor',39062,0),
        (0,'npc_jornun',38989,0),
        (0,'npc_lost_bloodtalon_hatchling',39157,0),
        (0,'npc_swiftclaw_ridden',38002,0),
        (4,'spell_bloodtalon_whistle',70874,0),
        (4,'spell_raptor_rope',70927,0);

        -- Swiftclaw on Bloodtalon Shore while he is to be caught; Tortunga, Morakki, Jornun and Zuni in Darkspear Hold after
        -- that, Zuni until the player has followed the others to the cove
        DELETE FROM `spell_area` WHERE `spell` IN (49416, 60922, 65018) AND `area` IN (4863, 4866) AND `quest_start` = 24626;
        INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_start_active`, `quest_end`, `condition_id`, `aura_spell`,
            `racemask`, `gender`, `autocast`) VALUES
        (49416,4863,24626,1,24626,0,0,0,2,1),
        (60922,4866,24626,0,25035,0,0,0,2,1),
        (65018,4866,24626,0,0,0,0,0,2,1);

        -- the whistle calls the hatchlings, and the rope puts the player on Swiftclaw himself, not on an object
        DELETE FROM `spell_script_target` WHERE `entry` IN (70874, 70925);
        INSERT INTO `spell_script_target` (`entry`, `type`, `targetEntry`, `inverseEffectMask`) VALUES
        (70874,1,39157,0),
        (70925,1,38002,0);

        -- Tortunga alone offers Breaking the Line; Morakki takes it at the cove
        DELETE FROM `quest_relations` WHERE `actor` = 0 AND `entry` = 38442 AND `quest` = 25035 AND `role` = 0;

        -- the jailor's option shows, and Jornun lends his raptor to those on Breaking the Line
        UPDATE `gossip_menu_option` SET `npc_option_npcflag` = 1 WHERE `menu_id` = 10974 AND `id` = 0;
        DELETE FROM `conditions` WHERE `condition_entry` = 57840;
        INSERT INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`, `comments`) VALUES
        (57840,9,25035,0,'Echo Isles - Breaking the Line taken');
        DELETE FROM `gossip_menu_option` WHERE `menu_id` = 11131;
        INSERT INTO `gossip_menu_option` (`menu_id`, `id`, `option_icon`, `option_text`, `option_id`, `npc_option_npcflag`,
            `action_menu_id`, `action_poi_id`, `action_script_id`, `action_trainer_id`, `box_coded`, `box_money`, `box_text`,
            `condition_id`) VALUES
        (11131,0,0,'Yes. Do you have a raptor that can take me there?',1,1,0,0,0,0,0,0,NULL,57840);

        -- every hit on a training target counts, not the first alone, and for the one whose spell it was
        UPDATE `creature_ai_scripts` SET `event_flags` = 1 WHERE `id` IN (3803803, 3803804, 3803805, 3803806, 3803807, 3803808, 4705701, 4705702);
        UPDATE `creature_ai_scripts` SET `action1_param2` = 6 WHERE `id` BETWEEN 3803803 AND 3803808;

        -- a tameable beast in the world is nobody's creature
        UPDATE `creature_template` SET `UnitFlags` = `UnitFlags` & ~8
        WHERE `CreatureType` = 1 AND `CreatureTypeFlags` & 1 AND `UnitFlags` & 8 AND NOT `UnitFlags` & 0x1000000;

        -- the captive of the second pit, and quests that wait for one creature wait less long
        DELETE FROM `creature` WHERE `guid` = 400074;
        INSERT INTO `creature` (`guid`, `id`, `map`, `spawnMask`, `phaseMask`, `modelid`, `equipment_id`, `position_x`, `position_y`,
            `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `DeathState`,
            `MovementType`) VALUES
        (400074,38142,1,1,1,6764,0,-1135.78,-5414.38,13.3929,3.48,15,0,0,106,0,0,0);
        UPDATE `creature` SET `spawntimesecs` = 15 WHERE `guid` = 252630;
        UPDATE `creature` SET `spawntimesecs` = 30 WHERE `guid` = 251658;
        UPDATE `creature` SET `spawntimesecs` = 120 WHERE `id` = 39157;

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
