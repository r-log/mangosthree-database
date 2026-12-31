-- ----------------------------------------------------------------
-- The weekly fishing contests of 4.3.4 (build 15595).
--
-- The Stranglethorn Fishing Extravaganza runs on Sunday from 14:00 to 16:00 and the Kalu'ak Fishing Derby on
-- Saturday from 14:00 to 15:00, as the client's holidays have them, with their fishmasters and Elder Clearwater
-- there an hour before and after. The first hand-in wins: the grand prize quest closes for everyone until the
-- event ends, and the Derby's consolation quest opens. The Elder and Riggle Bassbait announce both.
-- Needs the characters update 22.15.002, where the server keeps the winner.
-- The update can run again after a failure.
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
    SET @cOldStructure = '20';
    SET @cOldContent = '001';

    SET @cNewVersion = '22';
    SET @cNewStructure = '20';
    SET @cNewContent = '002';
    SET @cNewDescription = 'Fishing_Contests';
    SET @cNewComment = 'weekly fishing contests of 4.3.4';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- DDL implicitly commits; IF NOT EXISTS makes a retry safe
        CREATE TABLE IF NOT EXISTS `game_event_yell` (
          `event` smallint(5) unsigned NOT NULL COMMENT 'Event ID (see game_event.entry).',
          `moment` tinyint(3) unsigned NOT NULL COMMENT '0 the event starts, 1 it ends, 2 its contest is won.',
          `speaker` mediumint(8) unsigned NOT NULL COMMENT 'Creature entry that yells; it need not be spawned.',
          `text` mediumint(8) unsigned NOT NULL COMMENT 'See mangos_string.entry. $N is the winner.',
          `map` smallint(5) unsigned NOT NULL COMMENT 'Map of the players who hear it.',
          `zone` smallint(5) unsigned NOT NULL DEFAULT 0 COMMENT 'Their zone, 0 for the whole map.',
          `other_zone` smallint(5) unsigned NOT NULL DEFAULT 0 COMMENT 'A second zone, or 0.',
          PRIMARY KEY (`event`,`moment`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='What game events yell';

        CREATE TABLE IF NOT EXISTS `quest_contest` (
          `quest` mediumint(8) unsigned NOT NULL COMMENT 'A quest of a game event that the first hand-in wins.',
          `consolation_quest` mediumint(8) unsigned NOT NULL DEFAULT 0 COMMENT 'Quest offered only once it is won, or 0.',
          PRIMARY KEY (`quest`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='Contest quests';

        -- the client's days and hours, in the realm's time; the fishmasters and the Elder stand an hour around them
        DELETE FROM `game_event` WHERE `entry` IN (14,15,45,81,82,83);
        INSERT INTO `game_event` (`entry`, `start_time`, `end_time`, `occurence`, `length`, `holiday`, `description`) VALUES
        (14,'2022-12-18 11:50:00','2037-12-30 11:00:00',10080,130,0,'Fishing Extravaganza Announce'),
        (15,'2022-12-18 14:00:00','2037-12-27 14:00:00',10080,120,301,'Fishing Extravaganza'),
        (45,'2022-12-17 14:00:00','2037-12-26 14:00:00',10080,60,424,'Kalu\'ak Fishing Derby'),
        (81,'2022-12-18 13:00:00','2037-12-27 14:00:00',10080,240,0,'Fishing Extravaganza Fishmasters'),
        (82,'2022-12-17 13:00:00','2037-12-26 14:00:00',10080,180,0,'Kalu\'ak Fishing Derby Elder'),
        (83,'2022-12-17 13:55:00','2037-12-26 14:00:00',10080,5,0,'Kalu\'ak Fishing Derby Warning');

        UPDATE `game_event_creature` SET `event` = 81 WHERE `event` = 15;
        UPDATE `game_event_creature` SET `event` = 82 WHERE `event` = 45 AND `guid` = 101905;
        UPDATE `game_event_quest` SET `event` = 81 WHERE `event` = 15 AND `quest` IN (8193,8194,8221,8224,8225);
        UPDATE `game_event_quest` SET `event` = 82 WHERE `event` = 45 AND `quest` IN (24803,24806);

        -- the first hand-in wins; the Derby is won again every week, and its consolation waits for the winner
        UPDATE `quest_template` SET `SpecialFlags` = `SpecialFlags` | 1 WHERE `entry` = 24803;
        UPDATE `quest_template` SET `PrevQuestId` = 0 WHERE `entry` = 24806;
        UPDATE `quest_template` SET `CompleteScript` = 0 WHERE `entry` = 8193;
        DELETE FROM `db_scripts` WHERE `script_type` = 1 AND `id` = 8193;
        DELETE FROM `db_script_string` WHERE `entry` = 2000000302;

        DELETE FROM `quest_contest` WHERE `quest` IN (8193,24803);
        INSERT INTO `quest_contest` (`quest`, `consolation_quest`) VALUES
        (8193,0),
        (24803,24806);

        -- what the fishmaster and the Elder yell
        DELETE FROM `mangos_string` WHERE `entry` BETWEEN 1860 AND 1865;
        INSERT INTO `mangos_string` (`entry`, `content_default`, `content_loc8`) VALUES
        (1860,'The Kalu\'ak Fishing Derby starts in 5 minutes!',NULL),
        (1861,'The Kalu\'ak Fishing Derby has begun!  The first person to bring a blacktip shark to me in Dalaran will be declared the winner!  Blacktip sharks can be caught anywhere you can catch a pygmy suckerfish.',NULL),
        (1862,'$N has won the Kalu\'ak Fishing Derby!',NULL),
        (1863,'The Kalu\'ak Fishing Derby has ended! If you caught a shark, please bring it to me within the hour.',NULL),
        (1864,'We have a winner! $N is the Master Angler!','А вот и наш победитель! $N заслужил звание лучшего рыболова!'),
        (1865,'Let the fishing tournament begin!',NULL);

        DELETE FROM `game_event_yell` WHERE `event` IN (15,45,81,82,83);
        INSERT INTO `game_event_yell` (`event`, `moment`, `speaker`, `text`, `map`, `zone`, `other_zone`) VALUES
        (15,0,15077,1865,0,33,5287),
        (45,0,38294,1861,571,0,0),
        (45,1,38294,1863,571,0,0),
        (81,2,15077,1864,0,33,5287),
        (82,2,38294,1862,571,0,0),
        (83,0,38294,1860,571,0,0);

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

CALL update_mangos();

DROP PROCEDURE IF EXISTS `update_mangos`;
