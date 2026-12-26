-- ----------------------------------------------------------------
-- Druid form models (the 4.3.4 client data, build 15595).
--
-- Trolls and worgen have models of their own for Cat, Bear and Swift Flight Form.
-- CreatureDisplayInfo.dbc and CreatureModelData.dbc name them.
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
    SET @cOldContent = '057';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '058';
    SET @cNewDescription = 'Druid_Class_Engine_Rows';
    SET @cNewComment = 'Druid form models of trolls and worgen';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- The server takes a racial model only when it knows the model: three
        -- of the six had no row. The numbers are their sibling models' (33655,
        -- 33661 and 37729).
        DELETE FROM `creature_model_info` WHERE `modelid` IN (33657, 33660, 37730);
        INSERT INTO `creature_model_info` (`modelid`, `bounding_radius`, `combat_reach`, `gender`,
            `modelid_other_gender`, `modelid_alternative`) VALUES
            (33657, 0.2, 1.5, 2, 0, 0),
            (33660, 0.25, 0.75, 2, 0, 0),
            (37730, 1, 1, 2, 0, 0);

        -- The form models by race (racemask: 128 troll, 2097152 worgen, 562 the
        -- other Horde races). CreatureDisplayInfo.dbc and CreatureModelData.dbc
        -- name the troll and worgen models. One row matches a race.
        UPDATE `creature_model_race` SET `racemask` = 562
            WHERE `racemask` = 690 AND `modelid` IN (892, 2281, 21243);
        DELETE FROM `creature_model_race`
            WHERE `racemask` IN (128, 2097152) AND `modelid` IN (892, 2281, 21243);
        INSERT INTO `creature_model_race` (`modelid`, `racemask`, `creature_entry`, `modelid_racial`) VALUES
            (892, 128, 0, 33666),
            (2281, 128, 0, 33657),
            (21243, 128, 0, 37730),
            (892, 2097152, 0, 33660),
            (2281, 2097152, 0, 33650),
            (21243, 2097152, 0, 37729);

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
