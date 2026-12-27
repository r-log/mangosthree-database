-- ----------------------------------------------------------------
-- Hunter Beast Mastery rows (the 4.3.4 client data, build 15595).
--
-- What starts Cobra Strikes, Invigoration and Crouching Tiger, Hidden
-- Chimera, the pet's part of a glyph, and the threat of Intimidation.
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
    SET @cOldContent = '067';

    SET @cNewVersion = '22';
    SET @cNewStructure = '16';
    SET @cNewContent = '068';
    SET @cNewDescription = 'Hunter_Beast_Mastery_Rows';
    SET @cNewComment = 'Hunter Beast Mastery rows';

    SET @cCurResult := (SELECT `description` FROM `db_version` ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version` WHERE `version` = @cOldVersion AND `structure` = @cOldStructure AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version` = @cNewVersion AND `structure` = @cNewStructure AND `content` = @cNewContent);

    IF (@cCurResult = @cOldResult) THEN
        START TRANSACTION;

        -- Cobra Strikes (53256): any Arcane Shot that hits, critical or not (the row asked for a critical and named
        -- Steady Shot too). Invigoration (53397): the critical of a Basic Attack alone. Crouching Tiger, Hidden Chimera
        -- (82898): any direct hit taken, absorbed or without damage too, once in 2 s; the school mask stands in for the masks of the client's effects,
        -- which name the abilities it shortens. Improved Mend Pet (19572) rolls on the ticks of Mend Pet, and the Glyph
        -- of Lesser Proportion (57870) goes with the pet: neither is a proc.
        DELETE FROM `spell_proc_event` WHERE `entry` IN (53256, 53397, 82898, 19572, 57870);
        INSERT INTO `spell_proc_event`
            (`entry`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMaskA0`, `SpellFamilyMaskA1`,
            `SpellFamilyMaskA2`, `SpellFamilyMaskB0`, `SpellFamilyMaskB1`, `SpellFamilyMaskB2`,
            `SpellFamilyMaskC0`, `SpellFamilyMaskC1`, `SpellFamilyMaskC2`, `procFlags`, `procEx`, `ppmRate`,
            `CustomChance`, `Cooldown`)
        VALUES
            (53256, 0, 9, 2048, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
            (53397, 0, 9, 524288, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0),
            (82898, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 16387, 0, 0, 2000);

        -- Glyph of Lesser Proportion: the hunter's pet holds Lesser Proportion while he has the glyph.
        DELETE FROM `spell_pet_auras` WHERE `spell` = 57870;
        INSERT INTO `spell_pet_auras` (`spell`, `effectId`, `pet`, `aura`) VALUES (57870, 0, 0, 57894);

        -- Intimidation's stun: its threat is the effect's own.
        DELETE FROM `spell_threat` WHERE `entry` = 24394;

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
