-- ----------------------------------------------------------------
-- The void storage: one row for each item a character keeps there.
-- A deposit keeps the item's entry, creator, random property and
-- suffix factor under an id of its own; the item itself is deleted.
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
    SET @cOldStructure = '12';
    SET @cOldContent = '001';

    SET @cNewVersion = '22';
    SET @cNewStructure = '13';
    SET @cNewContent = '001';
    SET @cNewDescription = 'Character_Void_Storage';
    SET @cNewComment = 'character_void_storage holds the items of each character''s void storage';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- DDL implicitly commits; IF NOT EXISTS makes a retry safe if the
        -- table was created but the version row could not be recorded.
        CREATE TABLE IF NOT EXISTS `character_void_storage` (
          `itemId` bigint(20) unsigned NOT NULL COMMENT 'The storage''s own id of the item',
          `playerGuid` int(11) unsigned NOT NULL COMMENT 'Character guid',
          `itemEntry` int(11) unsigned NOT NULL,
          `slot` tinyint(3) unsigned NOT NULL COMMENT '0 to 79',
          `creatorGuid` bigint(20) unsigned NOT NULL DEFAULT '0' COMMENT 'Full guid of the item''s creator',
          `randomProperty` int(11) NOT NULL DEFAULT '0' COMMENT 'A random property id, a suffix''s negated',
          `suffixFactor` int(11) unsigned NOT NULL DEFAULT '0',
          PRIMARY KEY (`itemId`),
          KEY `playerGuid` (`playerGuid`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='Void storage';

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
