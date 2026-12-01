-- ----------------------------------------------------------------
-- The warlock's Demonology rows for 4.3.4.
--
-- In spell_proc_event the letter of a SpellFamilyMask column is the
-- mask word (A word 0, B word 1, C word 2) and its digit the effect
-- index: SpellFamilyMaskB0 is word 1 of effect 0's mask.
--
--   - 47245 (Molten Core, ranks 47246 and 47247 take its row): the
--     talent procs from Immolate (fire, word 0 bit 4) as its text
--     says; the old row named Corruption and the Shadow school.
--   - 47383, 71162, 71165 (the Molten Core buff of each rank): one
--     charge goes at the cast end of each Incinerate (the effects'
--     own mask). 71165's spell chance is 0, so its row carries 100.
--   - 85103 (Cremation, rank 85104 takes its row): effect 1 procs
--     from Hand of Gul'dan.
--   - 85106 (Impending Doom, ranks 85107 and 85108 take its row):
--     effect 0 procs from Shadow Bolt, Hand of Gul'dan, Incinerate
--     and Soul Fire.
--   - 91702 (the demons' Mana Feed passive): procs on a critical
--     hit of the five Basic Attacks (Firebolt, Lash of Pain, Shadow
--     Bite, Torment, Legion Strike).
--   - 47236 (Demonic Pact): the demon carries 53646.
--   - 30213 (Legion Strike) and 89753 (Felstorm's tick): their attack
--     power shares, 0.264 and 0.231, from the spells' texts.
--   - 46157 (Hand of Gul'dan's meteor): its own AI; its spell click
--     row (90105) goes.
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
    SET @cOldContent = '026';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '027';
    SET @cNewDescription = 'Warlock_Demonology_Rows';
    SET @cNewComment = 'The warlock''s Demonology rows for 4.3.4';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Molten Core: Immolate procs it, any school.
        UPDATE `spell_proc_event` SET `SchoolMask` = 0, `SpellFamilyMaskA0` = 4 WHERE `entry` = 47245;

        -- Molten Core's buff, Cremation, Impending Doom and Mana Feed.
        INSERT INTO `spell_proc_event` (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`, `SpellFamilyMaskA2`,
            `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`, `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`,
            `procFlags`, `procEx`, `ppmRate`, `CustomChance`, `Cooldown`) VALUES
            (47383, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 65536, 524288, 0, 0, 0),
            (71162, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 65536, 524288, 0, 0, 0),
            (71165, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 65536, 524288, 0, 100, 0),
            (85103, 0, 5, 0, 2097152, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
            (85106, 0, 5, 2097153, 0, 0, 192, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
            (91702, 0, 5, 12288, 0, 0, 4194304, 0, 0, 201326592, 0, 0, 0, 2, 0, 0, 0)
        ON DUPLICATE KEY UPDATE `SchoolMask` = VALUES(`SchoolMask`), `SpellFamilyName` = VALUES(`SpellFamilyName`),
            `SpellFamilyMaskA0` = VALUES(`SpellFamilyMaskA0`), `SpellFamilyMaskA1` = VALUES(`SpellFamilyMaskA1`),
            `SpellFamilyMaskA2` = VALUES(`SpellFamilyMaskA2`), `SpellFamilyMaskB0` = VALUES(`SpellFamilyMaskB0`),
            `SpellFamilyMaskB1` = VALUES(`SpellFamilyMaskB1`), `SpellFamilyMaskB2` = VALUES(`SpellFamilyMaskB2`),
            `SpellFamilyMaskC0` = VALUES(`SpellFamilyMaskC0`), `SpellFamilyMaskC1` = VALUES(`SpellFamilyMaskC1`),
            `SpellFamilyMaskC2` = VALUES(`SpellFamilyMaskC2`), `procFlags` = VALUES(`procFlags`), `procEx` = VALUES(`procEx`),
            `ppmRate` = VALUES(`ppmRate`), `CustomChance` = VALUES(`CustomChance`), `Cooldown` = VALUES(`Cooldown`);

        -- Demonic Pact: the demon carries 53646.
        INSERT INTO `spell_pet_auras` (`spell`, `effectId`, `pet`, `aura`) VALUES (47236, 0, 0, 53646)
        ON DUPLICATE KEY UPDATE `aura` = VALUES(`aura`);

        -- The Felguard's attack power shares.
        INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
            (30213, 0, 0, 0.264, 0, 'Legion Strike - 0.264*pet AP (4.3.4 text)'),
            (89753, 0, 0, 0.231, 0, 'Felstorm tick - 0.231*pet AP (89753 text; 89751 says 0.33)')
        ON DUPLICATE KEY UPDATE `direct_bonus` = VALUES(`direct_bonus`), `dot_bonus` = VALUES(`dot_bonus`),
            `ap_bonus` = VALUES(`ap_bonus`), `ap_dot_bonus` = VALUES(`ap_dot_bonus`), `comments` = VALUES(`comments`);

        -- Hand of Gul'dan's meteor: its own AI, no spell click.
        UPDATE `creature_template` SET `AIName` = 'HandOfGuldanAI' WHERE `Entry` = 46157;
        DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 46157;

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
