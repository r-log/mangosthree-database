-- ----------------------------------------------------------------
-- Daily quests that take turns: of each giver's cooking, fishing and jewelcrafting dailies one is offered a day, the
-- same one to everybody, and it changes at the daily reset (4.3.4). The new table `quest_daily_rotation` names them.
--
-- A side has one cooking and one fishing daily a day over all its capitals, so those quests share an exclusive group.
-- The jewelcrafting dailies of Stormwind and Orgrimmar need Jewelcrafting 475.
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
    SET @cOldContent = '003';

    SET @cNewVersion = '22';
    SET @cNewStructure = '18';
    SET @cNewContent = '001';
    SET @cNewDescription = 'Daily_Quest_Rotation';
    SET @cNewComment = 'one daily a day from each giver';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        -- which daily quests take turns; a CREATE TABLE commits by itself, so it stands before the transaction
        CREATE TABLE IF NOT EXISTS `quest_daily_rotation` (
          `quest` mediumint(8) unsigned NOT NULL COMMENT 'Daily quest (See quest_template.entry).',
          `rotation` smallint(5) unsigned NOT NULL COMMENT 'Of each rotation one choice is offered a day.',
          `choice` tinyint(3) unsigned NOT NULL COMMENT 'Choice within the rotation; quests sharing it are offered together.',
          `comment` varchar(255) NOT NULL DEFAULT '' COMMENT 'Giver and quest.',
          PRIMARY KEY (`quest`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8;

        START TRANSACTION;

        DELETE FROM `quest_daily_rotation`;
        INSERT INTO `quest_daily_rotation` (`quest`, `rotation`, `choice`, `comment`) VALUES
        (11377,1,1,'The Rokk - Revenge is Tasty'),
        (11379,1,2,'The Rokk - Super Hot Stew'),
        (11380,1,3,'The Rokk - Manalicious'),
        (11381,1,4,'The Rokk - Soup for the Soul'),
        (11665,2,1,'Old Man Barlo - Crocolisks in the City'),
        (11666,2,2,'Old Man Barlo - Bait Bandits'),
        (11667,2,3,'Old Man Barlo - The One That Got Away'),
        (11668,2,4,'Old Man Barlo - Shrimpin\' Ain\'t Easy'),
        (11669,2,5,'Old Man Barlo - Felblood Fillet'),
        (13100,3,1,'Katherine Lee - Infused Mushroom Meatloaf'),
        (13101,3,2,'Katherine Lee - Convention at the Legerdemain'),
        (13102,3,3,'Katherine Lee - Sewer Stew'),
        (13103,3,4,'Katherine Lee - Cheese for Glowergold'),
        (13107,3,5,'Katherine Lee - Mustard Dogs!'),
        (13112,4,1,'Awilo Lon\'gomba - Infused Mushroom Meatloaf'),
        (13113,4,2,'Awilo Lon\'gomba - Convention at the Legerdemain'),
        (13114,4,3,'Awilo Lon\'gomba - Sewer Stew'),
        (13115,4,4,'Awilo Lon\'gomba - Cheese for Glowergold'),
        (13116,4,5,'Awilo Lon\'gomba - Mustard Dogs!'),
        (13830,5,1,'Marcia Chase - The Ghostfish'),
        (13832,5,2,'Marcia Chase - Jewel Of The Sewers'),
        (13833,5,3,'Marcia Chase - Blood Is Thicker'),
        (13834,5,4,'Marcia Chase - Dangerously Delicious'),
        (13836,5,5,'Marcia Chase - Disarmed!'),
        (12958,6,1,'Timothy Jones - Shipment: Blood Jade Amulet'),
        (12959,6,2,'Timothy Jones - Shipment: Glowing Ivory Figurine'),
        (12960,6,3,'Timothy Jones - Shipment: Wicked Sun Brooch'),
        (12961,6,4,'Timothy Jones - Shipment: Intricate Bone Figurine'),
        (12962,6,5,'Timothy Jones - Shipment: Bright Armor Relic'),
        (12963,6,6,'Timothy Jones - Shipment: Shifting Sun Curio'),
        (26153,7,1,'Robby Flay - Penny\'s Pumpkin Pancakes'),
        (26177,7,2,'Robby Flay - Feeling Crabby?'),
        (26183,7,3,'Robby Flay - The King\'s Cider'),
        (26190,7,4,'Robby Flay - A Fisherman\'s Feast'),
        (26192,7,5,'Robby Flay - Orphans Like Cookies Too!'),
        (29351,8,1,'Daryl Riknussun - A Round for the Guards'),
        (29352,8,2,'Daryl Riknussun - A Fowl Shortage'),
        (29353,8,3,'Daryl Riknussun - Keepin\' the Haggis Flowin\''),
        (29355,8,4,'Daryl Riknussun - Can\'t Get Enough Spice Bread'),
        (29356,8,5,'Daryl Riknussun - I Need to Cask a Favor'),
        (29313,9,1,'Alegorn - The Secret to Perfect Kimchi'),
        (29314,9,2,'Alegorn - Remembering the Ancestors'),
        (29316,9,3,'Alegorn - Back to Basics'),
        (29318,9,4,'Alegorn - Ribs for the Sentinels'),
        (29357,9,5,'Alegorn - Spice Bread Aplenty'),
        (26414,10,1,'Catherine Leland - Hitting a Walleye'),
        (26420,10,2,'Catherine Leland - Diggin\' For Worms'),
        (26442,10,3,'Catherine Leland - Rock Lobster'),
        (26488,10,4,'Catherine Leland - Big Gulp'),
        (26536,10,5,'Catherine Leland - Thunder Falls'),
        (29342,11,1,'Grimnur Stonebrand - Cold Water Fishing'),
        (29343,11,2,'Grimnur Stonebrand - One fer the Ages'),
        (29344,11,3,'Grimnur Stonebrand - Fish fer Squirky'),
        (29347,11,4,'Grimnur Stonebrand - Live Bait'),
        (29350,11,5,'Grimnur Stonebrand - The Gnomish Bait-o-Matic'),
        (29321,12,1,'Astaia - Happy as a Clam Digger'),
        (29323,12,2,'Astaia - Stocking Up'),
        (29324,12,3,'Astaia - The Sister\'s Pendant'),
        (29325,12,4,'Astaia - A Slippery Snack'),
        (29359,12,5,'Astaia - An Old Favorite'),
        (26220,13,1,'Marogg - Everything Is Better with Bacon'),
        (26226,13,2,'Marogg - Crawfish Creole'),
        (26227,13,3,'Marogg - Careful, This Fruit Bites Back'),
        (26233,13,4,'Marogg - Stealing From Our Own'),
        (26234,13,4,'Marogg - Stealing From Our Own'),
        (26235,13,5,'Marogg - Even Thieves Get Hungry'),
        (29315,14,1,'Eunice Burch - Fungus Among Us'),
        (29332,14,2,'Eunice Burch - Lily, Oh Lily'),
        (29333,14,3,'Eunice Burch - Escargot A Go-Go'),
        (29334,14,4,'Eunice Burch - Roach Coach'),
        (29360,14,5,'Eunice Burch - Would You Like Some Flies With That?'),
        (29358,15,1,'Aska Mistrunner - Pining for Nuts'),
        (29362,15,2,'Aska Mistrunner - "Magic" Mushrooms'),
        (29363,15,3,'Aska Mistrunner - Mulgore Spice Bread'),
        (29364,15,4,'Aska Mistrunner - Corn Mash'),
        (29365,15,5,'Aska Mistrunner - Perfectly Picked Portions'),
        (26543,16,1,'Razgar - Clammy Hands'),
        (26556,16,2,'Razgar - No Dumping Allowed'),
        (26557,16,3,'Razgar - A Staggering Effort'),
        (26572,16,4,'Razgar - A Golden Opportunity'),
        (26588,16,5,'Razgar - A Furious Catch'),
        (29317,17,1,'Armand Cromwell - Fish Head'),
        (29319,17,2,'Armand Cromwell - Tadpole Terror'),
        (29320,17,3,'Armand Cromwell - Like Pike?'),
        (29322,17,4,'Armand Cromwell - Time for Slime'),
        (29361,17,5,'Armand Cromwell - Moat Monster!'),
        (29345,18,1,'Kah Mistrunner - Pond Predators'),
        (29346,18,2,'Kah Mistrunner - The Ring\'s the Thing'),
        (29348,18,3,'Kah Mistrunner - The Race to Restock'),
        (29349,18,4,'Kah Mistrunner - Craving Crayfish'),
        (29354,18,5,'Kah Mistrunner - Shiny Baubles'),
        (25105,19,1,'Isabel Jones - Nibbler!  No!'),
        (25154,19,2,'Isabel Jones - A Present for Lila'),
        (25155,19,3,'Isabel Jones - Ogrezonians in the Mood'),
        (25156,19,4,'Isabel Jones - Elemental Goo'),
        (25157,19,5,'Isabel Jones - The Latest Fashion!'),
        (25158,20,1,'Marith Lazuria - Nibbler!  No!'),
        (25159,20,2,'Marith Lazuria - The Latest Fashion!'),
        (25160,20,3,'Marith Lazuria - A Present for Lila'),
        (25161,20,4,'Marith Lazuria - Ogrezonians in the Mood'),
        (25162,20,5,'Marith Lazuria - Elemental Goo');

        -- one cooking and one fishing daily a day for a side, whichever of its cities gives it
        UPDATE `quest_template` SET `ExclusiveGroup` = 26183 WHERE `entry` IN (29313,29314,29316,29318,29351,29352,29353,29355,29356,29357);
        UPDATE `quest_template` SET `ExclusiveGroup` = 26488 WHERE `entry` IN (29321,29323,29324,29325,29342,29343,29344,29347,29350,29359);
        UPDATE `quest_template` SET `ExclusiveGroup` = 26235 WHERE `entry` IN (29315,29332,29333,29334,29358,29360,29362,29363,29364,29365);
        UPDATE `quest_template` SET `ExclusiveGroup` = 26572 WHERE `entry` IN (29317,29319,29320,29322,29345,29346,29348,29349,29354,29361);

        -- the jewelcrafting dailies of the capitals are given from 475
        UPDATE `quest_template` SET `RequiredSkillValue` = 475 WHERE `entry` IN (25105,25154,25155,25156,25157,25158,25159,25160,25161,25162);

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
