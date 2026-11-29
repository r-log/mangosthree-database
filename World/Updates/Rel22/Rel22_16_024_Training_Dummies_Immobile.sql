-- ----------------------------------------------------------------
-- Training dummies never move.
--
--   A disorient, a fear, a knockback or a pull moved a training
--   dummy like any creature: nothing marked it immobile. The
--   server's new extra flag CREATURE_FLAG_EXTRA_IMMOBILE
--   (0x00080000) roots a creature for its life: a disorient or a
--   fear still lands its aura, a knockback or a pull is refused,
--   and the dummy stays where it stands. The flag goes on the 24
--   unkillable training dummies, on Tiki Target (38038, the Echo
--   Isles' dummy) and on the engineers' three target dummies
--   (2673, 2674, 12426). The flag only roots: Tiki Target stays
--   killable, as "The Basics: Hitting Things" asks for six kills.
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
    SET @cOldStructure = '16';
    SET @cOldContent = '023';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '024';
    SET @cNewDescription = 'Training_Dummies_Immobile';
    SET @cNewComment = 'Training dummies never move';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;
        -- The training dummies and the engineers' target dummies: rooted for
        -- their life by the server.
        UPDATE `creature_template` SET `ExtraFlags` = `ExtraFlags` | 0x00080000
        WHERE `Entry` IN (
            2673, 2674, 12426, 17578, 24792, 30527, 31143, 31144, 31146, 32541, 32542, 32543, 32545, 32546, 32666,
            32667, 44171, 44389, 44548, 44614, 44703, 44794, 44820, 44848, 44937, 46647, 48304,
            38038);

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
