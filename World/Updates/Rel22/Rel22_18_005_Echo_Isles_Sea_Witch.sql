-- ----------------------------------------------------------------
-- The attack on Spitescale Cove (troll start): An Ancient Enemy is played out, Zuni joins No More Mercy,
-- Territorial Fetish marks the flags, and Vol'jin shows his two visions.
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
    SET @cOldContent = '004';

    SET @cNewVersion = '22';
    SET @cNewStructure = '18';
    SET @cNewContent = '005';
    SET @cNewDescription = 'Echo_Isles_Sea_Witch';
    SET @cNewComment = 'the attack on Spitescale Cove';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- No More Mercy and Territorial Fetish are both needed before An Ancient Enemy opens
        UPDATE `quest_template` SET `ExclusiveGroup` = -24812 WHERE `entry` IN (24812,24813);

        DELETE FROM `script_binding` WHERE `ScriptName` IN ('item_territorial_fetish','npc_ancient_enemy_actor','npc_fire_of_the_seas','npc_morakki','npc_spitescale_flag','npc_vanira_ancient_enemy','npc_voljin_ancient_enemy','npc_voljin_visions','npc_zuni_companion');
        INSERT INTO `script_binding` (`type`, `ScriptName`, `bind`, `data`) VALUES
        (0,'npc_voljin_ancient_enemy',38225,0),
        (0,'npc_ancient_enemy_actor',38306,0),
        (0,'npc_ancient_enemy_actor',38423,0),
        (0,'npc_fire_of_the_seas',38542,0),
        (0,'npc_vanira_ancient_enemy',38437,0),
        (0,'npc_spitescale_flag',38560,0),
        (2,'item_territorial_fetish',52065,0),
        (0,'npc_morakki',38442,0),
        (0,'npc_zuni_companion',38930,0),
        (0,'npc_zuni_companion',38932,0),
        (0,'npc_voljin_visions',38966,0);

        -- the flag, the bolts and the beam of the fires aimed at a game object of another zone
        DELETE FROM `spell_script_target` WHERE `entry` IN (72044,72045,72070,73294);
        INSERT INTO `spell_script_target` (`entry`, `type`, `targetEntry`, `inverseEffectMask`) VALUES
        (72044,1,38225,0),
        (72045,1,38423,0),
        (72070,1,38560,0),
        (73294,1,38306,0);

        -- a click on a Fire of the Seas stamps it out (73296); it cast the fires' beam
        DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 38542;
        INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `quest_start`, `quest_start_active`, `quest_end`, `cast_flags`, `condition_id`) VALUES
        (38542,73296,24814,1,24814,1,0);

        -- Zuni from his player's level 4 on was a level 1 warrior without mana: he is the shaman of level 2, grown
        UPDATE `creature_template` SET `MinLevel` = 4, `MaxLevel` = 4, `FactionAlliance` = 126, `FactionHorde` = 126,
                `UnitFlags` = 33536, `UnitClass` = 2, `MinLevelMana` = 104, `MaxLevelMana` = 104,
                `MinMeleeDmg` = 4, `MaxMeleeDmg` = 5, `MinRangedDmg` = 3, `MaxRangedDmg` = 4,
                `Armor` = 66, `MeleeAttackPower` = 1, `RangedAttackPower` = 1
            WHERE `Entry` = 38932;

        DELETE FROM `conditions` WHERE `condition_entry` IN (57830,57831);
        INSERT INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`, `comments`) VALUES
        (57830,9,24814,1,'quest 24814 An Ancient Enemy taken, unfinished'),
        (57831,9,24814,2,'quest 24814 An Ancient Enemy complete');
        DELETE FROM `gossip_menu_option` WHERE `menu_id` IN (11020,11107);
        INSERT INTO `gossip_menu_option` (`menu_id`, `id`, `option_icon`, `option_text`, `option_id`, `npc_option_npcflag`, `action_menu_id`, `action_poi_id`, `action_script_id`, `action_trainer_id`, `box_coded`, `box_money`, `box_text`, `condition_id`) VALUES
        (11020,0,0,'I am ready, Vol\'jin.',1,1,0,0,0,0,0,0,NULL,57830),
        (11107,0,0,'Take me back to Darkspear Hold if you would, Vanira.',1,1,0,0,0,0,0,0,NULL,57831);

        UPDATE `npc_text` SET `text0_0` = 'An ancient score is settled today.' WHERE `ID` = 15458;

        DELETE FROM `script_texts` WHERE `entry` IN (-1001300,-1001301,-1001302,-1001303,-1001304,-1001305,-1001306,-1001307,-1001308,-1001309,-1001310,-1001311,-1001312,-1001313,-1001314,-1001315,-1001320,-1001321,-1001322,-1001323,-1001324,-1001325,-1001326,-1001327,-1001328,-1001329,-1001330,-1001331,-1001332,-1001333,-1001334,-1001335,-1001336,-1001337,-1001338,-1001339,-1001340,-1001341,-1001342,-1001343,-1001344,-1001345,-1001346,-1001347,-1001348,-1001350,-1001351,-1001352,-1001353,-1001354,-1001355,-1001356,-1001357,-1001358,-1001359,-1001360,-1001361,-1001362,-1001363,-1001364,-1001365);
        INSERT INTO `script_texts` (`entry`, `content_default`, `content_loc1`, `content_loc2`, `content_loc3`, `content_loc4`, `content_loc5`, `content_loc6`, `content_loc7`, `content_loc8`, `content_loc9`, `content_loc10`, `content_loc11`, `sound`, `type`, `language`, `emote`, `comment`) VALUES
        (-1001300,'Ya were foolish to come \'ere, Sea Witch. Ya escaped our vengeance once, but the Darkspear Tribe will not abide ya trespassin\' again.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,1,0,0,'echo isles sea witch event 1'),
        (-1001301,'You are weak Vol\'jin, like your father was weak. Today I will finish what I started long ago - the Darkspear shall be wiped from existence!',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,1,0,0,'echo isles sea witch event 2'),
        (-1001302,'Take care of her spirits! We be handlin\' Zar\'jira.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,1,0,0,'echo isles sea witch event 3'),
        (-1001303,'She\'s drawing power from the fires! Stamp out the braziers, quickly!',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,1,0,0,'echo isles sea witch event 4'),
        (-1001304,'Leave the fire alone, pesky trolls! Just give up and die.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,1,0,0,'echo isles sea witch event 5'),
        (-1001305,'You were a fool to touch my fires! When Vol\'jin falls, you know who dies next!',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,1,0,0,'echo isles sea witch event 6'),
        (-1001306,'I\'ll get the fires dis time!',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,1,0,0,'echo isles sea witch event 7'),
        (-1001307,'Not so fast, little troll!',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,1,0,0,'echo isles sea witch event 8'),
        (-1001308,'My power is waning... you fool! I will come for you next!',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,1,0,0,'echo isles sea witch event 9'),
        (-1001309,'ZUNI! NOOOO!',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,1,0,0,'echo isles sea witch event 10'),
        (-1001310,'It be done. Our ancient enemy is defeated.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles sea witch event 11'),
        (-1001311,'I been waitin\' a long time for a chance to avenge my father. A great weight has been lifted from my shoulders.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles sea witch event 12'),
        (-1001312,'I must be returnin\' ta Darkspear Hold. Please meet me there once Vanira is done with her healin\' of the boy.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles sea witch event 13'),
        (-1001313,'I\'m afraid there\'s nothin\' I can do for our brother... her power tore away at his soul.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles sea witch event 14'),
        (-1001314,'I\'ll send some watchers ta get his body so we can offer a proper farewell... I wish I could do more.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles sea witch event 15'),
        (-1001315,'Vol\'jin rushed off in his eagerness, but I can take us back to safety. Just give me the word when ya ready, mon.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles sea witch event 16'),
        (-1001320,'Ha! I caught up with ya! Let\'s stick together in \'ere, okay?',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles zuni companion 1'),
        (-1001321,'Ya momma was bait fish.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles zuni companion 2'),
        (-1001322,'Die snakefish!',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles zuni companion 3'),
        (-1001323,'Ya about to be Darkspeared.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles zuni companion 4'),
        (-1001324,'Ya mest with da wrong trolls, fishhead.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles zuni companion 5'),
        (-1001325,'Wow. Ya even ugly for a naga.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles zuni companion 6'),
        (-1001326,'If I fished ya up, I\'d throw ya back. Waste of good fish meat.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles zuni companion 7'),
        (-1001327,'Go suck on a trident.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles zuni companion 8'),
        (-1001328,'Oi mon, it reeks of bad fish in \'ere.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles zuni companion 9'),
        (-1001329,'Ya going to great tings. Don\'t forget me mon...',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles zuni companion 10'),
        (-1001330,'Tha Sea Witch is dead, our home is reclaimed, but our future still be uncertain.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 1'),
        (-1001331,'I\'ve no love for Garrosh, dat much is sure, but leavin\' tha Horde is not a decision I be takin\' lightly.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 2'),
        (-1001332,'Dere\'s only one with tha answers I seek. Ya can stay and watch if ya like.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 3'),
        (-1001333,'Vol\'jin. It is good to see you, brother.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 4'),
        (-1001334,'Thrall! I am glad ya be well. Dere were rumors otherwise.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 5'),
        (-1001335,'Indeed. Someone did try to kill me, but that is not my greatest concern at the moment. The world itself calls for my aid.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 6'),
        (-1001336,'I must beg ya council my friend. I can\'t be standin\' by Garrosh while he be turnin\' our people against each other for the sake of war. My respect for ya does not extend to dis new Horde... I am tinkin\' of leadin\' my people away.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 7'),
        (-1001337,'Vol\'jin, I chose Garrosh because he has the strength to lead our people through these trying times.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 8'),
        (-1001338,'For all my supposed wisdom, there have been moments that I\'ve barely been able to hold the Horde together. The Wrath Gate and Undercity displayed that clearly.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 9'),
        (-1001339,'The Horde cries for a hero of old. An orc of true blood that will bow to no human and bear no betrayal. A warrior that will make our people proud again. Garrosh can be that hero.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 10'),
        (-1001340,'I did not make this decision lightly, Vol\'jin. I know our alliances will suffer for it. I know the Horde will be irreversibly changed. But I made this choice with confidence that Garrosh is exactly what the Horde needs.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 11'),
        (-1001341,'I\'m trusting you and the other leaders to not let this divide our people. You are stronger than that.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 12'),
        (-1001342,'I understand, brotha. I will tink on this and be troublin\' ya no furtha. You have a world to be savin\'.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 13'),
        (-1001343,'Throm\'ka old friend.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 14'),
        (-1001344,'Ya be proud and strong, youngblood. Tha Darkspear will be honored ta have you fight beside de\'m.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 15'),
        (-1001345,'Dese will not be easy times, but i be suspectin\' we will be stayin\' with tha Horde for the good of all.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 16'),
        (-1001346,'Thrall\'s words are true, as dey always be. The Horde is much more den a few old, stubborn leaders and a handfull of heroes from Northrend. The people be cryin\' Garrosh\'s name... at least for now.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 17'),
        (-1001347,'Still, I be hopin\' Thrall will return to us one day. Tha future right now be lookin\' very grim...and very bloody.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 18'),
        (-1001348,'Go now. Make tha Darkspear proud. Dere are many wars ahead of us, an\' I\'m sure ya be hivin\' a part to play in all of dem.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of thrall 19'),
        (-1001350,'I have sometin\' to show ya. It be easier to understand if ya see it yourself.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 1'),
        (-1001351,'Don\'t talk back to me, troll. You know who was left in charge here. Haven\'t you stopped to ask yourself why Thrall chose me instead of you?',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 2'),
        (-1001352,'Dere be no question why, Garrosh. He gave ya tha title because ya be Grom\'s son and because tha people be wantin\' a war hero.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 3'),
        (-1001353,'I tink ya be even more like ya father den ya thought, even witout da demon blood.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 4'),
        (-1001354,'You are lucky that I don\'t gut you right here, whelp. You are foolish to think that you can speak to your Warchief in such ways.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 5'),
        (-1001355,'Ya be no Warchief of mine. Ya not earned my respect and I\'ll not be seein\' tha Horde destroyed by ya foolish thirst for war.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 6'),
        (-1001356,'And what exactly do you think that you are going to do about it? Your threats are hollow. Go slink away with the rest of your kind to the slums, I will endure your filth in my throne room no longer.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 7'),
        (-1001357,'I know exactly what I\'ll be doin\' about it, son of Hellscream. I\'ll watch and wait as ya people slowly become aware of ya ineptitude. I\'ll laugh as dey grow ta despise ya as I do.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 8'),
        (-1001358,'And when tha time comes dat ya failure is complete and ya "power" is meaningless, I will be dere to end ya rule swiftly and silently.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 9'),
        (-1001359,'Ya will spend ya reign glancin\' over ya shoulda and fearin\' tha shadows, for when tha time comes and ya blood be slowly drainin\' out, ya will know exactly who fired tha arrow dat pierced ya black heart.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 10'),
        (-1001360,'You have sealed your fate, troll.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 11'),
        (-1001361,'%s spits at Vol\'jin\'s feet.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,2,0,0,'echo isles vision of garrosh 12'),
        (-1001362,'And you yours, "Warchief."',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 13'),
        (-1001363,'Tha Darkspear are \'ere because I led dem here. Orgrimmar be no home as long as it be under Hellscream\'s hand.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 14'),
        (-1001364,'Still, I fear I was lettin\' my temper drive me ta bein\' rash. Thrall devoted himself to makin\' the Horde what it is, so I\'ve no eagerness to be leavin\' it on a whim. Dis will be needin\' much more thought.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 15'),
        (-1001365,'But dese be worries for older minds. Ya still have much to learn. Go help tha people of tha Darkspear. I am sure we\'ll be speakin\' again real soon.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,0,'echo isles vision of garrosh 16');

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
