-- ----------------------------------------------------------------
-- Paladin Holy proc rows (the 4.3.4 client data, build 15595).
--
-- Daybreak (88820, 88821): the two ranks are proc auras (aura 42,
-- 10 and 20 percent from the client) that cast 88819, the aura that
-- makes the next Holy Shock start no cooldown. The client's class
-- mask on their one effect (word 0 0x2010, word 1 0x8) does not fit
-- their text, "Your Flash of Light, Holy Light and Divine Light have
-- a chance to ...". The first rank gets a row whose mask is Flash of
-- Light (0x40000000) and Holy Light (0x80000000) in word 0 and
-- Divine Light (0x400) in word 2. A row of a later rank in a chain
-- is refused unless it has a ppm rate, so the second rank (88821)
-- has none: it takes the first rank's row when the table loads and
-- keeps its own 20 percent. procFlags and the chance stay 0: both
-- are the client's (procFlags 16384, a successful cast of a helpful
-- spell; 10 and 20 percent). Holy Radiance is not in the text and
-- not in the mask.
--
-- Tower of Radiance (84800, 85511, 85512): the three ranks hold 33,
-- 66 and 100 in base points, not as a proc chance, and a class mask
-- that does not fit the retail heals. The first rank gets one row:
-- procFlags 16384 (a successful cast of a helpful spell), Flash of
-- Light (0x40000000) in word 0 and Divine Light (0x400) in word 2 of
-- the first effect, so not Holy Light, and a custom chance of 100;
-- the two later ranks take the row when the table loads. The rank's
-- own 33, 66 or 100 is rolled by the check-proc script of the three
-- ranks, which also asks for the healer's Beacon on the healed unit.
-- The row must never exist without that script.
--
-- The family mask columns are read for each effect of the aura: A0,
-- A1 and A2 are word 0 of effects 0, 1 and 2, B0 to B2 word 1 of
-- them and C0 to C2 word 2 of them. The aura is read by its first
-- effect, so the row sets A0 and C0. The columns not named are 0.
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
    SET @cOldContent = '048';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '049';
    SET @cNewDescription = 'Paladin_Holy_Proc_Rows';
    SET @cNewComment = 'Paladin Holy proc rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Daybreak: Flash of Light, Holy Light and Divine Light start it.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (88820, 88821);
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`,
            `SpellFamilyMaskA2`, `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`, `SpellFamilyMaskC0`,
            `SpellFamilyMaskC1`, `SpellFamilyMaskC2`, `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`)
            VALUES (88820, 0, 10, 3221225472, 0, 0, 0, 0, 0, 1024, 0, 0, 0, 0, 0, 0, 0);

        -- Tower of Radiance: Flash of Light and Divine Light on the holder of the Beacon.
        DELETE FROM `spell_proc_event` WHERE `entry` = 84800;
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`,
            `SpellFamilyMaskA2`, `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`, `SpellFamilyMaskC0`,
            `SpellFamilyMaskC1`, `SpellFamilyMaskC2`, `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`)
            VALUES (84800, 0, 10, 1073741824, 0, 0, 0, 0, 0, 1024, 0, 0, 16384, 0, 0, 100, 0);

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
