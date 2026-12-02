-- ----------------------------------------------------------------
-- The warlock's Destruction rows for 4.3.4.
--
-- In spell_proc_event the letter of a SpellFamilyMask column is the
-- mask word (A word 0, B word 1, C word 2) and its digit the effect
-- index: SpellFamilyMaskB0 is word 1 of effect 0's mask. A higher
-- rank takes its first rank's row; a row of its own is refused
-- unless it carries a ppm rate.
--
--   - 17793 (Shadow and Flame, ranks 17796 and 17801 take its row):
--     procs from Shadow Bolt and Incinerate, a normal or a critical
--     hit; the old row took a Shadow Bolt crit only.
--   - 30293 (Soul Leech, rank 30295 takes its row): procs from
--     Shadowburn, Soul Fire and Chaos Bolt alone; the old row named
--     seven spells.
--   - 54278 (the Imp's Empowered Imp passive): procs from any hit of
--     Firebolt; the old row took a critical hit of any spell.
--   - 30299 (Nether Protection, rank 30301 takes its row): a hit
--     absorbed in full procs it too, at 50% for both ranks (rank 2
--     has no chance of its own in the client data).
--   - 18119 (Improved Soul Fire, rank 18120 takes its row): procs when
--     Soul Fire hits.
--   - 47283 (Empowered Imp's buff): its one charge goes at the cast
--     end of the next Soul Fire. Its spell chance is 0, so its row
--     carries 100.
--   - 85113 (Aftermath, rank 85114 takes its row): effect 0 procs
--     from Rain of Fire and Conflagrate; its row carries 100, so the
--     server rolls the daze and the stun itself.
--   - 85466 (Bane of Havoc's tracker): any school, no class mask.
--   - 91986 (Burning Embers, rank 85112 takes its row): effect 0
--     procs from Soul Fire.
--   - 17767 (the Voidwalker's Consume Shadows): its spell chance is
--     0, so its row carries 100; the stealth detection (54501) lands
--     at the channel's first heal tick.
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
    SET @cOldContent = '027';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '028';
    SET @cNewDescription = 'Warlock_Destruction_Rows';
    SET @cNewComment = 'The warlock''s Destruction rows for 4.3.4';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Shadow and Flame: Shadow Bolt and Incinerate, any hit.
        UPDATE `spell_proc_event` SET `SpellFamilyMaskB0` = 64, `SpellFamilyMaskB1` = 64, `SpellFamilyMaskB2` = 64, `procEx` = 0
        WHERE `entry` = 17793;

        -- Soul Leech: Shadowburn, Soul Fire and Chaos Bolt.
        UPDATE `spell_proc_event` SET `SpellFamilyMaskA0` = 128, `SpellFamilyMaskA1` = 0, `SpellFamilyMaskA2` = 0,
            `SpellFamilyMaskB0` = 131200, `SpellFamilyMaskB1` = 0, `SpellFamilyMaskB2` = 0
        WHERE `entry` = 30293;

        -- Empowered Imp: any hit of the Imp's Firebolt.
        UPDATE `spell_proc_event` SET `SchoolMask` = 0, `SpellFamilyName` = 5, `SpellFamilyMaskA0` = 4096, `procEx` = 0
        WHERE `entry` = 54278;

        -- Consume Shadows: its stealth detection at the first tick.
        UPDATE `spell_proc_event` SET `CustomChance` = 100 WHERE `entry` = 17767;

        -- Nether Protection: a hit absorbed in full too, 50% for both ranks.
        UPDATE `spell_proc_event` SET `procFlags` = 664232, `procEx` = 16387, `CustomChance` = 50 WHERE `entry` = 30299;

        -- Improved Soul Fire, Empowered Imp's buff, Aftermath, Bane of Havoc's tracker and Burning Embers.
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`, `SpellFamilyMaskA2`,
            `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`, `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`,
            `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`) VALUES
            (18119, 0, 5, 0, 0, 0, 128, 0, 0, 0, 0, 0, 65536, 0, 0, 0, 0),
            (47283, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 65536, 524288, 0, 100, 0),
            (85113, 0, 5, 32, 0, 0, 8388608, 0, 0, 0, 0, 0, 0, 0, 0, 100, 0),
            (85466, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
            (91986, 0, 5, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        ON DUPLICATE KEY UPDATE `SchoolMask` = VALUES(`SchoolMask`), `SpellFamilyName` = VALUES(`SpellFamilyName`),
            `SpellFamilyMaskA0` = VALUES(`SpellFamilyMaskA0`), `SpellFamilyMaskA1` = VALUES(`SpellFamilyMaskA1`),
            `SpellFamilyMaskA2` = VALUES(`SpellFamilyMaskA2`), `SpellFamilyMaskB0` = VALUES(`SpellFamilyMaskB0`),
            `SpellFamilyMaskB1` = VALUES(`SpellFamilyMaskB1`), `SpellFamilyMaskB2` = VALUES(`SpellFamilyMaskB2`),
            `SpellFamilyMaskC0` = VALUES(`SpellFamilyMaskC0`), `SpellFamilyMaskC1` = VALUES(`SpellFamilyMaskC1`),
            `SpellFamilyMaskC2` = VALUES(`SpellFamilyMaskC2`), `procFlags` = VALUES(`procFlags`), `procEx` = VALUES(`procEx`),
            `ppmRate` = VALUES(`ppmRate`), `CustomChance` = VALUES(`CustomChance`), `Cooldown` = VALUES(`Cooldown`);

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
