package com.lscardinali.azerothdroid.realm

/**
 * mod-autobalance: scales dungeons and raids to the players inside. Compiled in, off by default;
 * rendered over AutoBalance.conf.dist.
 */
data class AutoBalanceConfig(
    val enabled: Boolean = false,
    /** Instances scale as if at least this many players were inside. */
    val minPlayers: Int = 1,
    val minPlayersRaid: Int = 1,
    /** Added to the player count, so instances play harder than the group's size. */
    val difficultyOffset: Int = 0,
    /** Multiplies creature stats everywhere the module scales them. */
    val statModifier: Float = 1f,
    /** Brings creatures to the level of the highest player inside. */
    val levelScaling: Boolean = true,
    val announcePlayerChanges: Boolean = true,
) {
    fun overrides(): Map<String, String> = buildMap {
        put(ENABLE, flag(enabled))
        put(MIN_PLAYERS, minPlayers.toString())
        put(MIN_PLAYERS_HEROIC, minPlayers.toString())
        put(MIN_PLAYERS_RAID, minPlayersRaid.toString())
        put(MIN_PLAYERS_RAID_HEROIC, minPlayersRaid.toString())
        put(DIFFICULTY_OFFSET, difficultyOffset.toString())
        STAT_MODIFIER_KEYS.forEach { put(it, statModifier.toString()) }
        put(LEVEL_SCALING, flag(levelScaling))
        put(PLAYER_CHANGE_NOTIFY, flag(announcePlayerChanges))
    }

    fun errors(): List<String> = buildList {
        if (minPlayers !in PLAYERS_RANGE) add("$MIN_PLAYERS must be 1-${PLAYERS_RANGE.last}")
        if (minPlayersRaid !in PLAYERS_RANGE) add("$MIN_PLAYERS_RAID must be 1-${PLAYERS_RANGE.last}")
        if (difficultyOffset !in OFFSET_RANGE) add("$DIFFICULTY_OFFSET must be 0-${OFFSET_RANGE.last}")
        if (statModifier.isNaN() || statModifier !in STAT_RANGE) {
            add("${STAT_MODIFIER_KEYS.first()} must be ${STAT_RANGE.start}-${STAT_RANGE.endInclusive}")
        }
    }

    companion object {
        const val ENABLE = "AutoBalance.Enable.Global"
        const val MIN_PLAYERS = "AutoBalance.MinPlayers"
        const val MIN_PLAYERS_HEROIC = "AutoBalance.MinPlayers.Heroic"
        const val MIN_PLAYERS_RAID = "AutoBalance.MinPlayers.Raid"
        const val MIN_PLAYERS_RAID_HEROIC = "AutoBalance.MinPlayers.RaidHeroic"
        const val DIFFICULTY_OFFSET = "AutoBalance.playerCountDifficultyOffset"
        val STAT_MODIFIER_KEYS = listOf(
            "AutoBalance.StatModifier.Global",
            "AutoBalance.StatModifierHeroic.Global",
            "AutoBalance.StatModifierRaid.Global",
            "AutoBalance.StatModifierRaidHeroic.Global",
        )
        const val LEVEL_SCALING = "AutoBalance.LevelScaling"
        const val PLAYER_CHANGE_NOTIFY = "AutoBalance.PlayerChangeNotify"

        val PLAYERS_RANGE = 1..40
        val OFFSET_RANGE = 0..39
        val STAT_RANGE = 0.1f..10f

        val DEFAULT = AutoBalanceConfig()
    }
}

/**
 * mod-individual-progression: each character moves through Vanilla, TBC and WotLK content in
 * order. Compiled in, off by default; rendered over individualProgression.conf.dist.
 *
 * The module's SQL rewrites the world database, so [DataPack.setOptionalSql] holds it back until
 * the module is first enabled. Turning the module off later stops its rules but not those changes.
 */
data class IndividualProgressionConfig(
    val enabled: Boolean = false,
    /** Highest stage players can reach, 0 for none. */
    val progressionLimit: Int = 0,
    /** Stage new characters begin at. */
    val startingProgression: Int = 0,
    /** Player damage in Vanilla and TBC content, so they feel as they did: 0.5-0.6 is the module's suggestion. */
    val vanillaPower: Float = 1f,
    val tbcPower: Float = 1f,
    /** The power adjustments apply to bots only, which makes dungeons harder without changing players. */
    val botOnlyAdjustments: Boolean = false,
    /** Groups may only hold players at the same stage. */
    val enforceGroupRules: Boolean = false,
    val disableRandomDungeonFinder: Boolean = false,
    val hideQuestMarkers: Boolean = true,
) {
    fun overrides(): Map<String, String> = buildMap {
        put(ENABLE, flag(enabled))
        put(PROGRESSION_LIMIT, progressionLimit.toString())
        put(STARTING_PROGRESSION, startingProgression.toString())
        put(VANILLA_POWER, vanillaPower.toString())
        put(TBC_POWER, tbcPower.toString())
        put(BOT_ONLY_ADJUSTMENTS, flag(botOnlyAdjustments))
        put(ENFORCE_GROUP_RULES, flag(enforceGroupRules))
        // The module applies these four at config load, whether it is enabled or not.
        put(DISABLE_RDF, flag(enabled && disableRandomDungeonFinder))
        put(DISABLE_QUEST_MARKERS, flag(enabled && hideQuestMarkers))
        put(SIMPLE_CONFIG_OVERRIDE, flag(enabled))
        put(MAX_MONSTER_SIGHT, flag(enabled))
    }

    fun errors(): List<String> = buildList {
        if (progressionLimit !in LIMIT_RANGE) add("$PROGRESSION_LIMIT must be 0-${LIMIT_RANGE.last}")
        if (startingProgression !in STAGE_RANGE) add("$STARTING_PROGRESSION must be 0-${STAGE_RANGE.last}")
        if (progressionLimit != 0 && startingProgression > progressionLimit) {
            add("$STARTING_PROGRESSION must not exceed $PROGRESSION_LIMIT")
        }
        listOf(VANILLA_POWER to vanillaPower, TBC_POWER to tbcPower).forEach { (key, value) ->
            if (value.isNaN() || value !in POWER_RANGE) add("$key must be ${POWER_RANGE.start}-${POWER_RANGE.endInclusive}")
        }
    }

    companion object {
        const val MODULE = "mod-individual-progression"
        const val ENABLE = "IndividualProgression.Enable"
        const val PROGRESSION_LIMIT = "IndividualProgression.ProgressionLimit"
        const val STARTING_PROGRESSION = "IndividualProgression.StartingProgression"
        const val VANILLA_POWER = "IndividualProgression.VanillaPowerAdjustment"
        const val TBC_POWER = "IndividualProgression.TBCPowerAdjustment"
        const val BOT_ONLY_ADJUSTMENTS = "IndividualProgression.BotOnlyAdjustments"
        const val ENFORCE_GROUP_RULES = "IndividualProgression.EnforceGroupRules"
        const val DISABLE_RDF = "IndividualProgression.DisableRDF"
        const val DISABLE_QUEST_MARKERS = "IndividualProgression.DisableQuestMarkers"
        const val SIMPLE_CONFIG_OVERRIDE = "IndividualProgression.SimpleConfigOverride"
        const val MAX_MONSTER_SIGHT = "IndividualProgression.MaxMonsterSight"

        /** The module's ProgressionState: 18 is the last stage, and a limit of 18 would be no limit. */
        val STAGE_RANGE = 0..18
        val LIMIT_RANGE = 0..17
        val POWER_RANGE = 0.1f..1f

        val DEFAULT = IndividualProgressionConfig()
    }
}

/**
 * mod-transmog: equipment appearance transmogrification and account-wide appearance collection.
 * Compiled in, on by default; rendered over transmog.conf.dist.
 */
data class TransmogConfig(
    val enabled: Boolean = true,
    /** Legion-style account-wide appearance wardrobe unlocked on equip/quest/vendor sell. */
    val useCollectionSystem: Boolean = true,
    /** Allows hiding equipped armor slots via transmog (free by dist default). */
    val allowHiddenTransmog: Boolean = true,
    /** Multiplier for transmog gold cost (0 = free, 1.0 = dist default). */
    val scaledCostModifier: Float = 1.0f,
    /** Enables saving and applying custom transmog outfit sets. */
    val enableSets: Boolean = true,
    /** Allows mixing armor types (e.g. plate to cloth). */
    val allowMixedArmorTypes: Boolean = false,
    /** Allows main-hand and off-hand weapons to transmog interchangeably. */
    val allowMixedWeaponHandedness: Boolean = false,
    /** Allows legendary items to be used as transmog source or target. */
    val allowLegendary: Boolean = false,
    /** Allows common (white) and poor (gray) quality cosmetic items. */
    val allowCommonAndPoor: Boolean = false,
    /** Ignores class restrictions on source appearances. */
    val ignoreReqClass: Boolean = false,
    /** Ignores race and level restrictions on source appearances. */
    val ignoreReqRaceAndLevel: Boolean = false,
) {
    fun overrides(): Map<String, String> = mapOf(
        ENABLE to flag(enabled),
        USE_COLLECTION_SYSTEM to flag(useCollectionSystem),
        ALLOW_HIDDEN to flag(allowHiddenTransmog),
        SCALED_COST_MODIFIER to scaledCostModifier.toString(),
        ENABLE_SETS to flag(enableSets),
        ALLOW_MIXED_ARMOR to flag(allowMixedArmorTypes),
        ALLOW_MIXED_WEAPON_HANDEDNESS to flag(allowMixedWeaponHandedness),
        ALLOW_LEGENDARY to flag(allowLegendary),
        ALLOW_COMMON to flag(allowCommonAndPoor),
        ALLOW_POOR to flag(allowCommonAndPoor),
        IGNORE_REQ_CLASS to flag(ignoreReqClass),
        IGNORE_REQ_RACE to flag(ignoreReqRaceAndLevel),
        IGNORE_REQ_LEVEL to flag(ignoreReqRaceAndLevel),
    )

    fun errors(): List<String> = buildList {
        if (scaledCostModifier.isNaN() || scaledCostModifier !in COST_RANGE) {
            add("$SCALED_COST_MODIFIER must be ${COST_RANGE.start}-${COST_RANGE.endInclusive}")
        }
    }

    companion object {
        const val ENABLE = "Transmogrification.Enable"
        const val USE_COLLECTION_SYSTEM = "Transmogrification.UseCollectionSystem"
        const val ALLOW_HIDDEN = "Transmogrification.AllowHiddenTransmog"
        const val SCALED_COST_MODIFIER = "Transmogrification.ScaledCostModifier"
        const val ENABLE_SETS = "Transmogrification.EnableSets"
        const val ALLOW_MIXED_ARMOR = "Transmogrification.AllowMixedArmorTypes"
        const val ALLOW_MIXED_WEAPON_HANDEDNESS = "Transmogrification.AllowMixedWeaponHandedness"
        const val ALLOW_LEGENDARY = "Transmogrification.AllowLegendary"
        const val ALLOW_COMMON = "Transmogrification.AllowCommon"
        const val ALLOW_POOR = "Transmogrification.AllowPoor"
        const val IGNORE_REQ_CLASS = "Transmogrification.IgnoreReqClass"
        const val IGNORE_REQ_RACE = "Transmogrification.IgnoreReqRace"
        const val IGNORE_REQ_LEVEL = "Transmogrification.IgnoreReqLevel"

        val COST_RANGE = 0f..10f

        val DEFAULT = TransmogConfig()
    }
}

private fun flag(on: Boolean) = if (on) "1" else "0"
