-- ----------------------------------------------------------------
-- Blacksmithing and Leatherworking (and Swiftheal Mantle) recipe drops of 4.3.4: Boots of the Protector, Swiftstrike
-- Shoulders, Swiftheal Mantle, the Magisters' Terrace plans and patterns; two patterns leave Knot Thimblejack's Cache.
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
    SET @cOldStructure = '19';
    SET @cOldContent = '001';

    SET @cNewVersion = '22';
    SET @cNewStructure = '19';
    SET @cNewContent = '002';
    SET @cNewDescription = 'Smith_Leather_Rows';
    SET @cNewComment = 'smithing and leather rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Serpentshrine Cavern's patterns include the plans of Boots of the Protector
        DELETE FROM `reference_loot_template` WHERE `entry` = 30323 AND `item` = 30323;
        INSERT INTO `reference_loot_template`
          (`entry`, `item`, `ChanceOrQuestChance`, `groupid`, `mincountOrRef`, `maxcount`, `condition_id`) VALUES
        (30323,30323,0,1,1,1,0);

        -- Swiftstrike Shoulders and Swiftheal Mantle from the Black Temple, Kael'thas' plans and gloves in
        -- Magisters' Terrace; chances as counted in 2012
        DELETE FROM `creature_loot_template` WHERE `item` IN (32747,32753,35296,35300,35301,35302,35303)
          AND `entry` IN (22841,22844,22845,22846,22847,22853,22855,22869,22871,22879,22880,22882,22887,22898,22917,22939,22945,22946,22947,22948,22953,22954,22955,22956,22957,22959,22962,22964,22965,23018,23047,23049,23172,23196,23222,23223,23232,23235,23236,23237,23239,23330,23337,23339,23374,23394,23397,23400,23402,23403,23420,24664,24857);
        INSERT INTO `creature_loot_template`
          (`entry`, `item`, `ChanceOrQuestChance`, `groupid`, `mincountOrRef`, `maxcount`, `condition_id`) VALUES
        (22841,32747,1.71,0,1,1,0),
        (22841,32753,1.86,0,1,1,0),
        (22844,32747,0.15,0,1,1,0),
        (22844,32753,0.15,0,1,1,0),
        (22845,32747,0.1,0,1,1,0),
        (22845,32753,0.13,0,1,1,0),
        (22846,32747,0.05,0,1,1,0),
        (22846,32753,0.14,0,1,1,0),
        (22847,32747,0.11,0,1,1,0),
        (22847,32753,0.1,0,1,1,0),
        (22853,32747,0.32,0,1,1,0),
        (22853,32753,0.33,0,1,1,0),
        (22855,32747,0.27,0,1,1,0),
        (22855,32753,0.27,0,1,1,0),
        (22869,32747,0.29,0,1,1,0),
        (22869,32753,0.29,0,1,1,0),
        (22871,32747,2.31,0,1,1,0),
        (22871,32753,1.76,0,1,1,0),
        (22879,32747,0.34,0,1,1,0),
        (22879,32753,0.51,0,1,1,0),
        (22880,32747,0.25,0,1,1,0),
        (22880,32753,0.26,0,1,1,0),
        (22882,32747,0.17,0,1,1,0),
        (22882,32753,0.31,0,1,1,0),
        (22887,32747,1.84,0,1,1,0),
        (22887,32753,1.72,0,1,1,0),
        (22898,32747,2.1,0,1,1,0),
        (22898,32753,2.59,0,1,1,0),
        (22917,32747,2.42,0,1,1,0),
        (22917,32753,2.81,0,1,1,0),
        (22939,32747,0.42,0,1,1,0),
        (22939,32753,0.45,0,1,1,0),
        (22945,32747,0.27,0,1,1,0),
        (22945,32753,0.31,0,1,1,0),
        (22946,32747,0.32,0,1,1,0),
        (22946,32753,0.21,0,1,1,0),
        (22947,32747,2.03,0,1,1,0),
        (22947,32753,2.12,0,1,1,0),
        (22948,32747,2.29,0,1,1,0),
        (22948,32753,1.42,0,1,1,0),
        (22953,32747,0.29,0,1,1,0),
        (22953,32753,0.51,0,1,1,0),
        (22954,32747,0.38,0,1,1,0),
        (22954,32753,0.46,0,1,1,0),
        (22955,32747,0.37,0,1,1,0),
        (22955,32753,0.42,0,1,1,0),
        (22956,32747,0.32,0,1,1,0),
        (22956,32753,0.37,0,1,1,0),
        (22957,32747,0.47,0,1,1,0),
        (22957,32753,0.32,0,1,1,0),
        (22959,32747,0.28,0,1,1,0),
        (22959,32753,0.18,0,1,1,0),
        (22962,32747,0.38,0,1,1,0),
        (22962,32753,0.39,0,1,1,0),
        (22964,32747,0.3,0,1,1,0),
        (22964,32753,0.37,0,1,1,0),
        (22965,32747,0.4,0,1,1,0),
        (22965,32753,0.37,0,1,1,0),
        (23018,32747,0.25,0,1,1,0),
        (23018,32753,0.26,0,1,1,0),
        (23047,32747,0.27,0,1,1,0),
        (23047,32753,0.36,0,1,1,0),
        (23049,32747,0.22,0,1,1,0),
        (23049,32753,0.22,0,1,1,0),
        (23172,32747,0.34,0,1,1,0),
        (23172,32753,0.32,0,1,1,0),
        (23196,32747,0.34,0,1,1,0),
        (23196,32753,0.28,0,1,1,0),
        (23222,32747,0.07,0,1,1,0),
        (23222,32753,0.1,0,1,1,0),
        (23223,32747,0.19,0,1,1,0),
        (23223,32753,0.14,0,1,1,0),
        (23232,32747,0.32,0,1,1,0),
        (23232,32753,0.22,0,1,1,0),
        (23235,32747,0.12,0,1,1,0),
        (23235,32753,0.17,0,1,1,0),
        (23236,32747,0.31,0,1,1,0),
        (23236,32753,0.28,0,1,1,0),
        (23237,32747,0.13,0,1,1,0),
        (23237,32753,0.12,0,1,1,0),
        (23239,32747,0.1,0,1,1,0),
        (23239,32753,0.07,0,1,1,0),
        (23330,32747,0.52,0,1,1,0),
        (23330,32753,0.47,0,1,1,0),
        (23337,32747,0.3,0,1,1,0),
        (23337,32753,0.29,0,1,1,0),
        (23339,32747,0.25,0,1,1,0),
        (23339,32753,0.34,0,1,1,0),
        (23374,32747,0.11,0,1,1,0),
        (23374,32753,0.08,0,1,1,0),
        (23394,32747,0.45,0,1,1,0),
        (23394,32753,0.4,0,1,1,0),
        (23397,32747,0.08,0,1,1,0),
        (23397,32753,0.23,0,1,1,0),
        (23400,32747,0.38,0,1,1,0),
        (23400,32753,0.48,0,1,1,0),
        (23402,32747,0.29,0,1,1,0),
        (23402,32753,0.36,0,1,1,0),
        (23403,32747,0.28,0,1,1,0),
        (23403,32753,0.32,0,1,1,0),
        (23420,32747,2.13,0,1,1,0),
        (23420,32753,1.38,0,1,1,0),
        (24664,35296,0.6,0,1,1,0),
        (24664,35300,0.59,0,1,1,0),
        (24664,35301,0.56,0,1,1,0),
        (24664,35302,0.52,0,1,1,0),
        (24664,35303,0.52,0,1,1,0),
        (24857,35296,0.6,0,1,1,0),
        (24857,35300,0.59,0,1,1,0),
        (24857,35301,0.56,0,1,1,0),
        (24857,35302,0.52,0,1,1,0),
        (24857,35303,0.52,0,1,1,0);

        -- Hide of the Wild and Shifting Cloak were no longer in Knot Thimblejack's Cache
        DELETE FROM `gameobject_loot_template` WHERE `entry` = 179501 AND `item` IN (18518,18519);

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
