-- ----------------------------------------------------------------
-- The money of the quests that follow the player's level (4.3.4, build 15595).
--
-- Such a quest pays by the level of the player who asks: one of eight shares of a money table by level.
-- The amounts come from retail quest records of 2011 and quest pages of 2012; a cell neither of them shows was
-- computed between its known neighbours. The new table quest_money_level holds them, and the new column
-- quest_template.RewMoneyId names a quest's share. RewOrReqMoney stays as it is (the level 1 amounts).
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
    SET @cOldContent = '005';

    SET @cNewVersion = '22';
    SET @cNewStructure = '21';
    SET @cNewContent = '001';
    SET @cNewDescription = 'Quest_Money_By_Level';
    SET @cNewComment = 'quest money by the level of the player';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- DDL implicitly commits; IF NOT EXISTS makes a retry safe
        CREATE TABLE IF NOT EXISTS `quest_money_level` (
          `level` tinyint(3) unsigned NOT NULL COMMENT 'Level of the player, 1 to 85.',
          `money1` int(10) unsigned NOT NULL DEFAULT 0 COMMENT 'Copper of share 1.',
          `money2` int(10) unsigned NOT NULL DEFAULT 0 COMMENT 'Copper of share 2.',
          `money3` int(10) unsigned NOT NULL DEFAULT 0 COMMENT 'Copper of share 3.',
          `money4` int(10) unsigned NOT NULL DEFAULT 0 COMMENT 'Copper of share 4.',
          `money5` int(10) unsigned NOT NULL DEFAULT 0 COMMENT 'Copper of share 5.',
          `money6` int(10) unsigned NOT NULL DEFAULT 0 COMMENT 'Copper of share 6.',
          `money7` int(10) unsigned NOT NULL DEFAULT 0 COMMENT 'Copper of share 7.',
          `money8` int(10) unsigned NOT NULL DEFAULT 0 COMMENT 'Copper of share 8.',
          PRIMARY KEY (`level`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='Quest reward money by player level';

        IF NOT EXISTS (SELECT 1 FROM `information_schema`.`COLUMNS`
                    WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = 'quest_template'
                      AND `COLUMN_NAME` = 'RewMoneyId') THEN
            ALTER TABLE `quest_template`
                ADD COLUMN `RewMoneyId` TINYINT(3) UNSIGNED NOT NULL DEFAULT '0'
                    COMMENT 'Column of quest_money_level that pays by the player''s level, 0 for RewOrReqMoney.' AFTER `RewMoneyMaxLevel`;
        END IF;

        DELETE FROM `quest_money_level`;
        INSERT INTO `quest_money_level` (`level`, `money1`, `money2`, `money3`, `money4`, `money5`, `money6`, `money7`, `money8`) VALUES
        (1,2,4,8,12,15,30,50,75),
        (2,3,9,17,25,35,65,100,125),
        (3,5,13,25,40,50,100,150,200),
        (4,7,20,35,55,75,150,225,300),
        (5,10,25,50,75,100,200,300,400),
        (6,13,35,65,100,125,250,400,500),
        (7,17,45,85,125,175,350,500,700),
        (8,22,55,110,175,225,450,700,900),
        (9,30,70,150,200,300,600,900,1200),
        (10,35,85,175,250,350,700,1000,1300),
        (11,45,100,200,300,400,800,1300,1700),
        (12,50,125,250,350,500,1000,1500,2000),
        (13,60,150,300,400,600,1100,1700,2300),
        (14,65,150,300,500,600,1300,2000,2600),
        (15,70,175,350,500,700,1400,2000,2700),
        (16,80,200,400,600,800,1600,2500,3300),
        (17,90,200,450,700,900,1800,2500,3300),
        (18,100,250,500,700,1000,2000,3000,4000),
        (19,100,250,500,800,1100,2000,3000,4000),
        (20,125,300,600,900,1200,2500,3500,4700),
        (21,125,350,700,1000,1300,2500,4000,5300),
        (22,150,350,700,1100,1400,3000,4500,6000),
        (23,150,400,800,1200,1500,3000,4500,6000),
        (24,175,450,800,1300,1700,3500,5000,6700),
        (25,175,500,900,1400,1800,3500,5500,7300),
        (26,200,500,1000,1500,2000,4000,6000,8000),
        (27,225,600,1100,1700,2200,4500,6500,8700),
        (28,250,600,1200,1800,2500,5000,7000,9300),
        (29,250,600,1300,1900,2500,5000,7500,10000),
        (30,250,700,1400,2100,2500,5500,8000,10700),
        (31,300,800,1500,2200,3000,6000,9000,12000),
        (32,300,800,1600,2500,3000,6500,9500,12700),
        (33,350,800,1700,2500,3500,6500,10000,13300),
        (34,350,900,1700,2500,3500,7000,10500,14000),
        (35,350,900,1800,2500,3500,7500,11000,14700),
        (36,400,1000,2000,3000,4000,7500,11500,15300),
        (37,400,1000,2000,3000,4000,8000,12000,16000),
        (38,400,1100,2000,3000,4500,8500,13000,17300),
        (39,450,1200,2300,3500,4500,9000,14000,18700),
        (40,500,1300,2500,3500,5000,10000,15000,20000),
        (41,500,1400,2500,4000,5500,11000,16000,21300),
        (42,600,1400,3000,4500,5500,11500,17000,22700),
        (43,600,1500,3000,4500,6000,12000,18000,24000),
        (44,600,1600,3000,5000,6500,12500,19000,25300),
        (45,600,1700,3000,5000,6500,13000,19500,26000),
        (46,700,1700,3500,5000,6500,13000,20000,26700),
        (47,700,1700,3500,5000,7000,13500,20500,27300),
        (48,700,1700,3500,5000,7000,14000,21000,28000),
        (49,700,1800,3500,5500,7000,14000,21000,28000),
        (50,700,1900,3500,5500,7500,14500,22000,29300),
        (51,800,1900,4000,6000,7500,15000,22500,30000),
        (52,800,1900,4000,6000,7500,15500,23000,30700),
        (53,800,2000,4000,6000,8000,16000,24000,32000),
        (54,800,2100,4000,6000,8000,16500,24500,32700),
        (55,800,2100,4000,6000,8500,16500,25000,33300),
        (56,900,2100,4000,6500,8500,17000,25500,34000),
        (57,900,2200,4500,6500,8500,17000,26000,34700),
        (58,900,2300,4500,7000,9000,17500,26500,35300),
        (59,900,2300,4500,7000,9000,18000,26500,35300),
        (60,900,2300,4500,7000,9000,18000,27000,36000),
        (61,2000,5200,10000,15000,20000,40000,60000,80000),
        (62,2800,6800,14000,21000,27000,54000,81000,108000),
        (63,3000,7400,15000,23000,29000,58000,87000,116000),
        (64,3200,8000,16000,24000,31000,62000,93000,124000),
        (65,3400,8400,17000,26000,33000,66000,99000,132000),
        (66,3600,9000,18000,27000,35000,70000,105000,140000),
        (67,3800,9400,19000,29000,37000,74000,111000,148000),
        (68,4000,10000,20000,30000,39000,78000,117000,156000),
        (69,4200,10400,21000,32000,41000,82000,123000,164000),
        (70,4400,11200,22000,34000,44000,88000,132000,176000),
        (71,4800,12000,24000,37000,47000,94000,141000,188000),
        (72,5000,12800,25000,39000,50000,100000,150000,200000),
        (73,5400,13600,27000,41000,53000,106000,159000,212000),
        (74,5600,14400,28000,44000,56000,112000,168000,224000),
        (75,6000,15000,30000,46000,59000,118000,177000,236000),
        (76,6200,15800,31000,48000,62000,124000,186000,248000),
        (77,6600,16600,33000,51000,65000,130000,195000,260000),
        (78,6800,17000,34000,53000,68000,136000,204000,272000),
        (79,7200,18000,36000,55000,71000,142000,213000,284000),
        (80,7400,19000,37000,58000,74000,148000,222000,296000),
        (81,7800,19500,39000,59000,78000,156000,234000,312000),
        (82,8200,20500,41000,62000,82000,164000,246000,328000),
        (83,8600,21500,43000,65000,86000,172000,258000,344000),
        (84,9000,22500,45000,68000,90000,180000,270000,360000),
        (85,9400,23500,47000,71000,94000,188000,282000,376000);

        -- the share of a quest is the one whose level 1 amount it holds
        UPDATE `quest_template`
           SET `RewMoneyId` = CASE `RewOrReqMoney`
                   WHEN 2 THEN 1
                   WHEN 4 THEN 2
                   WHEN 8 THEN 3
                   WHEN 12 THEN 4
                   WHEN 15 THEN 5
                   WHEN 30 THEN 6
                   WHEN 50 THEN 7
                   WHEN 75 THEN 8
               END
         WHERE `QuestLevel` = -1 AND `RewOrReqMoney` IN (2,4,8,12,15,30,50,75);

        -- Striking Back holds another amount, of the second share
        UPDATE `quest_template` SET `RewMoneyId` = 2 WHERE `entry` = 11954 AND `QuestLevel` = -1 AND `RewOrReqMoney` = 9400;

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
