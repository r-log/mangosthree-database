-- ----------------------------------------------------------------
-- Durotar, from Sen'jin Village to level 10: the missing steps of its quests.
--
-- 25165: the Clattering Scorpid (3125) takes a script (Envenom, and the sample for a totem in reach) in place of
--        its one EventAI row.
-- 25167: the Northwatch Supply Crates (39251) take a script: they fall on the lugs that carry them.
-- 25169: the three attack plans name their quest (they sparkle) and are back after 60 s.
-- 25171: Raider Jhash (10676) offers the ride to Razor Hill.
-- 25179: the Injured Razor Hill Grunts (39270) can be talked to and are rescued.
-- 25187: Thonk's Spyglass (52514) takes a script.
-- 25188: handing in the quests of the four in the Watershed gives its credits.
-- 25194: the Wayward Plainstrider (39337) can be attacked (no flag 0x100) and runs off.
-- 25205: Shin Stonepillar (39380) tells his fable: the wolf (39364) and its lines.
-- 25236: a Drowned Thunder Lizard (39464) takes the tether on a click and is back after 60 s.
-- 25257 to 25259: the three take a script: a challenge, and they yield.
-- 25260: Fizzle Darkclaw's corpse (3203) gives up his orb; it no longer summons an imp.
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
    SET @cOldContent = '005';

    SET @cNewVersion = '22';
    SET @cNewStructure = '18';
    SET @cNewContent = '006';
    SET @cNewDescription = 'Durotar_Quest_Steps';
    SET @cNewComment = 'the missing steps of the Durotar quests from Sen''jin Village to level 10';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        DELETE FROM `script_binding` WHERE `ScriptName` IN ('item_thonks_spyglass', 'npc_clattering_scorpid', 'npc_fable_wolf', 'npc_shin_stonepillar', 'npc_drowned_thunder_lizard', 'npc_durotar_challenger', 'npc_injured_razor_hill_grunt', 'npc_northwatch_supply_crate', 'npc_raider_jhash', 'npc_wayward_plainstrider');

        INSERT INTO `script_binding` (`type`, `ScriptName`, `bind`, `data`) VALUES
        (0,'npc_clattering_scorpid',3125,0),
        (0,'npc_raider_jhash',10676,0),
        (0,'npc_fable_wolf',39364,0),
        (0,'npc_shin_stonepillar',39380,0),
        (0,'npc_northwatch_supply_crate',39251,0),
        (0,'npc_injured_razor_hill_grunt',39270,0),
        (0,'npc_wayward_plainstrider',39337,0),
        (0,'npc_durotar_challenger',39351,0),
        (0,'npc_durotar_challenger',39352,0),
        (0,'npc_durotar_challenger',39353,0),
        (0,'npc_drowned_thunder_lizard',39464,0),
        (2,'item_thonks_spyglass',52514,0);

        DELETE FROM `script_texts` WHERE `entry` BETWEEN -1001526 AND -1001500;

        INSERT INTO `script_texts` (`entry`, `content_default`, `type`, `comment`) VALUES
        (-1001500,'%s raises its stinger to envenom!',2,'Clattering Scorpid - Envenom'),
        (-1001501,'I can''t fight any longer...',0,'Injured Razor Hill Grunt - lying'),
        (-1001502,'Somebody... anybody...',0,'Injured Razor Hill Grunt - lying'),
        (-1001503,'I''ll never see my wife again...',0,'Injured Razor Hill Grunt - lying'),
        (-1001504,'I''ll never see my husband again...',0,'Injured Razor Hill Grunt - lying'),
        (-1001505,'H-help me!',0,'Injured Razor Hill Grunt - lying'),
        (-1001506,'Thank you, $r... I was close to death. May I stay by your side for a moment?',0,'Injured Razor Hill Grunt - rescued'),
        (-1001507,'You''ve saved my life, $c. Protect me for a few more moments while I recover.',0,'Injured Razor Hill Grunt - rescued'),
        (-1001508,'For the Warchief! You lead, I will follow.',0,'Injured Razor Hill Grunt - rescued'),
        (-1001509,'I was supposed to die in battle... ah well, another day. I will follow you until I recover.',0,'Injured Razor Hill Grunt - rescued'),
        (-1001510,'Thank you again. I will return to Razor Hill now.',0,'Injured Razor Hill Grunt - leaving'),
        (-1001511,'I feel much better now. For the Horde!',0,'Injured Razor Hill Grunt - leaving'),
        (-1001512,'It was an honor to watch you fight, $n.',0,'Injured Razor Hill Grunt - leaving'),
        (-1001513,'You fight well. I will leave you now. Lok''tar ogar!',0,'Injured Razor Hill Grunt - leaving'),
        (-1001514,'One day, The Wolf was very hungry, so he ran east to look for some food.',5,'The Wolf and The Kodo - fable'),
        (-1001515,'The Wolf found scorpid meat to be too bitter.',5,'The Wolf and The Kodo - fable'),
        (-1001516,'He scoured the sands of Durotar, hunting for his prey.',5,'The Wolf and The Kodo - fable'),
        (-1001517,'The Wolf ran and ran, looking for an easy meal.',5,'The Wolf and The Kodo - fable'),
        (-1001518,'The Wolf did not care for raptor meat.',5,'The Wolf and The Kodo - fable'),
        (-1001519,'The Wolf was lazy, and didn''t want to work for his meal.',5,'The Wolf and The Kodo - fable'),
        (-1001520,'The Wolf had grown tired of eating boar meat.',5,'The Wolf and The Kodo - fable'),
        (-1001521,'The more he ran, the more his stomach growled.',5,'The Wolf and The Kodo - fable'),
        (-1001522,'He was hungry for kodo meat.',5,'The Wolf and The Kodo - fable'),
        (-1001523,'He happened upon a pair of battling kodos.',5,'The Wolf and The Kodo - fable'),
        (-1001524,'Clever as he was, The Wolf decided to wait for one to defeat the other.',5,'The Wolf and The Kodo - fable'),
        (-1001525,'When the weaker Kodo died, The Wolf approached and tried to eat it.',5,'The Wolf and The Kodo - fable'),
        (-1001526,'The remaining Kodo, angry at The Wolf''s impetuousness, swiftly killed The Wolf before he had a chance to eat.',5,'The Wolf and The Kodo - fable');

        DELETE FROM `creature_ai_scripts` WHERE `id` IN (312501, 320302);

        UPDATE `creature_template` SET `AIName` = '' WHERE `Entry` = 3125;

        UPDATE `gameobject_template` SET `data1` = 25169 WHERE `entry` IN (3189, 3190, 3192);

        UPDATE `gameobject` SET `spawntimesecs` = 60 WHERE `id` IN (3189, 3190, 3192);

        UPDATE `creature_template` SET `UnitFlags` = 67141648 WHERE `Entry` = 39337;

        UPDATE `creature_template` SET `NpcFlags` = 3 WHERE `Entry` = 39270;

        UPDATE `creature` SET `spawntimesecs` = 60 WHERE `id` = 39464;

        -- the fillet knife (80948) is an item's spell: a click must not cut the tail too
        DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 39464 AND `spell_id` IN (73945, 80948);

        INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `quest_start`, `quest_start_active`,
                `quest_end`, `cast_flags`, `condition_id`) VALUES
        (39464,73945,25236,1,25236,1,0);

        DELETE FROM `spell_script_target` WHERE `entry` = 73945;

        INSERT INTO `spell_script_target` (`entry`, `type`, `targetEntry`, `inverseEffectMask`) VALUES
        (73945,1,39464,0);

        DELETE FROM `conditions` WHERE `condition_entry` = 57850;

        INSERT INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`, `comments`) VALUES
        (57850,9,25260,1,'Fizzled incomplete');

        DELETE FROM `gossip_menu` WHERE `entry` = 57802;

        INSERT INTO `gossip_menu` (`entry`, `text_id`, `script_id`, `condition_id`) VALUES
        (57802,15662,0,0);

        DELETE FROM `gossip_menu_option` WHERE `menu_id` IN (11240, 57802);

        INSERT INTO `gossip_menu_option` (`menu_id`, `id`, `option_icon`, `option_text`, `option_id`,
                `npc_option_npcflag`, `action_menu_id`, `action_poi_id`, `action_script_id`, `box_coded`, `box_money`,
                `box_text`, `condition_id`) VALUES
        (11240,0,0,'<Attempt to remove the orb.>',1,1,57802,0,0,0,0,NULL,57850),
        (57802,0,0,'<Attempt to remove Fizzle''s Hand, then.>',1,1,-1,0,57802,0,0,NULL,57850),
        (57802,1,0,'<Give up.  This is too scary.>',1,1,-1,0,0,0,0,NULL,0);

        DELETE FROM `db_scripts` WHERE `script_type` = 1 AND `id` IN (25189, 25192, 25193, 25195);

        DELETE FROM `db_scripts` WHERE `script_type` = 2 AND `id` = 57802;

        INSERT INTO `db_scripts` (`script_guid`, `script_type`, `id`, `delay`, `command`, `datalong`,
                `data_flags`, `comments`) VALUES
        (5866,2,57802,0,15,74024,6,'Fizzle Darkclaw - the player removes his hand'),
        (5867,1,25189,0,8,39331,0,'Watershed Patrol - Grandmatron Tekla helped'),
        (5868,1,25192,0,8,39332,0,'Watershed Patrol - Raggaran helped'),
        (5869,1,25193,0,8,39333,0,'Watershed Patrol - Misha helped'),
        (5870,1,25195,0,8,39334,0,'Watershed Patrol - Zen''Taji helped');

        UPDATE `quest_template` SET `CompleteScript` = `entry` WHERE `entry` IN (25189, 25192, 25193, 25195);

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
