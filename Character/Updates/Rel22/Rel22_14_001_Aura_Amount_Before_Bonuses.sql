-- ----------------------------------------------------------------
-- A saved damage over time keeps its tick amount from before the
-- bonuses, so that a loaded one does not count them twice; -1 in a
-- row saved without it.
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
    SET @cOldStructure = '13';
    SET @cOldContent = '002';

    SET @cNewVersion = '22';
    SET @cNewStructure = '14';
    SET @cNewContent = '001';
    SET @cNewDescription = 'Aura_Amount_Before_Bonuses';
    SET @cNewComment = 'character_aura and pet_aura keep a damage over time amount from before its bonuses';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- DDL implicitly commits; the existence check makes a retry safe if
        -- the columns were added but the version row could not be recorded.
        IF NOT EXISTS (SELECT 1 FROM `information_schema`.`COLUMNS`
                       WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = 'character_aura'
                         AND `COLUMN_NAME` = 'amountbeforebonus0') THEN
            ALTER TABLE `character_aura`
                ADD COLUMN `amountbeforebonus0` int(11) NOT NULL DEFAULT -1,
                ADD COLUMN `amountbeforebonus1` int(11) NOT NULL DEFAULT -1,
                ADD COLUMN `amountbeforebonus2` int(11) NOT NULL DEFAULT -1;
        END IF;

        IF NOT EXISTS (SELECT 1 FROM `information_schema`.`COLUMNS`
                       WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = 'pet_aura'
                         AND `COLUMN_NAME` = 'amountbeforebonus0') THEN
            ALTER TABLE `pet_aura`
                ADD COLUMN `amountbeforebonus0` int(11) NOT NULL DEFAULT -1,
                ADD COLUMN `amountbeforebonus1` int(11) NOT NULL DEFAULT -1,
                ADD COLUMN `amountbeforebonus2` int(11) NOT NULL DEFAULT -1;
        END IF;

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
