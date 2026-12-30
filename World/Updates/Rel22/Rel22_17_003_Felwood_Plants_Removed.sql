-- ----------------------------------------------------------------
-- Felwood's corrupted plants and Cenarion Plant Salve left the game with patch 4.0.3a.
--
-- Takes out the four corrupted plant spawns, the hidden cleansed spawns their quests respawn, those quests' completion
-- scripts, the plants' quest givers and enders, and the "Salve via ..." quests of the two Emerald Circle npcs. The
-- npcs, and the quest, item and gameobject templates, stay.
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
    SET @cOldStructure = '17';
    SET @cOldContent = '002';

    SET @cNewVersion = '22';
    SET @cNewStructure = '17';
    SET @cNewContent = '003';
    SET @cNewDescription = 'Felwood_Plants_Removed';
    SET @cNewComment = 'the plants and salve quests of 4.0.3a';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- the four corrupted plants, and the hidden cleansed plants their quests respawn
        DELETE FROM `gameobject` WHERE `guid` IN (216166,216167,216168,216169);
        DELETE FROM `gameobject` WHERE `guid` IN (922,974,1599,3772,9203,8077,10773,14572,8159,66259);

        -- the completion scripts of those quests
        DELETE FROM `db_scripts` WHERE `script_type` = 1 AND `id` IN (996,998,2523,3363,4113,4115,4117,4119,4443,4447);

        -- the plants' server script is gone
        DELETE FROM `script_binding` WHERE `type` = 1 AND `ScriptName` = 'go_corrupted_plant';

        -- the plants' givers and enders
        DELETE FROM `quest_relations` WHERE `actor` = 1 AND `entry` IN (164885,164886,164887,164888);

        -- "Salve via ..." of Arathandris Silversky and Maybess Riverbreeze
        DELETE FROM `quest_relations` WHERE `actor` = 0 AND `entry` IN (9528,9529)
            AND `quest` IN (4103,4104,4105,4106,4107,4108,4109,4110,4111,4112,5882,5883,5884,5885,5886,5887,5888,5889,5890,5891);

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
