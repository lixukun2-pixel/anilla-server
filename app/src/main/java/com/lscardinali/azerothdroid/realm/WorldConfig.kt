package com.lscardinali.azerothdroid.realm

/**
 * The gameplay settings of worldserver.conf that players may change, rendered as overrides
 * on top of worldserver.conf.dist. Infrastructure keys (paths, ports, database, SOAP,
 * console) stay in [WorldServer] and are never user settings.
 *
 * [DEFAULT] equals the dist values (except mobile-tuned Wintergrasp and instance visibility).
 * Several fields fan out to a family of keys (all item qualities, all skill types, all
 * creature ranks) because nobody tunes those one by one on a phone.
 */
data class WorldConfig(
    // Rates & combat
    val xpKill: Float = 1f,
    val xpQuest: Float = 1f,
    val xpExplore: Float = 1f,
    /** Rest XP growth, in game and offline (inn/city and wilderness alike). */
    val restXp: Float = 1f,
    /** Item drop chance for every quality, poor to artifact, and reference loot. */
    val itemDrop: Float = 1f,
    /** Boss & group loot drop count multiplier (ReferencedAmount & GroupAmount, whole numbers in core). */
    val bossDropAmount: Int = 1,
    val moneyDrop: Float = 1f,
    val honor: Float = 1f,
    val reputation: Float = 1f,
    /** Points per crafting, gathering, weapon and defense skill-up (whole numbers in the core). */
    val skillGain: Int = 1,
    /** Talent points granted per level multiplier. */
    val talentRate: Float = 1f,
    /** Player movement speed multiplier. */
    val moveSpeedPlayer: Float = 1f,
    /** Gear repair cost multiplier (0 = free repairs). */
    val repairCost: Float = 1f,
    /** Global creature HP multiplier (Normal, Elite, Rare, RareElite, WorldBoss). */
    val creatureHp: Float = 1f,
    /** Global creature melee/spell damage multiplier (Normal, Elite, Rare, RareElite, WorldBoss). */
    val creatureDamage: Float = 1f,

    // Character & progression convenience
    val maxPlayerLevel: Int = 80,
    val startPlayerLevel: Int = 1,
    /** Death knights; their starting zone assumes 55. */
    val startHeroicPlayerLevel: Int = 55,
    /** Existing character level required to create a Death Knight (0 = no requirement). */
    val minLevelForHeroicCharacter: Int = 55,
    /** Maximum Death Knight characters allowed per realm on one account. */
    val heroicCharactersPerRealm: Int = 1,
    /** Whole gold; the conf takes copper. */
    val startGold: Int = 0,
    /** Maximum number of primary professions a character can learn (0-11). */
    val maxPrimaryTradeSkill: Int = 2,
    /** Minimum level required to learn Dual Talent Specialization. */
    val minDualSpecLevel: Int = 40,
    /** Resetting talents costs no gold. */
    val noResetTalentsCost: Boolean = false,
    /** Weapon and defense skills automatically max out on login and level-up. */
    val alwaysMaxWeaponSkill: Boolean = false,
    /** All skills automatically max out for character level on login and level-up. */
    val alwaysMaxSkillForLevel: Boolean = false,
    /** 0 show for every new character, 1 once per race, 2 disable for all. */
    val skipCinematics: Int = 0,
    /** New characters start with all world map areas explored. */
    val startMapsExplored: Boolean = false,
    /** New characters know every flight path of both factions. */
    val allFlightPaths: Boolean = false,
    /** 0 off, 1 on, 2 on with a per-flight-master toggle (dist values). */
    val instantFlightPaths: Int = 0,
    /** Gear durability loss percentage on PvE death (0 = no loss). */
    val durabilityLossOnDeath: Int = 10,
    /** Starting level for resurrection sickness (> maxPlayerLevel disables it). */
    val deathSicknessLevel: Int = 11,
    /** Allow non-raid quests to be completed while in a raid group. */
    val questsIgnoreRaid: Boolean = false,

    // Social, economy & cross-faction
    /** 0 PvE (NORMAL), 1 PvP, 6 RP, 8 RP-PvP. */
    val gameType: Int = 0,
    /** Mail item/gold delivery delay in seconds (0 = instant). */
    val mailDeliveryDelay: Int = 3600,
    /** Charter signatures required to found a guild (0 = solo guild creation). */
    val minPetitionSigns: Int = 9,
    /** Auction house sale cut multiplier (0 = no cut). */
    val auctionCut: Float = 1f,
    /** Auction house deposit multiplier (0 = no deposit). */
    val auctionDeposit: Float = 1f,
    /** Allow say/channel chat across Alliance and Horde. */
    val allowTwoSideChat: Boolean = false,
    /** Allow grouping across Alliance and Horde. */
    val allowTwoSideGroup: Boolean = false,
    /** Allow guilds across Alliance and Horde. */
    val allowTwoSideGuild: Boolean = false,
    /** Share one Neutral auction house across both factions. */
    val allowTwoSideAuction: Boolean = false,

    // Instances, battlegrounds & performance
    val instanceIgnoreLevel: Boolean = false,
    /** Lets a small party (or a solo player) enter raids. */
    val instanceIgnoreRaid: Boolean = false,
    /** Maximum distinct instances an account may enter per hour. */
    val accountInstancesPerHour: Int = 5,
    /** Share normal/heroic lockouts in ICC and RS. */
    val instanceSharedNormalHeroicId: Boolean = true,
    /** Hour of the daily instance reset, 0-23. */
    val instanceResetHour: Int = 4,
    /** Cast Deserter debuff on players who leave battlegrounds early. */
    val bgCastDeserter: Boolean = true,
    /** Grant XP for honorable kills in battlegrounds. */
    val bgGiveXpForKills: Boolean = false,
    /**
     * 1 on, 0 battle off but zone still processed, 2 all processing off (dist values). Off by
     * default: bots cannot navigate the battle, and its active objects keep Northrend grids loaded.
     */
    val wintergrasp: Int = 2,
    /** Yards; farther sight keeps more creatures and grids active around players. */
    val visibilityContinents: Int = 100,
    /** Tuned from 170 to 95 yd for mobile 25-man raids to cut cross-wing entity broadcasts & CPU load. */
    val visibilityInstances: Int = 95,
) {
    fun overrides(): Map<String, String> = buildMap {
        put(XP_KILL, rate(xpKill))
        put(XP_PET, rate(xpKill))
        put(XP_QUEST, rate(xpQuest))
        put(XP_QUEST_DF, rate(xpQuest))
        put(XP_EXPLORE, rate(xpExplore))
        REST_XP_KEYS.forEach { put(it, rate(restXp)) }
        ITEM_DROP_KEYS.forEach { put(it, rate(itemDrop)) }
        BOSS_DROP_AMOUNT_KEYS.forEach { put(it, bossDropAmount.toString()) }
        put(MONEY_DROP, rate(moneyDrop))
        put(HONOR, rate(honor))
        put(REPUTATION, rate(reputation))
        SKILL_GAIN_KEYS.forEach { put(it, skillGain.toString()) }
        put(TALENT_RATE, rate(talentRate))
        put(TALENT_PET_RATE, rate(talentRate))
        put(MOVE_SPEED_PLAYER, rate(moveSpeedPlayer))
        put(REPAIR_COST, rate(repairCost))
        CREATURE_HP_KEYS.forEach { put(it, rate(creatureHp)) }
        CREATURE_DAMAGE_KEYS.forEach { put(it, rate(creatureDamage)) }

        put(MAX_PLAYER_LEVEL, maxPlayerLevel.toString())
        put(START_PLAYER_LEVEL, startPlayerLevel.toString())
        put(START_HEROIC_PLAYER_LEVEL, startHeroicPlayerLevel.toString())
        put(MIN_LEVEL_HEROIC_CHAR, minLevelForHeroicCharacter.toString())
        put(HEROIC_CHARS_PER_REALM, heroicCharactersPerRealm.toString())
        val startCopper = startGold.toLong() * COPPER_PER_GOLD
        put(START_PLAYER_MONEY, startCopper.toString())
        put(START_HEROIC_PLAYER_MONEY, if (startGold == 0) DEFAULT_HEROIC_START_COPPER.toString() else startCopper.toString())
        put(MAX_PRIMARY_TRADE_SKILL, maxPrimaryTradeSkill.toString())
        put(MIN_DUAL_SPEC_LEVEL, minDualSpecLevel.toString())
        put(NO_RESET_TALENTS_COST, flag(noResetTalentsCost))
        put(ALWAYS_MAX_WEAPON_SKILL, flag(alwaysMaxWeaponSkill))
        put(ALWAYS_MAX_SKILL_FOR_LEVEL, flag(alwaysMaxSkillForLevel))
        put(SKIP_CINEMATICS, skipCinematics.toString())
        put(START_MAPS_EXPLORED, flag(startMapsExplored))
        put(ALL_FLIGHT_PATHS, flag(allFlightPaths))
        put(INSTANT_FLIGHT_PATHS, instantFlightPaths.toString())
        put(DURABILITY_LOSS_ON_DEATH, durabilityLossOnDeath.toString())
        val spiritResurrectLoss = if (durabilityLossOnDeath == 0) 0 else ((durabilityLossOnDeath * 25) / 10).coerceIn(1, 100)
        put(DURABILITY_LOSS_ON_SPIRIT_RESURRECT, spiritResurrectLoss.toString())
        put(DEATH_SICKNESS_LEVEL, deathSicknessLevel.toString())
        put(QUESTS_IGNORE_RAID, flag(questsIgnoreRaid))

        put(GAME_TYPE, gameType.toString())
        put(MAIL_DELIVERY_DELAY, mailDeliveryDelay.toString())
        put(MIN_PETITION_SIGNS, minPetitionSigns.toString())
        put(AUCTION_CUT, rate(auctionCut))
        put(AUCTION_DEPOSIT, rate(auctionDeposit))
        TWO_SIDE_CHAT_KEYS.forEach { put(it, flag(allowTwoSideChat)) }
        put(TWO_SIDE_GROUP, flag(allowTwoSideGroup))
        put(TWO_SIDE_GUILD, flag(allowTwoSideGuild))
        put(TWO_SIDE_AUCTION, flag(allowTwoSideAuction))

        put(INSTANCE_IGNORE_LEVEL, flag(instanceIgnoreLevel))
        put(INSTANCE_IGNORE_RAID, flag(instanceIgnoreRaid))
        put(ACCOUNT_INSTANCES_PER_HOUR, accountInstancesPerHour.toString())
        put(INSTANCE_SHARED_NORMAL_HEROIC_ID, flag(instanceSharedNormalHeroicId))
        put(INSTANCE_RESET_HOUR, instanceResetHour.toString())
        put(BG_CAST_DESERTER, flag(bgCastDeserter))
        put(BG_GIVE_XP_FOR_KILLS, flag(bgGiveXpForKills))
        put(WINTERGRASP, wintergrasp.toString())
        put(VISIBILITY_CONTINENTS, visibilityContinents.toString())
        put(VISIBILITY_INSTANCES, visibilityInstances.toString())
    }

    /** Out-of-range or contradictory values, named by conf key; empty when valid. */
    fun errors(): List<String> = buildList {
        fun check(key: String, value: Int, range: IntRange) {
            if (value !in range) add("$key must be ${range.first}-${range.last}")
        }
        fun check(key: String, value: Float, range: ClosedFloatingPointRange<Float> = RATE_RANGE) {
            if (value.isNaN() || value !in range) add("$key must be ${range.start}-${range.endInclusive}")
        }
        check(XP_KILL, xpKill)
        check(XP_QUEST, xpQuest)
        check(XP_EXPLORE, xpExplore)
        check(REST_XP_KEYS.first(), restXp)
        check(ITEM_DROP_KEYS.first(), itemDrop)
        check(BOSS_DROP_AMOUNT_KEYS.first(), bossDropAmount, BOSS_DROP_AMOUNT_RANGE)
        check(MONEY_DROP, moneyDrop)
        check(HONOR, honor)
        check(REPUTATION, reputation)
        check(SKILL_GAIN_KEYS.first(), skillGain, SKILL_GAIN_RANGE)
        check(TALENT_RATE, talentRate, TALENT_RATE_RANGE)
        check(MOVE_SPEED_PLAYER, moveSpeedPlayer, MOVE_SPEED_RANGE)
        check(REPAIR_COST, repairCost, COST_RATE_RANGE)
        check(CREATURE_HP_KEYS.first(), creatureHp, CREATURE_STAT_RANGE)
        check(CREATURE_DAMAGE_KEYS.first(), creatureDamage, CREATURE_STAT_RANGE)

        check(MAX_PLAYER_LEVEL, maxPlayerLevel, LEVEL_RANGE)
        check(START_PLAYER_LEVEL, startPlayerLevel, 1..maxPlayerLevel)
        check(START_HEROIC_PLAYER_LEVEL, startHeroicPlayerLevel, 1..maxPlayerLevel)
        check(MIN_LEVEL_HEROIC_CHAR, minLevelForHeroicCharacter, MIN_HEROIC_LEVEL_RANGE)
        check(HEROIC_CHARS_PER_REALM, heroicCharactersPerRealm, HEROIC_CHARS_RANGE)
        check(START_PLAYER_MONEY, startGold, START_GOLD_RANGE)
        check(MAX_PRIMARY_TRADE_SKILL, maxPrimaryTradeSkill, TRADE_SKILL_RANGE)
        check(MIN_DUAL_SPEC_LEVEL, minDualSpecLevel, LEVEL_RANGE)
        check(SKIP_CINEMATICS, skipCinematics, 0..2)
        check(INSTANT_FLIGHT_PATHS, instantFlightPaths, 0..2)
        check(DURABILITY_LOSS_ON_DEATH, durabilityLossOnDeath, PERCENT_RANGE)
        check(DEATH_SICKNESS_LEVEL, deathSicknessLevel, DEATH_SICKNESS_RANGE)

        if (gameType !in GAME_TYPES) add("$GAME_TYPE must be one of ${GAME_TYPES.joinToString(", ")}")
        check(MAIL_DELIVERY_DELAY, mailDeliveryDelay, MAIL_DELAY_RANGE)
        check(MIN_PETITION_SIGNS, minPetitionSigns, PETITION_SIGNS_RANGE)
        check(AUCTION_CUT, auctionCut, COST_RATE_RANGE)
        check(AUCTION_DEPOSIT, auctionDeposit, COST_RATE_RANGE)

        check(ACCOUNT_INSTANCES_PER_HOUR, accountInstancesPerHour, INSTANCES_PER_HOUR_RANGE)
        check(INSTANCE_RESET_HOUR, instanceResetHour, 0..23)
        check(WINTERGRASP, wintergrasp, 0..2)
        check(VISIBILITY_CONTINENTS, visibilityContinents, VISIBILITY_RANGE)
        check(VISIBILITY_INSTANCES, visibilityInstances, VISIBILITY_RANGE)
    }

    companion object {
        const val XP_KILL = "Rate.XP.Kill"
        const val XP_PET = "Rate.XP.Pet"
        const val XP_QUEST = "Rate.XP.Quest"
        const val XP_QUEST_DF = "Rate.XP.Quest.DF"
        const val XP_EXPLORE = "Rate.XP.Explore"
        val REST_XP_KEYS = listOf(
            "Rate.Rest.InGame", "Rate.Rest.Offline.InTavernOrCity", "Rate.Rest.Offline.InWilderness",
        )
        val ITEM_DROP_KEYS = listOf(
            "Rate.Drop.Item.Poor", "Rate.Drop.Item.Normal", "Rate.Drop.Item.Uncommon", "Rate.Drop.Item.Rare",
            "Rate.Drop.Item.Epic", "Rate.Drop.Item.Legendary", "Rate.Drop.Item.Artifact", "Rate.Drop.Item.Referenced",
        )
        val BOSS_DROP_AMOUNT_KEYS = listOf(
            "Rate.Drop.Item.ReferencedAmount",
            "Rate.Drop.Item.GroupAmount",
        )
        const val MONEY_DROP = "Rate.Drop.Money"
        const val HONOR = "Rate.Honor"
        const val REPUTATION = "Rate.Reputation.Gain"
        val SKILL_GAIN_KEYS = listOf(
            "SkillGain.Crafting", "SkillGain.Gathering", "SkillGain.Weapon", "SkillGain.Defense",
        )
        const val TALENT_RATE = "Rate.Talent"
        const val TALENT_PET_RATE = "Rate.Talent.Pet"
        const val MOVE_SPEED_PLAYER = "Rate.MoveSpeed.Player"
        const val REPAIR_COST = "Rate.RepairCost"
        val CREATURE_HP_KEYS = listOf(
            "Rate.Creature.Normal.HP",
            "Rate.Creature.Elite.Elite.HP",
            "Rate.Creature.Elite.RARE.HP",
            "Rate.Creature.Elite.RAREELITE.HP",
            "Rate.Creature.Elite.WORLDBOSS.HP",
        )
        val CREATURE_DAMAGE_KEYS = listOf(
            "Rate.Creature.Normal.Damage",
            "Rate.Creature.Elite.Elite.Damage",
            "Rate.Creature.Elite.RARE.Damage",
            "Rate.Creature.Elite.RAREELITE.Damage",
            "Rate.Creature.Elite.WORLDBOSS.Damage",
            "Rate.Creature.Normal.SpellDamage",
            "Rate.Creature.Elite.Elite.SpellDamage",
            "Rate.Creature.Elite.RARE.SpellDamage",
            "Rate.Creature.Elite.RAREELITE.SpellDamage",
            "Rate.Creature.Elite.WORLDBOSS.SpellDamage",
        )

        const val MAX_PLAYER_LEVEL = "MaxPlayerLevel"
        const val START_PLAYER_LEVEL = "StartPlayerLevel"
        const val START_HEROIC_PLAYER_LEVEL = "StartHeroicPlayerLevel"
        const val MIN_LEVEL_HEROIC_CHAR = "CharacterCreating.MinLevelForHeroicCharacter"
        const val HEROIC_CHARS_PER_REALM = "HeroicCharactersPerRealm"
        const val START_PLAYER_MONEY = "StartPlayerMoney"
        const val START_HEROIC_PLAYER_MONEY = "StartHeroicPlayerMoney"
        const val MAX_PRIMARY_TRADE_SKILL = "MaxPrimaryTradeSkill"
        const val MIN_DUAL_SPEC_LEVEL = "MinDualSpecLevel"
        const val NO_RESET_TALENTS_COST = "NoResetTalentsCost"
        const val ALWAYS_MAX_WEAPON_SKILL = "AlwaysMaxWeaponSkill"
        const val ALWAYS_MAX_SKILL_FOR_LEVEL = "AlwaysMaxSkillForLevel"
        const val SKIP_CINEMATICS = "SkipCinematics"
        const val START_MAPS_EXPLORED = "PlayerStart.MapsExplored"
        const val ALL_FLIGHT_PATHS = "AllFlightPaths"
        const val INSTANT_FLIGHT_PATHS = "InstantFlightPaths"
        const val DURABILITY_LOSS_ON_DEATH = "DurabilityLoss.OnDeath"
        const val DURABILITY_LOSS_ON_SPIRIT_RESURRECT = "DurabilityLoss.OnSpiritResurrect"
        const val DEATH_SICKNESS_LEVEL = "Death.SicknessLevel"
        const val QUESTS_IGNORE_RAID = "Quests.IgnoreRaid"

        const val GAME_TYPE = "GameType"
        const val MAIL_DELIVERY_DELAY = "MailDeliveryDelay"
        const val MIN_PETITION_SIGNS = "MinPetitionSigns"
        const val AUCTION_CUT = "Rate.Auction.Cut"
        const val AUCTION_DEPOSIT = "Rate.Auction.Deposit"
        val TWO_SIDE_CHAT_KEYS = listOf(
            "AllowTwoSide.Interaction.Chat",
            "AllowTwoSide.Interaction.Channel",
        )
        const val TWO_SIDE_GROUP = "AllowTwoSide.Interaction.Group"
        const val TWO_SIDE_GUILD = "AllowTwoSide.Interaction.Guild"
        const val TWO_SIDE_AUCTION = "AllowTwoSide.Interaction.Auction"

        const val INSTANCE_IGNORE_LEVEL = "Instance.IgnoreLevel"
        const val INSTANCE_IGNORE_RAID = "Instance.IgnoreRaid"
        const val ACCOUNT_INSTANCES_PER_HOUR = "AccountInstancesPerHour"
        const val INSTANCE_SHARED_NORMAL_HEROIC_ID = "Instance.SharedNormalHeroicId"
        const val INSTANCE_RESET_HOUR = "Instance.ResetTimeHour"
        const val BG_CAST_DESERTER = "Battleground.CastDeserter"
        const val BG_GIVE_XP_FOR_KILLS = "Battleground.GiveXPForKills"
        const val WINTERGRASP = "Wintergrasp.Enable"
        const val VISIBILITY_CONTINENTS = "Visibility.Distance.Continents"
        const val VISIBILITY_INSTANCES = "Visibility.Distance.Instances"

        /** The dist gives no bounds for rates; 0 (none) to 100x covers every sane server. */
        val RATE_RANGE = 0f..100f
        val BOSS_DROP_AMOUNT_RANGE = 1..10
        val TALENT_RATE_RANGE = 1f..10f
        val MOVE_SPEED_RANGE = 0.5f..5f
        val COST_RATE_RANGE = 0f..10f
        val CREATURE_STAT_RANGE = 0.1f..10f
        /** The dist says 1-255, but the core rejects MaxPlayerLevel above MAX_LEVEL (100). Client data ends at 80. */
        val LEVEL_RANGE = 1..100
        val MIN_HEROIC_LEVEL_RANGE = 0..100
        val HEROIC_CHARS_RANGE = 1..10
        /** Undocumented; 0 would stop skill-ups altogether. */
        val SKILL_GAIN_RANGE = 1..10
        /** The core caps money at MAX_MONEY_AMOUNT, 2^31-2 copper (about 214k gold). */
        val START_GOLD_RANGE = 0..200_000
        val TRADE_SKILL_RANGE = 0..11
        val PERCENT_RANGE = 0..100
        /** MaxPlayerLevel+1 (up to 101) disables resurrection sickness for all characters. */
        val DEATH_SICKNESS_RANGE = 1..101
        val GAME_TYPES = setOf(0, 1, 6, 8)
        val MAIL_DELAY_RANGE = 0..86_400
        val PETITION_SIGNS_RANGE = 0..9
        val INSTANCES_PER_HOUR_RANGE = 1..100
        /** Dist: max 250, min the max aggro radius (45) at the default aggro rate. */
        val VISIBILITY_RANGE = 45..250
        private const val COPPER_PER_GOLD = 10_000
        private const val DEFAULT_HEROIC_START_COPPER = 2_000

        val DEFAULT = WorldConfig()

        /** "2" rather than "2.0", so default values read like the dist. */
        private fun rate(value: Float) =
            if (value % 1f == 0f) value.toLong().toString() else value.toString()

        private fun flag(on: Boolean) = if (on) "1" else "0"
    }
}
