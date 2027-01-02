package com.lscardinali.azerothdroid.realm

import androidx.datastore.preferences.core.mutablePreferencesOf
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Assume.assumeTrue
import org.junit.Test
import java.io.File

class RealmSettingsTest {

    /** Staged by tools/; set AZEROTHDROID_DIST_DIR when testing from a checkout without native/out. */
    private val distDir = File(System.getenv("AZEROTHDROID_DIST_DIR") ?: "../native/out/assets/worldserver")

    private fun dist(name: String): String {
        val file = File(distDir, name)
        assumeTrue("$file not staged", file.exists())
        return file.readText()
    }

    private fun distValue(conf: String, key: String): String =
        Regex("""^${Regex.escape(key)}\s*=\s*(.*)$""", RegexOption.MULTILINE).find(conf)!!.groupValues[1].trim()

    private val changed = RealmSettings(
        world = WorldConfig(
            xpKill = 3f, xpQuest = 2.5f, restXp = 4f, itemDrop = 2f, bossDropAmount = 3, skillGain = 2,
            talentRate = 2f, moveSpeedPlayer = 1.5f, repairCost = 0f, creatureHp = 0.8f, creatureDamage = 0.75f,
            maxPlayerLevel = 70, startPlayerLevel = 10, startHeroicPlayerLevel = 60,
            minLevelForHeroicCharacter = 0, heroicCharactersPerRealm = 5, startGold = 5,
            maxPrimaryTradeSkill = 11, minDualSpecLevel = 20, noResetTalentsCost = true,
            alwaysMaxWeaponSkill = true, alwaysMaxSkillForLevel = true, skipCinematics = 2,
            startMapsExplored = true, allFlightPaths = true, instantFlightPaths = 2,
            durabilityLossOnDeath = 0, deathSicknessLevel = 81, questsIgnoreRaid = true,
            gameType = 1, mailDeliveryDelay = 0, minPetitionSigns = 0, auctionCut = 0f, auctionDeposit = 0f,
            allowTwoSideChat = true, allowTwoSideGroup = true, allowTwoSideGuild = true, allowTwoSideAuction = true,
            instanceIgnoreLevel = true, instanceIgnoreRaid = true, accountInstancesPerHour = 20,
            instanceSharedNormalHeroicId = false, instanceResetHour = 6,
            bgCastDeserter = false, bgGiveXpForKills = true,
            wintergrasp = 0, visibilityContinents = 60, visibilityInstances = 80,
        ),
        bots = PlayerbotsConfig.MODEST.copy(
            randomBotsEnabled = true, minRandomBots = 20, maxRandomBots = 40, maxLevel = 70,
            maps = setOf(0, 1), joinLfg = true, summonWhenGroup = false,
        ),
        autoBalance = AutoBalanceConfig(enabled = true, minPlayers = 3, difficultyOffset = 2, statModifier = 1.5f, levelScaling = false),
        progression = IndividualProgressionConfig(
            enabled = true, progressionLimit = 13, startingProgression = 8, vanillaPower = 0.6f,
            botOnlyAdjustments = true, hideQuestMarkers = false,
        ),
        llmChatter = LlmChatterConfig(
            enabled = true,
            provider = "openai_compatible",
            baseUrl = "https://open.bigmodel.cn/api/paas/v4",
            apiKey = "test-secret-key",
            model = "glm-4-flash",
            language = "GB",
            chatterMode = "roleplay",
            activityLevel = "lively",
            groupChatter = false,
            raidChatter = false,
            proximityChatter = false,
            generalChannel = false,
            guildChatter = false,
            bgChatter = true,
            memoryAndBackstory = false,
            lettersAndRumors = true,
        ),
        ahBot = AhBotConfig(
            enabled = false,
            tier = AhBotConfig.TIER_MEGA,
            activeFactionOnly = false,
            pauseWhenIdle = false,
            deferInInstance = false,
            staplesResident = false,
            listPriceMinMult = 0.85f,
            listPriceMaxMult = 1.45f,
            buyerEnabled = false,
            instantGoldMail = false,
            minWaitSec = 60,
            instantBuyMaxRatio = 0.80f,
            normalBuyMaxRatio = 1.10f,
            overpriceMaxRatio = 1.50f,
            allowBidOnlyBuy = false,
            buyPoorQuality = true,
        ),
        transmog = TransmogConfig(
            enabled = false,
            useCollectionSystem = false,
            allowHiddenTransmog = false,
            scaledCostModifier = 0f,
            enableSets = false,
            allowMixedArmorTypes = true,
            allowMixedWeaponHandedness = true,
            allowLegendary = true,
            allowCommonAndPoor = true,
            ignoreReqClass = true,
            ignoreReqRaceAndLevel = true,
        ),
    )

    @Test
    fun everyKeyExistsInTheDist() {
        // applyOverrides fails on unknown keys, which is what catches typos at realm start.
        AuthServer.applyOverrides(dist("worldserver.conf.dist"), changed.world.overrides())
        // Except level brackets past the dist's nine, which WorldServer appends instead.
        val beyondDist = Regex("""\.Range(\d+)\.""")
        val bots = changed.bots.overrides().filterKeys { key ->
            beyondDist.find(key)?.groupValues?.get(1)?.toInt()?.let { it <= 9 } ?: true
        }
        AuthServer.applyOverrides(dist("playerbots.conf.dist"), bots)
        AuthServer.applyOverrides(dist("AutoBalance.conf.dist"), changed.autoBalance.overrides())
        AuthServer.applyOverrides(dist("individualProgression.conf.dist"), changed.progression.overrides())
        AuthServer.applyOverrides(dist("transmog.conf.dist"), changed.transmog.overrides())
        val llmDist = dist("mod_llm_chatter.conf.dist")
        LlmChatterConfig.PROVIDERS.forEach { provider ->
            LlmChatterConfig.ACTIVITY_LEVELS.forEach { activity ->
                val overrides = changed.llmChatter.copy(provider = provider, activityLevel = activity).overrides()
                val rendered = AuthServer.applyOverrides(
                    llmDist,
                    overrides,
                    quoteValues = false,
                )
                // mod-llm-chatter's Python parse_config() reads unquoted values directly.
                assertTrue(rendered.contains("LLMChatter.Provider = $provider"))
                // mod-llm-chatter parses Bridge.PollIntervalSeconds with int().
                assertTrue(overrides.getValue(LlmChatterConfig.BRIDGE_POLL).toInt() >= 1)
                assertTrue(overrides.getValue(LlmChatterConfig.BRIDGE_ACTIVE_POLL).toFloat() > 0f)
            }
        }
    }

    @Test
    fun modulesStayOutOfTheWayUntilEnabled() {
        val autoBalance = AutoBalanceConfig.DEFAULT.overrides()
        assertEquals("0", autoBalance[AutoBalanceConfig.ENABLE])
        val progression = IndividualProgressionConfig.DEFAULT.overrides()
        // These apply at config load even with the module off; each would change the normal game.
        listOf(
            IndividualProgressionConfig.ENABLE, IndividualProgressionConfig.DISABLE_RDF,
            IndividualProgressionConfig.DISABLE_QUEST_MARKERS, IndividualProgressionConfig.SIMPLE_CONFIG_OVERRIDE,
            IndividualProgressionConfig.MAX_MONSTER_SIGHT,
        ).forEach { assertEquals(it, "0", progression[it]) }
        assertEquals("1", changed.progression.copy(hideQuestMarkers = true).overrides()[IndividualProgressionConfig.DISABLE_QUEST_MARKERS])
        val llm = LlmChatterConfig.DEFAULT.overrides()
        assertEquals("0", llm[LlmChatterConfig.ENABLE])
        assertEquals("normal", llm[LlmChatterConfig.CHATTER_MODE])
        assertEquals("CN", llm[LlmChatterConfig.LANGUAGE])
        assertEquals("1", llm[LlmChatterConfig.GROUP_ENABLE])
        assertEquals("1", llm[LlmChatterConfig.RAID_ENABLE])
        assertEquals("1", llm[LlmChatterConfig.PROXIMITY_ENABLE])
        assertEquals("1", llm[LlmChatterConfig.GENERAL_ENABLE])
        assertEquals("1", llm[LlmChatterConfig.GUILD_ENABLE])
        assertEquals("0", llm[LlmChatterConfig.BG_ENABLE])
        assertEquals("1", llm[LlmChatterConfig.MEMORY_ENABLE])
        assertEquals("0", llm[LlmChatterConfig.LETTERS_ENABLE])
        assertEquals("0", llm[LlmChatterConfig.GROUP_PLAYER_MSG_COOLDOWN])
        assertEquals("1", llm[LlmChatterConfig.BRIDGE_POLL])
        assertEquals("0.15", llm[LlmChatterConfig.BRIDGE_ACTIVE_POLL])
        assertEquals("28", llm[LlmChatterConfig.EMOTE_CHANCE])
    }

    @Test
    fun moduleDefaultsOtherwiseMatchTheDist() {
        val tuned = setOf(
            AutoBalanceConfig.ENABLE, IndividualProgressionConfig.ENABLE, IndividualProgressionConfig.DISABLE_QUEST_MARKERS,
            IndividualProgressionConfig.SIMPLE_CONFIG_OVERRIDE, IndividualProgressionConfig.MAX_MONSTER_SIGHT,
        )
        val autoBalance = dist("AutoBalance.conf.dist")
        AutoBalanceConfig.DEFAULT.overrides().filterKeys { it !in tuned }.forEach { (key, value) ->
            assertEquals(key, distValue(autoBalance, key).toFloat(), value.toFloat())
        }
        val progression = dist("individualProgression.conf.dist")
        IndividualProgressionConfig.DEFAULT.overrides().filterKeys { it !in tuned }.forEach { (key, value) ->
            assertEquals(key, distValue(progression, key).toFloat(), value.toFloat())
        }
        val transmog = dist("transmog.conf.dist")
        TransmogConfig.DEFAULT.overrides().forEach { (key, value) ->
            assertEquals(key, distValue(transmog, key).toFloat(), value.toFloat())
        }
    }

    @Test
    fun worldDefaultsAreTheDistValues() {
        // Wintergrasp is off by default; instance visibility is tuned to 95 yd for mobile raids.
        val tuned = mapOf(
            "Wintergrasp.Enable" to "2",
            "Visibility.Distance.Instances" to "95",
        )
        val conf = dist("worldserver.conf.dist")
        WorldConfig.DEFAULT.overrides().forEach { (key, value) ->
            assertEquals(key, tuned[key] ?: distValue(conf, key), value)
        }
    }

    @Test
    fun botDefaultsKeepModestAndOtherwiseTheDist() {
        val tuned = mapOf(
            "Playerbots.RandomBotAutologin" to "0",
            "Playerbots.MinRandomBots" to "0",
            "Playerbots.MaxRandomBots" to "0",
            "Playerbots.RandomBotsPerInterval" to "10",
            "Playerbots.BotActiveAlone" to "10",
            "Playerbots.RandomBotJoinBG" to "0",
            "Playerbots.RandomBotJoinLfg" to "0",
            "Playerbots.RandomBotGuildCount" to "0",
            "Playerbots.AddClassAccountPoolSize" to "3",
            "Playerbots.AutoGearBisCommand" to "1",
            "Playerbots.AutoGearQualityLimit" to "4",
            "Playerbots.AutoGearScoreLimit" to "290",
            "Playerbots.DisabledWithoutRealPlayer" to "1",
            "Playerbots.LevelBrackets.Enabled" to "1",
            "Playerbots.LevelBrackets.Dynamic.UseDynamicDistribution" to "1",
            "Playerbots.LevelBrackets.Dynamic.RealPlayerWeight" to "20.0",
            "Playerbots.RandomBotConcentrateAnyStartingArea" to "1",
            "Playerbots.LevelBrackets.Dynamic.NeighborShare" to "0.5",
            "Playerbots.LevelBrackets.Dynamic.SyncFactions" to "1",
            "Playerbots.MinRandomBotTeleportInterval" to "1200",
            "Playerbots.MaxRandomBotTeleportInterval" to "3600",
            "Playerbots.ProbTeleToBankers" to "0.15",
            "Playerbots.botActiveAloneSmartScaleDiffLimitfloor" to "30",
            "Playerbots.botActiveAloneSmartScaleDiffLimitCeiling" to "120",
        )
        val conf = dist("playerbots.conf.dist")
        // Level brackets have their own test: the 5-level set has ranges the dist lacks.
        PlayerbotsConfig.MODEST.overrides().filterKeys { !it.startsWith("Playerbots.LevelBrackets.Alliance.") &&
            !it.startsWith("Playerbots.LevelBrackets.Horde.") && it != PlayerbotsConfig.BRACKET_COUNT
        }.forEach { (key, value) ->
            assertEquals(key, tuned[key] ?: distValue(conf, key), value)
        }
    }

    @Test
    fun narrowBracketsCoverEveryLevelOnce() {
        val brackets = PlayerbotsConfig.NARROW_BRACKETS
        assertEquals(100, brackets.sumOf { it.second })
        assertEquals(1, brackets.first().first.first)
        assertEquals(80, brackets.last().first.last)
        brackets.zipWithNext().forEach { (a, b) -> assertEquals(a.first.last + 1, b.first.first) }
        val overrides = PlayerbotsConfig.MODEST.overrides()
        assertEquals(brackets.size.toString(), overrides[PlayerbotsConfig.BRACKET_COUNT])
        assertEquals("75", overrides["Playerbots.LevelBrackets.Horde.Range16.Lower"])
        assertEquals("80", overrides["Playerbots.LevelBrackets.Alliance.Range17.Upper"])
    }

    @Test
    fun ratesAndMoneyRenderForTheConf() {
        val world = changed.world.overrides()
        assertEquals("3", world["Rate.XP.Kill"])
        assertEquals("3", world["Rate.XP.Pet"])
        assertEquals("2.5", world["Rate.XP.Quest"])
        assertEquals("2.5", world["Rate.XP.Quest.DF"])
        assertEquals("4", world["Rate.Rest.Offline.InWilderness"])
        assertEquals("2", world["Rate.Drop.Item.Artifact"])
        assertEquals("3", world["Rate.Drop.Item.ReferencedAmount"])
        assertEquals("3", world["Rate.Drop.Item.GroupAmount"])
        assertEquals("2", world["SkillGain.Defense"])
        assertEquals("2", world["Rate.Talent"])
        assertEquals("2", world["Rate.Talent.Pet"])
        assertEquals("1.5", world["Rate.MoveSpeed.Player"])
        assertEquals("0", world["Rate.RepairCost"])
        assertEquals("0.8", world["Rate.Creature.Elite.WORLDBOSS.HP"])
        assertEquals("0.75", world["Rate.Creature.Normal.Damage"])
        assertEquals("0.75", world["Rate.Creature.Elite.WORLDBOSS.SpellDamage"])
        assertEquals("50000", world["StartPlayerMoney"])
        assertEquals("50000", world["StartHeroicPlayerMoney"])
        assertEquals("0", world["DurabilityLoss.OnDeath"])
        assertEquals("0", world["DurabilityLoss.OnSpiritResurrect"])
        assertEquals("11", world["MaxPrimaryTradeSkill"])
        assertEquals("0", world["MailDeliveryDelay"])
        assertEquals("0", world["MinPetitionSigns"])
        assertEquals("1", world["AllowTwoSide.Interaction.Channel"])
        assertEquals("1", world["AllowTwoSide.Interaction.Auction"])
        assertEquals("20", world["AccountInstancesPerHour"])
        assertEquals("0", world["Instance.SharedNormalHeroicId"])
        assertEquals("0,1", changed.bots.overrides()["Playerbots.RandomBotMaps"])
    }

    @Test
    fun defaultsStoreNothing() {
        val prefs = mutablePreferencesOf()
        RealmSettingsStore.encode(RealmSettings.DEFAULT, prefs)
        assertTrue(prefs.asMap().isEmpty())
        assertEquals(RealmSettings.DEFAULT, RealmSettingsStore.decode(prefs))
    }

    @Test
    fun storeRoundTrips() {
        val prefs = mutablePreferencesOf()
        RealmSettingsStore.encode(changed, prefs)
        assertEquals(changed, RealmSettingsStore.decode(prefs))
    }

    @Test
    fun validation() {
        assertEquals(emptyList<String>(), RealmSettings.DEFAULT.errors())
        assertEquals(emptyList<String>(), changed.errors())
        fun errors(settings: RealmSettings) = settings.errors().joinToString()
        val bots = PlayerbotsConfig.MODEST
        assertTrue(errors(RealmSettings(bots = bots.copy(minRandomBots = bots.maxRandomBots + 1))).contains("must not exceed Playerbots.MaxRandomBots"))
        assertTrue(errors(RealmSettings(bots = bots.copy(maps = emptySet()))).contains("at least one map"))
        assertTrue(errors(RealmSettings(bots = bots.copy(maxRandomBots = 501))).contains("Playerbots.MaxRandomBots must be 0-500"))
        assertTrue(errors(RealmSettings(WorldConfig(maxPlayerLevel = 60))).contains("must not exceed MaxPlayerLevel"))
        assertTrue(errors(RealmSettings(WorldConfig(maxPlayerLevel = 60, startHeroicPlayerLevel = 61))).contains("StartHeroicPlayerLevel"))
        assertTrue(errors(RealmSettings(WorldConfig(maxPlayerLevel = 101))).contains("MaxPlayerLevel must be 1-100"))
        assertTrue(errors(RealmSettings(WorldConfig(xpKill = Float.NaN))).contains("Rate.XP.Kill"))
        assertTrue(errors(RealmSettings(WorldConfig(bossDropAmount = 0))).contains("Rate.Drop.Item.ReferencedAmount"))
        assertTrue(errors(RealmSettings(WorldConfig(talentRate = 0.5f))).contains("Rate.Talent"))
        assertTrue(errors(RealmSettings(WorldConfig(moveSpeedPlayer = 0.1f))).contains("Rate.MoveSpeed.Player"))
        assertTrue(errors(RealmSettings(WorldConfig(creatureHp = 0f))).contains("Rate.Creature.Normal.HP"))
        assertTrue(errors(RealmSettings(WorldConfig(maxPrimaryTradeSkill = 12))).contains("MaxPrimaryTradeSkill"))
        assertTrue(errors(RealmSettings(WorldConfig(gameType = 99))).contains("GameType"))
        assertTrue(errors(RealmSettings(WorldConfig(minPetitionSigns = 10))).contains("MinPetitionSigns"))
        assertTrue(errors(RealmSettings(WorldConfig(accountInstancesPerHour = 0))).contains("AccountInstancesPerHour"))
        assertTrue(errors(RealmSettings(WorldConfig(visibilityContinents = 30))).contains("Visibility.Distance.Continents"))
        assertTrue(errors(RealmSettings(autoBalance = AutoBalanceConfig(minPlayers = 0))).contains("AutoBalance.MinPlayers"))
        assertTrue(errors(RealmSettings(progression = IndividualProgressionConfig(progressionLimit = 5, startingProgression = 8))).contains("must not exceed"))
        assertTrue(errors(RealmSettings(llmChatter = LlmChatterConfig(enabled = true, apiKey = ""))).contains("API Key"))
        assertTrue(errors(RealmSettings(llmChatter = LlmChatterConfig(enabled = true, apiKey = "k", model = ""))).contains("LLMChatter.Model"))
        assertTrue(errors(RealmSettings(llmChatter = LlmChatterConfig(enabled = true, apiKey = "k", baseUrl = "ftp://bad"))).contains("http://"))
        assertEquals(emptyList<String>(), RealmSettings(llmChatter = LlmChatterConfig(enabled = true, provider = "ollama", baseUrl = "http://192.168.1.10:11434", apiKey = "", model = "qwen3:4b")).errors())
        assertEquals(emptyList<String>(), RealmSettings(llmChatter = LlmChatterConfig(enabled = true, provider = "openai_compatible", baseUrl = "http://192.168.1.10:8080/v1", apiKey = "", model = "local-model")).errors())
        assertTrue(errors(RealmSettings(ahBot = AhBotConfig(tier = "invalid"))).contains(AhBotConfig.KEY_TIER))
        assertTrue(errors(RealmSettings(ahBot = AhBotConfig(listPriceMinMult = 1.4f, listPriceMaxMult = 1.1f))).contains(AhBotConfig.KEY_LIST_MIN))
        assertTrue(errors(RealmSettings(ahBot = AhBotConfig(minWaitSec = 5))).contains(AhBotConfig.KEY_MIN_WAIT))
        assertTrue(errors(RealmSettings(ahBot = AhBotConfig(instantBuyMaxRatio = 1.2f, normalBuyMaxRatio = 1.0f))).contains(AhBotConfig.KEY_INSTANT_RATIO))
        assertTrue(errors(RealmSettings(ahBot = AhBotConfig(normalBuyMaxRatio = 1.5f, overpriceMaxRatio = 1.2f))).contains(AhBotConfig.KEY_NORMAL_RATIO))
        assertTrue(errors(RealmSettings(transmog = TransmogConfig(scaledCostModifier = -0.5f))).contains(TransmogConfig.SCALED_COST_MODIFIER))
        assertTrue(errors(RealmSettings(transmog = TransmogConfig(scaledCostModifier = Float.NaN))).contains(TransmogConfig.SCALED_COST_MODIFIER))
    }

    @Test
    fun ahBotRendersLuaOverrides() {
        val lua = changed.ahBot.renderLuaOverrides()
        assertTrue(lua.contains("Enabled = false"))
        assertTrue(lua.contains("Tier = \"mega\""))
        assertTrue(lua.contains("ListPriceMinMult = 0.85"))
        assertTrue(lua.contains("ListPriceMaxMult = 1.45"))
        assertTrue(lua.contains("InstantGoldMail = false"))
        assertTrue(lua.contains("MinWaitSec = 60"))
        assertTrue(lua.contains("OverpriceMaxRatio = 1.50"))
        assertTrue(AhBotConfig(tier = AhBotConfig.TIER_LIGHT).renderLuaOverrides().contains("Tier = \"light\""))
    }
}
