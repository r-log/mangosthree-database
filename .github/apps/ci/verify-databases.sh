#!/usr/bin/env bash
# Asserts that an installation produced by install-databases.sh reached the state the
# repository describes: the top db_version row of each database equals the release,
# structure and content numbers encoded in the newest update file's name
# (RelVV_SS_CCC_*.sql), and a few representative tables are populated. Exit 1 on any
# mismatch. A successful SQL exit code alone proves nothing here: the updates are
# version-guarded and skip themselves silently when applied out of order.
#
#   .github/apps/ci/verify-databases.sh [-h host] [-P port] [-u user] [-p password] [--empty]
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/../../.."

host=127.0.0.1
port=3306
user=root
pass=""
populate=1
while [ $# -gt 0 ]; do
    case "$1" in
        -h) host=$2; shift 2 ;;
        -P) port=$2; shift 2 ;;
        -u) user=$2; shift 2 ;;
        -p) pass=$2; shift 2 ;;
        --empty) populate=0; shift ;;
        *) echo "usage: $0 [-h host] [-P port] [-u user] [-p password] [--empty]" >&2; exit 2 ;;
    esac
done

client=$(command -v mariadb || command -v mysql || true)
[ -n "$client" ] || { echo "no mariadb/mysql client on PATH" >&2; exit 3; }
export MYSQL_PWD="$pass"
query() {
    "$client" -h "$host" -P "$port" -u "$user" --batch --skip-column-names "$1" -e "$2"
}

failures=0
fail() { echo "::error::$*"; failures=$((failures + 1)); }

expected_from_files() {   # newest RelVV_SS_CCC_*.sql under <dir>/Updates -> "VV SS CCC" as integers
    local newest
    newest=$(find "$1/Updates" -name 'Rel*_*_*_*.sql' -printf '%f\n' | sort | tail -n 1)
    [ -n "$newest" ] || { echo "no update files under $1/Updates" >&2; return 1; }
    local v s c
    IFS=_ read -r v s c _ <<< "$newest"
    printf '%d %d %d\n' "$((10#${v#Rel}))" "$((10#$s))" "$((10#$c))"
}

for pair in "realmd Realm" "character3 Character" "mangos3 World"; do
    set -- $pair
    db=$1 dir=$2
    expected=$(expected_from_files "$dir")
    actual=$(query "$db" "SELECT CONCAT(version, ' ', structure, ' ', content) FROM db_version ORDER BY version DESC, structure DESC, content DESC LIMIT 1")
    if [ "$expected" = "$actual" ]; then
        echo "ok   $db db_version = $actual (newest update file in $dir/Updates)"
    else
        fail "$db db_version is '$actual' but the newest update file in $dir/Updates says '$expected' -- an update was skipped or applied out of order"
    fi
done

check_rows() {   # check_rows <db> <table> <min-rows>
    local n
    n=$(query "$1" "SELECT COUNT(*) FROM \`$2\`")
    if [ "$n" -ge "$3" ]; then
        echo "ok   $1.$2 has $n rows"
    else
        fail "$1.$2 has $n rows, expected at least $3"
    fi
}
check_rows realmd realmlist 1
check_rows realmd account 0
check_rows character3 characters 0
if [ $populate = 1 ]; then
    check_rows mangos3 creature_template 1000
    check_rows mangos3 quest_template 1000
    check_rows mangos3 item_template 1000
    check_rows mangos3 item_sparse 8000
fi

check_absent_tables() {   # check_absent_tables <db> <LIKE pattern> -- the removed playerbots objects must not come back
    local n
    n=$(query "$1" "SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = '$1' AND TABLE_NAME LIKE '$2'")
    if [ "$n" -eq 0 ]; then
        echo "ok   $1 has no table like $2"
    else
        fail "$1 still has $n table(s) like $2"
    fi
}
check_absent_column() {   # check_absent_column <db> <table> <column>
    local n
    n=$(query "$1" "SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = '$1' AND TABLE_NAME = '$2' AND COLUMN_NAME = '$3'")
    if [ "$n" -eq 0 ]; then
        echo "ok   $1.$2 has no column $3"
    else
        fail "$1.$2 still has column $3"
    fi
}
check_absent_index() {   # check_absent_index <db> <LIKE pattern on the index name>
    local n
    n=$(query "$1" "SELECT COUNT(DISTINCT TABLE_NAME, INDEX_NAME) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = '$1' AND INDEX_NAME LIKE '$2'")
    if [ "$n" -eq 0 ]; then
        echo "ok   $1 has no index like $2"
    else
        fail "$1 still has $n index(es) like $2"
    fi
}
check_rows_where() {   # check_rows_where <db> <table> <where> <expected-count>
    local n
    n=$(query "$1" "SELECT COUNT(*) FROM \`$2\` WHERE $3")
    if [ "$n" -eq "$4" ]; then
        echo "ok   $1.$2 has $n row(s) where $3"
    else
        fail "$1.$2 has $n row(s) where $3, expected $4"
    fi
}

check_absent_tables character3 'ai_playerbot%'
check_absent_tables character3 'ahbot_%'
check_absent_index mangos3 'idx_%_loot_template_item'
check_absent_column realmd account playerBot
check_absent_column mangos3 item_template name
check_absent_column mangos3 item_template Unknown2
check_rows_where information_schema COLUMNS "TABLE_SCHEMA = 'mangos3' AND TABLE_NAME IN ('npc_vendor', 'npc_vendor_template') AND COLUMN_NAME = 'item' AND DATA_TYPE = 'mediumint' AND COLUMN_TYPE NOT LIKE '%unsigned%'" 2
check_rows_where information_schema COLUMNS "TABLE_SCHEMA = 'character3' AND TABLE_NAME = 'character_achievement_progress' AND COLUMN_NAME = 'started' AND DATA_TYPE = 'bigint' AND COLUMN_TYPE LIKE '%unsigned%' AND IS_NULLABLE = 'NO'" 1
check_rows_where information_schema COLUMNS "TABLE_SCHEMA = 'character3' AND TABLE_NAME = 'character_void_storage'" 7
check_rows_where information_schema COLUMNS "TABLE_SCHEMA = 'character3' AND TABLE_NAME = 'character_item_refund'" 6
check_rows_where information_schema COLUMNS "TABLE_SCHEMA = 'character3' AND TABLE_NAME IN ('character_aura', 'pet_aura') AND COLUMN_NAME LIKE 'amountbeforebonus%' AND COLUMN_DEFAULT = '-1'" 6
check_rows_where mangos3 mangos_string "entry IN (61, 62, 1015)" 0
check_rows_where mangos3 mangos_string "entry IN (1202, 1203, 1204, 1205, 1206)" 0
check_rows_where mangos3 mangos_string "entry = 1029 AND content_default = 'This command needs a logged-in account and cannot be used from the server console.' AND source_enum_tag = 'LANG_COMMAND_NEEDS_ACCOUNT' AND COALESCE(content_loc1, content_loc2, content_loc3, content_loc4, content_loc5, content_loc6, content_loc7, content_loc8, content_loc9, content_loc10, content_loc11) IS NULL" 1

check_rows_where mangos3 hotfix_data "type = 2442913102" 164
check_rows_where mangos3 spell_template "id IN (37264, 37278, 37365)" 0
check_rows_where mangos3 spell_template "id IN (110158, 111533) AND attr = 2843738368 AND duration_index = 36 AND effect0 = 6 AND effect0_apply_aura_name = 4 AND effect0_radius_idx = 28" 2
check_rows_where mangos3 spell_template "id = 37814 AND attr = 256 AND attr_ex = 268435456 AND effect0 = 0 AND effect0_trigger_spell = 0" 1
check_rows_where mangos3 spell_template "id = 61988 AND attr = 603979776 AND attr_ex = 197768 AND duration_index = 3 AND effect0 = 6 AND effect0_implicit_target_a = 25 AND effect0_apply_aura_name = 4" 1
check_rows_where mangos3 spell_template "id = 32733 AND attr = 536870912 AND attr_ex = 197768 AND duration_index = 31 AND effect0 = 6 AND effect0_implicit_target_a = 1 AND effect0_apply_aura_name = 4" 1
if [ $populate = 1 ]; then
    check_rows_where mangos3 spell_bonus_data "ap_bonus <> 0 OR ap_dot_bonus <> 0" 31
    check_rows_where mangos3 spell_bonus_data "entry > 0" 47
    check_rows_where mangos3 spell_bonus_data "entry = 53351 AND direct_bonus = 0 AND ROUND(ap_bonus, 2) = 0.45 AND ap_dot_bonus = 0" 1
    check_rows_where mangos3 spell_proc_event "SpellFamilyName = 9 AND procFlags = 0 AND procEx = 0 AND ((entry = 99057 AND SpellFamilyMaskB0 = 1 AND SpellFamilyMaskC0 = 4194304) OR (entry = 99059 AND SpellFamilyMaskA0 = 1) OR (entry = 105921 AND SpellFamilyMaskA0 = 2048))" 3
    check_rows_where mangos3 spell_bonus_data "entry = 9007 AND direct_bonus = 0 AND dot_bonus = 0 AND ap_bonus = 0 AND ROUND(ap_dot_bonus, 3) = 0.03" 1
    check_rows_where mangos3 spell_bonus_data "entry IN (879, 2812)" 0
    check_rows_where mangos3 spell_bonus_data "entry = 45524" 0
    check_rows_where mangos3 spell_proc_event "entry = 77606 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 87312 AND procEx = 524288 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry IN (58647, 65661)" 0
    check_rows_where mangos3 spell_proc_event "entry = 51123 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 1 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 51127 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 3 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 51128 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 5 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 51124 AND SchoolMask = 0 AND SpellFamilyName = 15 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 16 AND procEx = 524288 AND ppmRate = 0 AND CustomChance = 100 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 60132 AND SchoolMask = 0 AND SpellFamilyName = 15 AND SpellFamilyMaskA0 = 16 AND SpellFamilyMaskA1 = 16 AND SpellFamilyMaskA2 = 16 AND SpellFamilyMaskB0 = 134348800 AND SpellFamilyMaskB1 = 134348800 AND SpellFamilyMaskB2 = 134348800 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 98970 AND SchoolMask = 0 AND SpellFamilyName = 15 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 1073741824 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 58616" 0
    check_rows_where mangos3 spell_proc_event "entry = 49004 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 51 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 49028 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 524288 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 49222 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 139944 AND procEx = 0 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 49508 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 51 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 49509 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 51 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_bonus_data "entry IN (56815, 66217)" 0
    check_rows_where mangos3 spell_threat "entry = 56815 AND Threat = 0 AND multiplier = 1.5 AND ap_bonus = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 49018 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 1 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 49529 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 2 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 49530 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 3 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 55666 AND SchoolMask = 0 AND SpellFamilyName = 15 AND SpellFamilyMaskA0 = 1 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 134217728 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 8192 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 55667 AND SchoolMask = 0 AND SpellFamilyName = 15 AND SpellFamilyMaskA0 = 1 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 134217728 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 8192 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 96269 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 524288 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 96270 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 524288 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 creature_template "Entry = 27829 AND UnitFlags = 8 AND ExtraFlags = 131072 AND Expansion = 3" 1
    check_rows_where mangos3 creature_template "Entry = 28306 AND RegenerateStats = 0" 1
    check_rows_where mangos3 creature_template "Entry = 26125 AND RegenerateStats = 3 AND MinLevel = 85 AND MaxLevel = 85 AND MinMeleeDmg BETWEEN 622.4 AND 622.5 AND MaxMeleeDmg BETWEEN 933.6 AND 933.7" 1
    check_rows_where mangos3 pet_levelstats "creature_entry = 26125 AND ((level = 85 AND hp = 14921) OR (level = 84 AND hp = 14424) OR (level = 55 AND hp = 2614))" 3
    check_rows_where mangos3 spell_bonus_data "entry = 31707 AND ROUND(direct_bonus, 3) = 0.833 AND dot_bonus = 0" 1
    check_rows_where mangos3 spell_proc_event "entry IN (44445, 11095, 29074, 64343, 79683)" 5
    check_rows_where mangos3 spell_proc_event "entry = 48108" 0
    check_rows_where mangos3 spell_proc_event "entry = 11103 AND SpellFamilyName = 3 AND procEx = 16387" 1
    check_rows_where mangos3 spell_proc_event "entry = 79684 AND SpellFamilyName = 3 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskC0 = 0 AND procFlags = 0 AND procEx = 524288" 1
    check_rows_where mangos3 spell_proc_event "SpellFamilyMaskC0 = 16384 AND ((entry = 44543 AND procEx = 3) OR (entry = 44546 AND procEx = 524288))" 2
    check_rows_where mangos3 spell_proc_event "entry IN (44543, 44546, 44561, 11175) AND procEx IN (3, 524288)" 4
    check_rows_where mangos3 spell_proc_event "entry = 11175 AND SchoolMask = 127 AND SpellFamilyName = 3 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND procEx = 3" 1
    check_rows_where mangos3 pet_levelstats "level = 85 AND ((creature_entry = 510 AND hp = 3946 AND mana = 6400) OR (creature_entry IN (417, 1863) AND mana = 6859))" 3
    check_rows_where mangos3 spell_proc_event "(entry = 31801 AND SchoolMask = 127 AND procFlags = 0 AND ppmRate = 0) OR (entry = 20164 AND SchoolMask = 127 AND procFlags = 65812 AND ppmRate = 0)" 2
    check_rows_where mangos3 spell_proc_event "entry IN (9799, 53486, 31876)" 0
    check_rows_where mangos3 spell_proc_event "entry = 26022 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 16387 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 85285 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 60000" 1
    check_rows_where mangos3 creature_template "Entry = 46506 AND MinMeleeDmg = 5500 AND MaxMeleeDmg = 7000" 1
    check_rows_where mangos3 spell_proc_event "entry = 88820 AND SchoolMask = 0 AND SpellFamilyName = 10 AND SpellFamilyMaskA0 = 3221225472 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 1024 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry IN (88821, 85511, 85512)" 0
    check_rows_where mangos3 spell_proc_event "entry IN (53671, 54925)" 0
    check_rows_where mangos3 spell_proc_event "entry = 20154 AND SchoolMask = 127 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 65812 AND procEx = 0 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 20177 AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 64 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 20911 AND SchoolMask = 127 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 80 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 26016 AND SchoolMask = 0 AND SpellFamilyName = 10 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 294912 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 3 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 56414 AND SchoolMask = 0 AND SpellFamilyName = 10 AND SpellFamilyMaskA0 = 16384 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 16 AND procEx = 3 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 75806 AND SchoolMask = 0 AND SpellFamilyName = 10 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 294912 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 3 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry IN (53695, 53709)" 0
    check_rows_where mangos3 spell_threat "entry = 20925" 0
    check_rows_where mangos3 spell_proc_event "entry = 37657 AND SchoolMask = 127 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 2 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 2500" 1
    check_rows_where mangos3 spell_proc_event "entry = 37705 AND SchoolMask = 127 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 54841 AND SchoolMask = 127 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 2 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 2500" 1
    check_rows_where mangos3 spell_proc_event "entry = 60510 AND SchoolMask = 127 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 71406 AND SchoolMask = 127 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 0 AND CustomChance = 45 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 71545 AND SchoolMask = 127 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 0 AND CustomChance = 45 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 71880 AND SchoolMask = 127 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 1 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 71892 AND SchoolMask = 127 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 0 AND procEx = 0 AND ppmRate = 1 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 53386 AND SchoolMask = 48 AND SpellFamilyName = 15 AND SpellFamilyMaskA0 = 2182250279 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskB0 = 447 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 69648 AND procEx = 3 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 81229 AND SchoolMask = 0 AND SpellFamilyName = 15 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskB0 = 536870916 AND SpellFamilyMaskC0 = 1 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 69648 AND procEx = 3 AND ppmRate = 0 AND CustomChance = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_item_enchant "entry IN (53365, 53386) AND ppmRate = 2" 2
    check_rows_where mangos3 spell_proc_event "entry = 84800 AND CustomChance = 100 AND SchoolMask = 0 AND SpellFamilyName = 10 AND SpellFamilyMaskA0 = 1073741824 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND SpellFamilyMaskC0 = 1024 AND SpellFamilyMaskC1 = 0 AND SpellFamilyMaskC2 = 0 AND procFlags = 16384 AND procEx = 0 AND ppmRate = 0 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry IN (56372, 11185)" 0
    check_rows_where mangos3 spell_proc_event "(entry = 11213 AND procEx = 3 AND Cooldown = 15000) OR (entry = 31571 AND SpellFamilyMaskB0 = 34 AND CustomChance = 100) OR (entry = 79683 AND SpellFamilyMaskA0 = 2048) OR (entry = 31569 AND SpellFamilyMaskA0 = 65536)" 4
    check_rows_where mangos3 spell_proc_event "entry IN (47509, 45234) AND SchoolMask = 127 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskC0 = 0 AND procFlags = 0 AND procEx = 3" 2
    check_rows_where mangos3 spell_proc_event "(entry = 88687 AND SchoolMask = 0 AND SpellFamilyName = 6 AND SpellFamilyMaskA0 = 7296 AND SpellFamilyMaskB0 = 4 AND SpellFamilyMaskC0 = 0 AND procFlags = 0 AND procEx = 0 AND CustomChance = 0) OR (entry = 14892 AND SpellFamilyMaskA0 = 268443136 AND SpellFamilyMaskB0 = 65572 AND procEx = 2) OR (entry = 33142 AND SchoolMask = 127 AND SpellFamilyName = 0 AND procFlags = 0 AND procEx = 3) OR (entry = 63534 AND SpellFamilyMaskA0 = 64 AND procFlags = 16384 AND CustomChance = 100)" 4
    check_rows_where mangos3 spell_proc_event "entry IN (88690, 15362, 33145, 63542)" 0
    check_rows_where mangos3 spell_proc_event "(entry = 33191 AND SchoolMask = 127 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskC0 = 0 AND procFlags = 0 AND procEx = 2) OR (entry = 14910 AND SpellFamilyName = 6 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskC0 = 0 AND SpellFamilyMaskC1 = 65536 AND procFlags = 0 AND procEx = 0) OR (entry = 87192 AND SpellFamilyName = 6 AND SpellFamilyMaskA0 = 8192 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskC0 = 0 AND procFlags = 0 AND procEx = 2)" 3
    check_rows_where mangos3 spell_proc_event "entry IN (78228, 33371, 87195)" 0
    check_rows_where mangos3 spell_proc_event "entry = 63625 AND SpellFamilyName = 6 AND SpellFamilyMaskA0 = 33554432 AND procFlags = 65536 AND procEx = 0 AND CustomChance = 100" 1
    check_rows_where mangos3 spell_proc_event "entry = 63320" 0
    check_rows_where mangos3 spell_proc_event "entry IN (85767, 85768) AND SchoolMask = 0 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskC0 = 0 AND procFlags = 0 AND procEx = 2 AND CustomChance = 0" 2
    check_rows_where mangos3 npc_spellclick_spells "npc_entry = 31897 AND spell_id = 60123 AND quest_start = 0 AND cast_flags = 2 AND condition_id = 0" 1
    check_rows_where mangos3 creature_template_addon "entry = 44214 AND auras = '82690 27985'" 1
    check_rows_where mangos3 creature_template "Entry = 44199 AND UnitFlags = 33554520 AND ModelId1 = 34997" 1
    check_rows_where mangos3 creature_template_addon "entry = 45322 AND auras = '84717 27985'" 1
    check_rows_where mangos3 creature_template "Entry = 45322 AND UnitFlags = 33554520" 1
    check_rows_where mangos3 creature_template "Entry IN (31216, 47243, 47244) AND AIName = 'MirrorImageAI' AND UnitFlags = 0 AND ExtraFlags & 131072 AND Expansion = 3" 3
    check_rows_where mangos3 creature_template "Entry IN (2673, 2674, 12426, 17578, 24792, 30527, 31143, 31144, 31146, 32541, 32542, 32543, 32545, 32546, 32666, 32667, 44171, 44389, 44548, 44614, 44703, 44794, 44820, 44848, 44937, 46647, 48304, 38038) AND ExtraFlags & 524288" 28
    check_rows_where mangos3 creature_template "ExtraFlags & 524288" 28
    check_rows_where mangos3 creature_template "Entry IN (2673, 2674, 12426, 17578, 24792, 30527, 31143, 31144, 31146, 32541, 32542, 32543, 32545, 32546, 32666, 32667, 44171, 44389, 44548, 44614, 44703, 44794, 44820, 44848, 44937, 46647, 48304) AND ExtraFlags & 262144" 24
    check_rows_where mangos3 spell_script_target "entry = 58836 AND type = 1 AND targetEntry IN (31216, 47243, 47244)" 3
    check_rows_where mangos3 creature_template_addon "entry = 89 AND auras = '19483'" 1
    check_rows_where mangos3 creature_template "(Entry = 89 AND AIName = 'InfernalAI') OR (Entry = 11859 AND AIName = 'DoomguardAI')" 2
    check_rows_where mangos3 creature_ai_scripts "creature_id IN (89, 11859)" 0
    check_rows_where mangos3 spell_proc_event "entry = 47195 AND SpellFamilyName = 5 AND SpellFamilyMaskA0 = 2 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 47201 AND SpellFamilyName = 5 AND SpellFamilyMaskA0 = 8 AND SpellFamilyMaskA1 = 8 AND SpellFamilyMaskA2 = 8 AND SpellFamilyMaskB0 = 262144 AND procEx = 65536" 1
    check_rows_where mangos3 spell_proc_event "entry = 47245 AND SchoolMask = 0 AND SpellFamilyName = 5 AND SpellFamilyMaskA0 = 4 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskB0 = 0 AND procFlags = 0" 1
    check_rows_where mangos3 spell_proc_event "entry IN (47383, 71162, 71165) AND SpellFamilyName = 5 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskB0 = 0 AND SpellFamilyMaskC0 = 0 AND procFlags = 65536 AND procEx = 524288 AND CustomChance = IF(entry = 71165, 100, 0)" 3
    check_rows_where mangos3 spell_proc_event "(entry = 85103 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 2097152) OR (entry = 85106 AND SpellFamilyMaskA0 = 2097153 AND SpellFamilyMaskB0 = 192)" 2
    check_rows_where mangos3 spell_proc_event "entry = 91702 AND SpellFamilyName = 5 AND SpellFamilyMaskA0 = 12288 AND SpellFamilyMaskB0 = 4194304 AND SpellFamilyMaskC0 = 201326592 AND procFlags = 0 AND procEx = 2" 1
    check_rows_where mangos3 spell_pet_auras "spell = 47236 AND effectId = 0 AND pet = 0 AND aura = 53646" 1
    check_rows_where mangos3 spell_pet_auras "spell = 34460 AND effectId = 0 AND pet = 0 AND aura = 75447" 1
    check_rows_where mangos3 pet_levelstats "creature_entry = 1 AND ((level = 10 AND hp = 198) OR (level = 31 AND hp = 1006) OR (level = 85 AND hp = 6141))" 3
    check_rows_where mangos3 spell_proc_event "SpellFamilyName = 9 AND SpellFamilyMaskA0 = 524288 AND procFlags = 0 AND ((entry = 20784 AND procEx = 0 AND CustomChance = 100) OR (entry = 61680 AND procEx = 2) OR (entry = 53514 AND procEx = 0) OR (entry = 53515 AND SpellFamilyMaskA1 = 524288))" 4
    check_rows_where mangos3 spell_proc_event "entry = 34666 AND SpellFamilyName = 0 AND procEx = 2 AND CustomChance = 100" 1
    check_rows_where mangos3 spell_proc_event "SpellFamilyName = 8 AND ((entry = 56800 AND SpellFamilyMaskA0 = 4 AND procEx = 2) OR (entry = 70803 AND SpellFamilyMaskA0 = 3801088 AND SpellFamilyMaskB0 = 8 AND procEx = 16387) OR (entry = 70805 AND SpellFamilyMaskB1 = 131072 AND procFlags = 16384 AND procEx = 524288) OR (entry = 56821 AND procEx = 3) OR (entry = 23582 AND CustomChance = 100))" 5
    check_rows_where mangos3 spell_proc_event "entry = 74001 AND procFlags = 0 AND procEx = 0 AND Cooldown = 1000" 1
    check_rows_where mangos3 spell_proc_event "entry = 32748" 0
    check_rows_where mangos3 spell_proc_event "SpellFamilyName = 8 AND ((entry = 14171 AND SpellFamilyMaskA0 = 131072 AND procFlags = 16 AND CustomChance = 100) OR (entry = 14179 AND SpellFamilyMaskA0 = 4063232 AND SpellFamilyMaskB0 = 134217737 AND procFlags = 16656 AND CustomChance = 100) OR (entry = 51632 AND SpellFamilyMaskA0 = 1792 AND procFlags = 0))" 3
    check_rows_where mangos3 spell_proc_event "entry = 51698 AND procEx = 2 AND Cooldown = 0" 1
    check_rows_where mangos3 spell_proc_event "entry IN (14172, 58422, 58423, 91023, 51700, 51701)" 0
    check_rows_where mangos3 spell_proc_event "SpellFamilyName = 8 AND ((entry = 14156 AND SpellFamilyMaskA0 = 3801088 AND SpellFamilyMaskB0 = 8 AND procEx = 0) OR (entry = 14186 AND SpellFamilyMaskA0 = 33554958 AND SpellFamilyMaskB0 = 268435462 AND procEx = 2))" 2
    check_rows_where mangos3 spell_bonus_data "entry = 79136 AND direct_bonus = 0 AND ROUND(ap_bonus, 3) = 0.176 AND ap_dot_bonus = 0" 1
    check_rows_where mangos3 spell_proc_event "entry IN (31124, 31126)" 0
    check_rows_where mangos3 spell_proc_event "(entry = 53256 AND SpellFamilyName = 9 AND SpellFamilyMaskA0 = 2048 AND SpellFamilyMaskB0 = 0 AND procEx = 0) OR (entry = 53397 AND SchoolMask = 0 AND SpellFamilyMaskA0 = 524288 AND procEx = 2) OR (entry = 82898 AND SchoolMask = 127 AND SpellFamilyName = 0 AND procEx = 16387 AND Cooldown = 2000)" 3
    check_rows_where mangos3 spell_proc_event "entry IN (19572, 57870)" 0
    check_rows_where mangos3 spell_pet_auras "spell = 57870 AND effectId = 0 AND pet = 0 AND aura = 57894" 1
    check_rows_where mangos3 spell_threat "entry = 24394" 0
    check_rows_where mangos3 spell_proc_event "SpellFamilyName = 9 AND ((entry = 56342 AND SpellFamilyMaskA0 = 24 AND procFlags = 2097152 AND procEx = 524291 AND CustomChance = 0) OR (entry = 56333 AND SpellFamilyMaskA0 = 4 AND SpellFamilyMaskB0 = 134217728 AND SpellFamilyMaskC0 = 131072 AND procFlags = 262144 AND CustomChance = 100))" 2
    check_rows_where mangos3 spell_proc_event "procEx = 524288 AND ((entry = 34497 AND SpellFamilyMaskA0 = 2048 AND SpellFamilyMaskB0 = 2281701376) OR (entry = 19184 AND SpellFamilyMaskA0 = 16 AND SpellFamilyMaskB0 = 8192))" 2
    check_rows_where mangos3 spell_bonus_data "entry IN (88453, 88466) AND ROUND(ap_dot_bonus, 2) = 0.08" 2
    check_rows_where mangos3 spell_proc_event "entry IN (53234, 34950)" 0
    check_rows_where mangos3 spell_bonus_data "(entry = 30213 AND ROUND(ap_bonus, 3) = 0.264) OR (entry = 89753 AND ROUND(ap_bonus, 3) = 0.231)" 2
    check_rows_where mangos3 creature_template "Entry = 46157 AND AIName = 'HandOfGuldanAI'" 1
    check_rows_where mangos3 npc_spellclick_spells "npc_entry = 46157" 0
    check_rows_where mangos3 spell_proc_event "entry = 17793 AND SpellFamilyName = 5 AND SpellFamilyMaskA0 = 1 AND SpellFamilyMaskB0 = 64 AND SpellFamilyMaskB1 = 64 AND SpellFamilyMaskB2 = 64 AND procEx = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 30293 AND SpellFamilyMaskA0 = 128 AND SpellFamilyMaskA1 = 0 AND SpellFamilyMaskA2 = 0 AND SpellFamilyMaskB0 = 131200 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 54278 AND SchoolMask = 0 AND SpellFamilyName = 5 AND SpellFamilyMaskA0 = 4096 AND procEx = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 30299 AND SchoolMask = 126 AND procFlags = 664232 AND procEx = 16387 AND CustomChance = 50" 1
    check_rows_where mangos3 spell_proc_event "entry = 30301" 0
    check_rows_where mangos3 spell_proc_event "entry = 17767 AND SpellFamilyMaskA0 = 33554432 AND procFlags = 524288 AND procEx = 262144 AND CustomChance = 100" 1
    check_rows_where mangos3 spell_proc_event "(entry = 18119 AND SpellFamilyMaskB0 = 128 AND procFlags = 65536) OR (entry = 47283 AND procFlags = 65536 AND procEx = 524288 AND CustomChance = 100) OR (entry = 91986 AND SpellFamilyMaskB0 = 128 AND procFlags = 0)" 3
    check_rows_where mangos3 spell_proc_event "(entry = 85113 AND SpellFamilyMaskA0 = 32 AND SpellFamilyMaskB0 = 8388608 AND CustomChance = 100) OR (entry = 85466 AND SchoolMask = 127 AND SpellFamilyName = 0)" 2
    check_rows_where mangos3 spell_proc_event "entry IN (17941, 34936) AND procFlags = 65536 AND procEx = 524288 AND CustomChance = 100" 2
    check_rows_where mangos3 creature_template "Entry = 33248 AND UnitFlags2 = 34" 1
    check_rows_where mangos3 creature_template "Entry = 50675 AND Expansion = 3 AND DamageMultiplier BETWEEN 0.59 AND 0.61" 1
    check_rows_where mangos3 creature_template "Entry IN (19833, 19921) AND Expansion = 3" 2
    check_rows_where mangos3 spell_proc_event "entry = 47516 AND SpellFamilyName = 6 AND SpellFamilyMaskA0 = 7168 AND SpellFamilyMaskB0 = 65536 AND SpellFamilyMaskC0 = 0" 1
    check_rows_where mangos3 creature_template_spells "(entry = 47069 AND spell1 = 87717) OR (entry = 3527 AND spell2 = 8185) OR (entry = 3579 AND spell2 = 55328) OR (entry = 5925 AND spell2 = 89523)" 4
    check_rows_where mangos3 creature_template_spells "entry = 15430" 0
    check_rows_where mangos3 creature_template_spells "(entry IN (2523, 5929, 5950) AND spell2 = 77747) OR (entry = 15439 AND spell1 = 0 AND spell2 = 77747) OR (entry = 2630 AND spell1 = 6474 AND spell2 = 64695)" 5
    check_rows_where mangos3 creature_template "(Entry = 15438 AND AIName = 'FireElementalAI' AND Expansion = 3) OR (Entry = 15352 AND AIName = 'EarthElementalAI' AND Expansion = 3) OR (Entry = 29264 AND AIName = 'SpiritWolfAI')" 3
    check_rows_where mangos3 spell_proc_event "entry = 89523 AND SchoolMask = 127 AND SpellFamilyName = 0 AND procFlags = 0 AND procEx = 2048" 1
    check_rows_where mangos3 spell_proc_event "entry = 16246" 0
    check_rows_where mangos3 spell_proc_event "entry = 51483" 0
    check_rows_where mangos3 spell_proc_event "entry IN (30823, 63373)" 0
    check_rows_where mangos3 spell_proc_event "entry IN (51528, 51529, 51530) AND SchoolMask = 127 AND SpellFamilyName = 0 AND procFlags = 0 AND procEx = 16387 AND ppmRate = CASE entry WHEN 51528 THEN 3 WHEN 51529 THEN 6 ELSE 10 END" 3
    check_rows_where mangos3 spell_proc_event "entry = 16180 AND SpellFamilyName = 11 AND SpellFamilyMaskA0 = 448 AND SpellFamilyMaskC0 = 327696 AND procEx = 2" 1
    check_rows_where mangos3 spell_proc_event "entry = 16176 AND SpellFamilyMaskA0 = 131520 AND SpellFamilyMaskA1 = 448 AND SpellFamilyMaskB0 = 524288 AND SpellFamilyMaskC0 = 8716368 AND SpellFamilyMaskC1 = 8716304 AND procEx = 3" 1
    check_rows_where mangos3 spell_proc_event "(entry = 51556 AND SpellFamilyMaskA0 = 192 AND SpellFamilyMaskC0 = 327696 AND procEx = 2) OR (entry = 82984 AND SpellFamilyName = 11 AND SpellFamilyMaskA0 = 1 AND SpellFamilyMaskC0 = 0 AND procFlags = 0) OR (entry = 52007 AND CustomChance = 100)" 3
    check_rows_where mangos3 creature_template_spells "entry = 53006 AND spell1 = 98007 AND spell2 = 98017" 1
    check_rows_where mangos3 spell_proc_event "entry = 58357" 0
    check_rows_where mangos3 spell_proc_event "entry = 56636 AND Cooldown = 5000" 1
    check_rows_where mangos3 spell_proc_event "entry IN (12322, 46867, 84583) AND SchoolMask = 0 AND SpellFamilyName = 4 AND SpellFamilyMaskA0 = 33554432 AND ((entry = 12322 AND SpellFamilyMaskB0 = 1536 AND procEx = 0 AND ppmRate = 0) OR (entry = 46867 AND SpellFamilyMaskB0 = 0 AND procEx = 2) OR (entry = 84583 AND SpellFamilyMaskB0 = 0 AND procEx = 0))" 3
    check_rows_where mangos3 spell_proc_event "entry = 50685 AND SpellFamilyName = 4 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 64 AND procEx = 2" 1
    check_rows_where mangos3 spell_proc_event "entry IN (52437, 64976, 58372, 56611, 84587, 84588, 85741, 85742, 50686, 50687)" 0
    check_rows_where mangos3 spell_proc_event "entry IN (16487, 16489, 16492)" 0
    check_rows_where mangos3 spell_proc_event "entry IN (12317, 13045, 13046)" 0
    check_rows_where mangos3 spell_proc_event "entry = 61216 AND SchoolMask = 0 AND SpellFamilyName = 4 AND SpellFamilyMaskA0 = 8 AND procFlags = 0 AND procEx = 4096" 1
    check_rows_where mangos3 spell_proc_event "entry = 61221" 0
    check_rows_where mangos3 spell_proc_event "entry IN (12966, 12967, 12968) AND SchoolMask = 0 AND SpellFamilyName = 0 AND procFlags = 0 AND procEx = 65536 AND ppmRate = 0 AND CustomChance = 0" 3
    check_rows_where mangos3 spell_proc_event "entry = 46913 AND SpellFamilyName = 4 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskB0 = 1024 AND SpellFamilyMaskB1 = 0 AND SpellFamilyMaskB2 = 0 AND procEx = 0" 1
    check_rows_where mangos3 spell_proc_event "entry IN (46914, 46915, 46916, 12950, 81914)" 0
    check_rows_where mangos3 spell_proc_event "entry = 12329 AND SpellFamilyName = 4 AND SpellFamilyMaskA0 = 4194304 AND SpellFamilyMaskB0 = 4" 1
    check_rows_where mangos3 spell_proc_event "entry = 46910 AND ppmRate = 5.5 AND procFlags = 0 AND procEx = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 81913 AND SchoolMask = 127 AND SpellFamilyName = 0 AND procFlags = 664232 AND Cooldown = 120000" 1
    check_rows_where mangos3 spell_proc_event "entry = 12298 AND SchoolMask = 127 AND procEx = 64" 1
    check_rows_where mangos3 spell_proc_event "entry = 29598 AND SpellFamilyName = 4 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA2 = 4096 AND procFlags = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 84604 AND SpellFamilyName = 0 AND SpellFamilyMaskA0 = 0 AND procEx = 32" 1
    check_rows_where mangos3 spell_proc_event "entry = 46945 AND SpellFamilyName = 4 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskB0 = 65536 AND procFlags = 16384" 1
    check_rows_where mangos3 spell_proc_event "entry = 80979 AND SpellFamilyName = 4 AND SpellFamilyMaskA0 = 0 AND SpellFamilyMaskA1 = 128 AND procEx = 0" 1
    check_rows_where mangos3 spell_proc_event "entry = 29144 AND SpellFamilyName = 0 AND procFlags = 0 AND procEx = 115" 1
    check_rows_where mangos3 spell_proc_event "entry IN (57499, 12724, 12725, 84607, 84608, 84621, 46949, 80980)" 0
    check_rows_where mangos3 spell_threat "entry = 20243" 0
    check_rows_where mangos3 spell_proc_event "entry = 12311 AND SpellFamilyName = 4 AND SpellFamilyMaskA0 = 8 AND SpellFamilyMaskB0 = 1" 1
    check_rows_where mangos3 spell_proc_event "Cooldown > 0 AND Cooldown < 1000" 0
    check_rows_where mangos3 spell_proc_event "(entry = 52127 AND Cooldown = 3500) OR (entry = 11213 AND Cooldown = 15000) OR (entry = 30881 AND Cooldown = 30000)" 3
    check_rows_where mangos3 creature_template_spells "entry = 2523 AND spell1 = 3606" 1
    check_rows_where mangos3 item_sparse "entry = 71953 AND name = 'Fallen Adventurer''s Journal'" 1
    check_rows_where mangos3 creature_template "Entry = 6 AND CreatureType = 7 AND Family = 0" 1
    check_rows_where mangos3 creature_template "IconName = 'Directions'" 208
    check_rows_where mangos3 npc_text "ID = 562 AND em0_0_delay = 0 AND em0_0 = 1" 1
    check_rows_where mangos3 npc_text "ID IN (14606, 15258, 16242, 17703, 17705)" 5
    check_rows_where mangos3 gameobject_template "entry = 181247 AND type = 5" 1
    check_rows_where mangos3 gameobject_template "entry = 187559 AND data0 = 1964" 1
    check_rows_where mangos3 creature_template "Entry IN (46180, 46181, 47581, 47582, 47584, 47586, 47587, 47588, 47589) AND NpcFlags = 1 AND SubName IS NULL" 9
    check_rows_where mangos3 item_enchantment_template "entry BETWEEN -465 AND -456" 42
    check_rows_where mangos3 item_enchantment_template "entry = -457 AND ench BETWEEN 260 AND 264" 5
    check_rows_where mangos3 skill_discovery_template "spellId = 57013" 0
    check_rows_where mangos3 gameobject_template "entry = 181285 AND data3 = 28720" 1
    check_rows_where mangos3 instance_template "(map = 409 AND parent = 230) OR (map = 469 AND parent = 229)" 2
    check_rows_where mangos3 quest_template "entry = 9082 AND RequestItemsText = 'How do you expect me to get anything done without the items I requested?'" 1
    check_rows_where mangos3 quest_template "entry = 29304 AND RewMoneyMaxLevel = 165400" 1
    check_rows_where mangos3 page_text "entry = 3498 AND text LIKE 'BUR - An aggressively passionate mating call.%'" 1
    check_rows_where mangos3 points_of_interest "entry = 183 AND ROUND(x) = 1739 AND ROUND(y) = -4281" 1
    check_rows_where mangos3 reputation_spillover_template "faction = 72 AND rank_1 = 4" 1
    check_rows_where mangos3 player_xp_for_level "lvl = 70 AND xp_for_next_level = 813000" 1
    check_rows_where mangos3 creature_model_info "modelid = 2286 AND gender = 1" 1
    check_rows_where mangos3 npc_vendor "entry IN (54654, 54659, 54662) AND item IN (70217, 70220) AND ExtendedCost = 3549" 6
    check_rows_where mangos3 quest_template "entry = 6983 AND ReqCreatureOrGOId1 = 0 AND ReqCreatureOrGOId2 = 15664" 1
    check_rows_where mangos3 npc_trainer "spell = 750 AND spellcost = 0" 0
    check_rows_where mangos3 quest_template "QuestFlags > 16777215" 846
    check_rows_where mangos3 quest_template "MinimapTargetMark <> 0" 393
    check_rows_where mangos3 gossip_menu_option "menu_id = 435 AND id = 16 AND option_text = '|cFF0008E8NEW|r: Reforging'" 1
    check_rows_where mangos3 creature_template "CreatureTypeFlags2 <> 0" 36
    check_rows_where mangos3 creature_template "Entry = 10608 AND FemaleName = 'Scarlet Priestess'" 1
    check_rows_where mangos3 npc_trainer "reqability1 <> 0" 3714
    check_rows_where mangos3 npc_trainer "spell = 40120 AND reqability1 = 34091 AND reqability2 = 33943" 36
    check_rows_where mangos3 npc_trainer "spell = 97462" 57
    check_rows_where mangos3 npc_trainer "spell = 8895 AND reqability1 = 20222" 36
    check_rows_where mangos3 npc_trainer "entry = 328 AND spell IN (587, 5504, 42956)" 0
    check_rows_where mangos3 npc_trainer "entry = 1231 AND spell IN (3127, 3044)" 0
    check_rows_where mangos3 creature_template "Entry = 44125 AND GossipMenuId = 11794" 1
    check_rows_where mangos3 gossip_menu_option "menu_id = 12677 AND option_id = 8 AND npc_option_npcflag = 65536" 1
    check_rows_where mangos3 gossip_menu_option "menu_id = 5102 AND id = 0 AND action_menu_id = 5764 AND npc_option_npcflag = 1" 1
    check_rows_where mangos3 gossip_menu_option "action_trainer_id <> 0" 38
    check_rows_where mangos3 npc_trainer_template "entry = 122" 141
    check_rows_where mangos3 creature_template "Entry = 45286 AND GossipMenuId = 12180 AND TrainerType = 2" 1
    check_rows_where mangos3 npc_trainer "spell = 53042" 0
    check_rows_where mangos3 npc_trainer "entry = 11146" 245
    check_rows_where mangos3 npc_trainer "entry = 913 AND spell = 674" 0
    check_rows_where mangos3 creature_template "Expansion >= 0" 40572
    check_rows_where mangos3 creature_template_classlevelstats "Level BETWEEN 1 AND 90" 360
    check_rows_where mangos3 quest_relations "actor = 0 AND entry = 7875 AND role = 1 AND quest IN (25363, 25364, 25366, 25367, 25369)" 5
    check_rows_where mangos3 quest_relations "actor = 0 AND quest IN (495, 10985, 11595, 24912, 26951, 27984)" 12
    check_rows_where mangos3 npc_trainer "entry = 38243" 3
    check_rows_where mangos3 npc_trainer "(entry = 911 AND spell IN (772, 3127, 6343, 6673)) OR (entry = 3061 AND spell = 1978) OR (entry IN (987, 3033) AND spell IN (60192, 40123))" 0
fi
check_rows_where mangos3 areatrigger_teleport "id IN (2547, 2548, 2549) AND target_map = 0 AND ROUND(target_position_x) = 1399 AND ROUND(target_position_y) = -2575" 3

if [ $failures -gt 0 ]; then
    echo "$failures check(s) failed"
    exit 1
fi
echo "all checks passed"
