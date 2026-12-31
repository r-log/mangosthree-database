-- ----------------------------------------------------------------
-- Archaeology: a character's dig sites, the project of each race and
-- the history of the solved ones.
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
    SET @cOldStructure = '14';
    SET @cOldContent = '001';

    SET @cNewVersion = '22';
    SET @cNewStructure = '15';
    SET @cNewContent = '001';
    SET @cNewDescription = 'Character_Archaeology';
    SET @cNewComment = 'Dig sites, current projects and solve history of Archaeology';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- DDL implicitly commits; IF NOT EXISTS makes a retry safe if the
        -- tables were made but the version row could not be recorded.
        CREATE TABLE IF NOT EXISTS `character_archaeology_history` (
          `guid` int(11) unsigned NOT NULL COMMENT 'Character guid',
          `project` smallint(5) unsigned NOT NULL COMMENT 'ResearchProject.dbc id',
          `count` int(11) unsigned NOT NULL DEFAULT 0 COMMENT 'Times solved',
          `first_time` int(11) unsigned NOT NULL DEFAULT 0 COMMENT 'Unix time of the first solve',
          PRIMARY KEY (`guid`,`project`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='Archaeology solve history';

        CREATE TABLE IF NOT EXISTS `character_archaeology_project` (
          `guid` int(11) unsigned NOT NULL COMMENT 'Character guid',
          `branch` tinyint(3) unsigned NOT NULL COMMENT 'ResearchBranch.dbc id',
          `project` smallint(5) unsigned NOT NULL COMMENT 'ResearchProject.dbc id',
          PRIMARY KEY (`guid`,`branch`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='Archaeology current projects';

        CREATE TABLE IF NOT EXISTS `character_archaeology_site` (
          `guid` int(11) unsigned NOT NULL COMMENT 'Character guid',
          `site` smallint(5) unsigned NOT NULL COMMENT 'ResearchSite.dbc id',
          `finds` tinyint(3) unsigned NOT NULL DEFAULT 0 COMMENT 'Finds taken so far',
          `spot` tinyint(3) unsigned NOT NULL DEFAULT 0 COMMENT 'Spot of the present find',
          PRIMARY KEY (`guid`,`site`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='Archaeology dig sites';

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
END $$

DELIMITER ;

CALL update_mangos();

DROP PROCEDURE IF EXISTS `update_mangos`;
