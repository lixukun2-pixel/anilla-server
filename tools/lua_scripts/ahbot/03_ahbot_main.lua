-- =============================================================================
-- AzerothDroid AHBot - 双阶段高速刷新、刚需多组常驻、玩家挂单自动收购与游戏内指令
-- 依赖：native/patches/mod-ale/0002-auction-lua-api.patch 提供的原生批量/原子接口
-- =============================================================================

AHBot = AHBot or {}

local HOUSE_ALLIANCE = 2
local HOUSE_HORDE    = 6
local HOUSE_NEUTRAL  = 7

local HOUSE_NAMES = {
    [HOUSE_ALLIANCE] = "联盟拍卖行",
    [HOUSE_HORDE]    = "部落拍卖行",
    [HOUSE_NEUTRAL]  = "中立拍卖行",
}

local ALLIANCE_RACES = { [1] = true, [3] = true, [4] = true, [7] = true, [11] = true }
local HORDE_RACES    = { [2] = true, [5] = true, [6] = true, [8] = true, [10] = true }

-- 运行时内存缓存
AHBot.VendorItems     = {}      -- [entry] = true (NPC 无限金币出售的商品)
AHBot.ItemsByEntry    = {}      -- [entry] = itemInfo
AHBot.Pools           = {
    trade      = {},
    consumable = {},
    equipment  = {},
    gem_glyph  = {},
    other      = {},
}
AHBot.LevelBuckets    = {}      -- [bracket(1..16)] = { itemInfo, ... }
AHBot.PlayerFirstSeen = {}      -- [auctionId] = timestamp
AHBot.BotAccountIds   = {}      -- [accountId] = true
AHBot.OwnerIsBotCache = {}      -- [charGuidLow] = bool
AHBot.KnownFactions   = { alliance = false, horde = false } -- 启动查库一次 + 在线真人实时并入，免周期查库
AHBot.StapleFilter    = {}      -- [entry] = true（供 C++ GetBotEntryCounts 过滤刚需计数）
AHBot.StapleFloorMap  = {}      -- [entry] = minKeepCount（供 C++ TrimOldestBotAuctions 保护保底组数）
AHBot.DailyStats      = { day = "", boughtCount = 0, spentCopper = 0 }
AHBot.Ready           = false
AHBot.BurstActive     = false

-- 判断是否真人玩家（兼容 mod-playerbots）
local function IsHumanPlayer(player)
    if not player then return false end
    if player.IsRealPlayer then
        return player:IsRealPlayer() == true
    end
    if player.IsBot then
        return not player:IsBot()
    end
    return true
end

-- 检查服务器是否开启跨阵营拍卖行互通
local function IsTwoSideAuctionEnabled()
    local v = GetConfigValue and GetConfigValue("AllowTwoSide.Interaction.Auction")
    return v == true or v == 1 or v == "1"
end

-- 获取所有在线真人玩家及状态
local function GetOnlineHumans()
    local humans = {}
    local inInstance = false
    local all = GetPlayersInWorld and GetPlayersInWorld() or {}
    for _, p in ipairs(all) do
        if IsHumanPlayer(p) then
            table.insert(humans, p)
            local map = p:GetMap()
            if map and (map:IsDungeon() or map:IsRaid() or map:IsBattleground() or map:IsArena()) then
                inInstance = true
            end
        end
    end
    return humans, inInstance
end

-- 刷新机器人账号集合，避免把随机机器人挂单误当成真人商品收购
local function RefreshBotAccountSet()
    local botAccs = {}
    local q = AuthDBQuery("SELECT id, username FROM account")
    if q then
        repeat
            local id = q:GetUInt32(0)
            local name = string.upper(q:GetString(1) or "")
            if string.sub(name, 1, 6) == "RNDBOT" or string.sub(name, 1, 8) == "ADDCLASS" then
                botAccs[id] = true
            end
        until not q:NextRow()
    end
    AHBot.BotAccountIds = botAccs
end

local function IsCharOwnedByBot(charGuidLow)
    if not charGuidLow or charGuidLow == 0 then return true end
    local cached = AHBot.OwnerIsBotCache[charGuidLow]
    if cached ~= nil then return cached end
    local q = CharDBQuery("SELECT account FROM characters WHERE guid = " .. tostring(charGuidLow))
    local isBot = false
    if q then
        local accId = q:GetUInt32(0)
        isBot = (AHBot.BotAccountIds[accId] == true)
    end
    AHBot.OwnerIsBotCache[charGuidLow] = isBot
    return isBot
end

-- 启动时一次性扫描已有真人角色所属阵营，避免后续每次刷新都在主线程同步查库
local function RefreshKnownFactionsFromDB()
    local known = { alliance = false, horde = false }
    local q = CharDBQuery("SELECT DISTINCT account, race FROM characters")
    if q then
        repeat
            local accId = q:GetUInt32(0)
            local race = q:GetUInt8(1)
            if not AHBot.BotAccountIds[accId] then
                if ALLIANCE_RACES[race] then known.alliance = true end
                if HORDE_RACES[race] then known.horde = true end
            end
        until not q:NextRow()
    end
    AHBot.KnownFactions = known
end

-- 根据配置决定本次需要维护哪些拍卖行及各自库存倍率
local function GetManagedHouses(onlineHumans)
    if IsTwoSideAuctionEnabled() then
        return { { id = HOUSE_NEUTRAL, scale = 1.0 } }
    end

    local cfg = AHBot.Config
    local neutralScale = cfg.NeutralHouseScale or 0.25

    if not cfg.ActiveFactionOnly then
        return {
            { id = HOUSE_ALLIANCE, scale = 1.0 },
            { id = HOUSE_HORDE,    scale = 1.0 },
            { id = HOUSE_NEUTRAL,  scale = neutralScale },
        }
    end

    -- 合并在线真人所属阵营到内存缓存（新阵营建号上线即刻感知，零周期查库）
    local known = AHBot.KnownFactions
    local humans = onlineHumans or GetOnlineHumans()
    for _, p in ipairs(humans) do
        local team = p:GetTeam()
        if team == 0 then
            known.alliance = true
        elseif team == 1 then
            known.horde = true
        end
    end

    local hasAlliance = known.alliance
    local hasHorde = known.horde

    -- 新服还没建角色时，双阵营都预先铺货，保证建完号进城即可看到满仓拍卖行
    if not hasAlliance and not hasHorde then
        hasAlliance = true
        hasHorde = true
    end

    local list = {}
    if hasAlliance then table.insert(list, { id = HOUSE_ALLIANCE, scale = 1.0 }) end
    if hasHorde    then table.insert(list, { id = HOUSE_HORDE,    scale = 1.0 }) end
    table.insert(list, { id = HOUSE_NEUTRAL, scale = neutralScale })
    return list
end

local function CategorizeItem(class)
    if class == 7 then return "trade" end
    if class == 0 then return "consumable" end
    if class == 2 or class == 4 then return "equipment" end
    if class == 3 or class == 16 then return "gem_glyph" end
    return "other"
end

local function LevelToBracket(reqLevel, itemLevel)
    local lv = reqLevel or 0
    if lv <= 0 then
        lv = math.max(1, math.min(80, math.floor((itemLevel or 1) * 0.45)))
    end
    local b = math.floor((lv - 1) / 5) + 1
    if b < 1 then b = 1 end
    if b > 16 then b = 16 end
    return b
end

-- 按需查询单个物品信息（用于玩家上架灰装/特殊物品或 .ahbot price 查价）
local function GetOrLoadItemInfo(entry)
    local info = AHBot.ItemsByEntry[entry]
    if info then return info end
    local q = WorldDBQuery(string.format(
        "SELECT entry, class, subclass, Quality, BuyCount, BuyPrice, SellPrice, ItemLevel, RequiredLevel, stackable, bonding " ..
        "FROM item_template WHERE entry = %u", entry))
    if not q then return nil end
    info = {
        entry         = q:GetUInt32(0),
        class         = q:GetUInt8(1),
        subclass      = q:GetUInt8(2),
        quality       = q:GetUInt8(3),
        buyCount      = q:GetUInt8(4),
        buyPrice      = tonumber(q:GetString(5)) or 0,
        sellPrice     = q:GetUInt32(6),
        itemLevel     = q:GetUInt16(7),
        requiredLevel = q:GetUInt8(8),
        stackable     = q:IsNull(9) and 1 or math.max(1, q:GetInt32(9)),
        bonding       = q:GetUInt8(10),
    }
    AHBot.ItemsByEntry[entry] = info
    return info
end

-- 启动时构建 NPC 商人白名单与可上架货池缓存
local function BuildCaches()
    RefreshBotAccountSet()
    RefreshKnownFactionsFromDB()

    -- 1. NPC 无限金币商品缓存（防倒卖 NPC 货刷金）
    local vendorSet = {}
    local vq = WorldDBQuery("SELECT DISTINCT item FROM npc_vendor WHERE maxcount = 0 AND ExtendedCost = 0")
    if vq then
        repeat
            local itemId = vq:GetInt32(0)
            if itemId > 0 then vendorSet[itemId] = true end
        until not vq:NextRow()
    end
    AHBot.VendorItems = vendorSet

    -- 2. 合法拍卖行货池缓存
    AHBot.ItemsByEntry = {}
    AHBot.Pools = { trade = {}, consumable = {}, equipment = {}, gem_glyph = {}, other = {} }
    AHBot.LevelBuckets = {}
    for b = 1, 16 do AHBot.LevelBuckets[b] = {} end

    local iq = WorldDBQuery(
        "SELECT entry, class, subclass, Quality, BuyCount, BuyPrice, SellPrice, ItemLevel, RequiredLevel, stackable, bonding " ..
        "FROM item_template " ..
        "WHERE bonding NOT IN (1, 4) " ..
        "AND Quality BETWEEN 1 AND 4 " ..
        "AND class IN (0, 1, 2, 3, 4, 7, 9, 16) " ..
        "AND maxcount = 0 AND duration = 0 AND HolidayId = 0 AND startquest = 0 " ..
        "AND Map = 0 AND area = 0 AND stackable >= 1 " ..
        "AND ItemLevel > 0 AND ItemLevel <= 264 " ..
        "AND (Flags & 2) = 0 AND (Flags & 16) = 0 AND (Flags & 134217728) = 0"
    )

    local total = 0
    if iq then
        repeat
            local entry = iq:GetUInt32(0)
            local class = iq:GetUInt8(1)
            local subclass = iq:GetUInt8(2)
            local quality = iq:GetUInt8(3)
            local info = {
                entry         = entry,
                class         = class,
                subclass      = subclass,
                quality       = quality,
                buyCount      = iq:GetUInt8(4),
                buyPrice      = tonumber(iq:GetString(5)) or 0,
                sellPrice     = iq:GetUInt32(6),
                itemLevel     = iq:GetUInt16(7),
                requiredLevel = iq:GetUInt8(8),
                stackable     = iq:IsNull(9) and 1 or math.max(1, iq:GetInt32(9)),
                bonding       = iq:GetUInt8(10),
            }
            AHBot.ItemsByEntry[entry] = info

            -- NPC 无限卖的杂货不主动大量塞入货池（除非在锚定表中），保持拍卖行质量
            if (not vendorSet[entry]) or AHBot.AnchorPrices[entry] then
                -- 白色装备过滤掉（只留绿/蓝/紫装备）
                local isJunkWhiteGear = (class == 2 or class == 4) and quality < 2
                if not isJunkWhiteGear then
                    local cat = CategorizeItem(class)
                    table.insert(AHBot.Pools[cat], info)
                    local b = LevelToBracket(info.requiredLevel, info.itemLevel)
                    table.insert(AHBot.LevelBuckets[b], info)
                    total = total + 1
                end
            end
        until not iq:NextRow()
    end

    -- 确保刚需清单里的物品均加载到 ItemsByEntry，并预建供 C++ 原生统计/淘汰使用的索引表
    AHBot.StapleFilter = {}
    AHBot.StapleFloorMap = {}
    local stapleFloor = (AHBot.ActiveTier and AHBot.ActiveTier.StapleMinStacks) or 3
    for _, st in ipairs(AHBot.StaplesList) do
        local entry = st[1]
        GetOrLoadItemInfo(entry)
        AHBot.StapleFilter[entry] = true
        AHBot.StapleFloorMap[entry] = stapleFloor
    end

    PrintInfo(string.format("[AHBot] 缓存就绪：货池 %d 件（材料 %d / 消耗 %d / 装备 %d / 宝石雕文 %d / 其他 %d），档位：%s",
        total, #AHBot.Pools.trade, #AHBot.Pools.consumable, #AHBot.Pools.equipment, #AHBot.Pools.gem_glyph, #AHBot.Pools.other,
        AHBot.ActiveTier.Name))
end

local function ChooseRandomStackCount(item)
    local maxStack = item.stackable or 1
    if maxStack <= 1 then return 1 end
    local cat = CategorizeItem(item.class)
    if cat == "trade" then
        local choices = { 5, 10, 20 }
        local pick = choices[math.random(1, #choices)]
        return math.min(maxStack, pick)
    elseif cat == "consumable" then
        local choices = { 1, 5, 10 }
        local pick = choices[math.random(1, #choices)]
        return math.min(maxStack, pick)
    end
    return 1
end

local function PickRandomCategory()
    local w = AHBot.Config.CategoryWeights
    local total = (w.trade or 35) + (w.consumable or 20) + (w.equipment or 25) + (w.gem_glyph or 15) + (w.other or 5)
    local roll = math.random(1, math.max(1, total))
    local acc = w.trade or 35
    if roll <= acc then return "trade" end
    acc = acc + (w.consumable or 20)
    if roll <= acc then return "consumable" end
    acc = acc + (w.equipment or 25)
    if roll <= acc then return "equipment" end
    acc = acc + (w.gem_glyph or 15)
    if roll <= acc then return "gem_glyph" end
    return "other"
end

local function PickRandomPoolItem(playerLevels)
    -- 按 PlayerLevelBiasRatio 向在线真人玩家等级 ±10 级倾斜
    if playerLevels and #playerLevels > 0 and math.random() < (AHBot.Config.PlayerLevelBiasRatio or 0.45) then
        local lv = playerLevels[math.random(1, #playerLevels)]
        local targetLv = math.max(1, math.min(80, lv + math.random(-10, 10)))
        local b = math.floor((targetLv - 1) / 5) + 1
        local bucket = AHBot.LevelBuckets[b]
        if bucket and #bucket > 0 then
            return bucket[math.random(1, #bucket)]
        end
    end

    local cat = PickRandomCategory()
    local pool = AHBot.Pools[cat]
    if pool and #pool > 0 then
        return pool[math.random(1, #pool)]
    end
    if #AHBot.Pools.trade > 0 then
        return AHBot.Pools.trade[math.random(1, #AHBot.Pools.trade)]
    end
    return nil
end

local function RandomDurationSec()
    local minH = AHBot.Config.DurationMinHours or 4
    local maxH = AHBot.Config.DurationMaxHours or 12
    if maxH < minH then maxH = minH end
    return math.random(minH * 3600, maxH * 3600)
end

-- 为单个拍卖行构建一批待上架条目并单事务提交
local function PostBatchForHouse(houseId, wantCount, botCountsByEntry, playerLevels, allowStaples)
    if wantCount <= 0 then return 0 end
    local cfg = AHBot.Config
    local tier = AHBot.ActiveTier
    local batch = {}

    -- 1. 刚需物资保底多组常驻（形成阶梯价）
    if allowStaples and cfg.StaplesResident then
        local minStacks = tier.StapleMinStacks or 3
        local maxStacks = tier.StapleMaxStacks or 6
        local minM = cfg.ListPriceMinMult or 1.00
        local maxM = cfg.ListPriceMaxMult or 1.30
        local stepSpan = math.max(0.05, maxM - minM)

        for _, st in ipairs(AHBot.StaplesList) do
            if #batch >= wantCount then break end
            local entry = st[1]
            local stackChoices = st[2]
            local info = AHBot.ItemsByEntry[entry]
            if info then
                local existing = botCountsByEntry[entry] or 0
                local targetStacks = math.random(minStacks, maxStacks)
                local need = targetStacks - existing
                if need > 0 then
                    for k = 1, need do
                        if #batch >= wantCount then break end
                        local count = math.min(info.stackable or 1, stackChoices[math.random(1, #stackChoices)])
                        -- 阶梯价：同商品多组在 minM ~ maxM 之间均匀错开
                        local ladderFrac = (need > 1) and ((k - 1) / (need - 1)) or math.random()
                        local mult = minM + stepSpan * (ladderFrac * 0.85 + math.random() * 0.15)
                        local startBid, buyout = AHBot.ComputeListingPrices(info, count, mult)
                        table.insert(batch, { entry, count, startBid, buyout, RandomDurationSec(), 0 })
                        botCountsByEntry[entry] = (botCountsByEntry[entry] or 0) + 1
                    end
                end
            end
        end
    end

    -- 2. 剩余配额随机补齐（融合玩家等级偏好与全品类权重）
    local guard = 0
    while #batch < wantCount and guard < wantCount * 3 do
        guard = guard + 1
        local info = PickRandomPoolItem(playerLevels)
        if info then
            local count = ChooseRandomStackCount(info)
            local startBid, buyout = AHBot.ComputeListingPrices(info, count)
            table.insert(batch, { info.entry, count, startBid, buyout, RandomDurationSec(), 0 })
        end
    end

    if #batch == 0 then return 0 end
    return AddAuctionBatch(houseId, batch) or 0
end

-- 单轮常规刷新 / 冷启动急速铺货
-- 返回 (stillNeedsBurst, deferred)
function AHBot.RunRefreshTick(isBurst, isManual)
    if not AHBot.Ready or not AHBot.Config.Enabled then return false, false end

    local humans, inInstance = GetOnlineHumans()
    if not isManual then
        if AHBot.Config.DeferInInstance and inInstance then
            -- 冷启动铺货与日常轮换均在真人处于副本/团本/战场时让路，避免战斗掉帧
            return isBurst, true
        end
        if not isBurst and AHBot.Config.PauseWhenNoRealPlayer and #humans == 0 then
            return false, false
        end
    end

    local playerLevels = {}
    for _, p in ipairs(humans) do
        table.insert(playerLevels, p:GetLevel())
    end

    local tier = AHBot.ActiveTier
    local houses = GetManagedHouses(humans)
    local stillNeedsBurst = false
    local totalAdded = 0
    local totalTrimmed = 0
    local emptyFilter = {}

    for _, h in ipairs(houses) do
        local houseId = h.id
        local scale = h.scale
        local minTarget = math.max(50, math.floor(tier.MinItems * scale))
        local maxTarget = math.max(minTarget + 50, math.floor(tier.MaxItems * scale))
        local useStaples = AHBot.Config.StaplesResident and (scale >= 0.5)

        local botCountsByEntry, currentCount = GetBotEntryCounts(houseId, useStaples and AHBot.StapleFilter or emptyFilter)
        botCountsByEntry = botCountsByEntry or {}
        currentCount = currentCount or 0

        -- 阶段 1：低于目标下限 80% -> 冷启动批量铺货（单事务批量上架，零全表拷贝）
        if currentCount < math.floor(minTarget * 0.80) then
            local burstSize = math.max(40, math.floor(tier.BurstBatchSize * scale))
            local toPost = math.min(burstSize, maxTarget - currentCount)
            local added = PostBatchForHouse(houseId, toPost, botCountsByEntry, playerLevels, useStaples)
            totalAdded = totalAdded + added
            if added > 0 and (currentCount + added) < math.floor(minTarget * 0.90) then
                stillNeedsBurst = true
            end
        elseif not isBurst then
            -- 阶段 2：日常营业轮换（C++ 原生按过期时间淘汰旧货，再单事务补新货）
            local trimWanted = math.floor(math.random(tier.TrimMin, tier.TrimMax) * scale)
            if currentCount > maxTarget then
                trimWanted = math.max(trimWanted, currentCount - maxTarget + math.floor(tier.PostMin * scale))
            end

            if trimWanted > 0 and currentCount > math.floor(minTarget * 0.5) then
                local removed = TrimOldestBotAuctions(houseId, trimWanted, useStaples and AHBot.StapleFloorMap or nil) or 0
                totalTrimmed = totalTrimmed + removed
                if removed > 0 then
                    if useStaples then
                        botCountsByEntry, currentCount = GetBotEntryCounts(houseId, AHBot.StapleFilter)
                        botCountsByEntry = botCountsByEntry or {}
                        currentCount = currentCount or 0
                    else
                        currentCount = math.max(0, currentCount - removed)
                    end
                end
            end

            local postWanted = math.floor(math.random(tier.PostMin, tier.PostMax) * scale)
            if currentCount < minTarget then
                postWanted = math.max(postWanted, math.min(tier.BurstBatchSize, minTarget - currentCount))
            end
            postWanted = math.min(postWanted, math.max(0, maxTarget - currentCount))
            if postWanted > 0 then
                local added = PostBatchForHouse(houseId, postWanted, botCountsByEntry, playerLevels, useStaples)
                totalAdded = totalAdded + added
            end
        end
    end

    if isManual or totalAdded > 0 or totalTrimmed > 0 then
        PrintInfo(string.format("[AHBot] %s完成：下架轮换 %d 件，新上架 %d 件",
            isBurst and "急速铺货" or "日常刷新", totalTrimmed, totalAdded))
    end

    return stillNeedsBurst, false
end

-- 调度冷启动急速铺货循环，铺满后自动停止；副本期间自动退避至 30 秒重试
local function ScheduleBurstIfNeeded()
    if AHBot.BurstActive or not AHBot.Config.Enabled then return end
    AHBot.BurstActive = true
    local intervalMs = math.max(2000, (AHBot.ActiveTier.BurstIntervalSec or 8) * 1000)
    local deferIntervalMs = math.max(intervalMs, 30000)

    local function BurstStep()
        if not AHBot.Config.Enabled then
            AHBot.BurstActive = false
            return
        end
        local needMore, deferred = AHBot.RunRefreshTick(true, false)
        if needMore then
            CreateLuaEvent(BurstStep, deferred and deferIntervalMs or intervalMs, 1)
        else
            AHBot.BurstActive = false
            PrintInfo("[AHBot] 冷启动急速铺货已达目标库存，转入日常轮换节奏。")
        end
    end

    CreateLuaEvent(BurstStep, intervalMs, 1)
end

-- 扫描并评估收购真人玩家上架的商品
function AHBot.RunPlayerBuyerScan(ignoreWait)
    if not AHBot.Ready or not AHBot.Config.Enabled then return 0, 0 end
    local pb = AHBot.Config.PlayerBuy
    if not pb.Enabled then return 0, 0 end

    local humans = GetOnlineHumans()
    if not ignoreWait and AHBot.Config.PauseWhenNoRealPlayer and #humans == 0 then
        return 0, 0
    end

    -- 每日收购预算归零检查
    local today = os.date("%Y-%m-%d")
    if AHBot.DailyStats.day ~= today then
        AHBot.DailyStats = { day = today, boughtCount = 0, spentCopper = 0 }
    end
    local dailyBudgetCopper = (pb.DailyBudgetGold or 50000) * 10000

    local houses = GetManagedHouses(humans)
    local now = os.time()
    local boughtCount = 0
    local spentCopper = 0
    local minWait = ignoreWait and 0 or (pb.MinWaitSec or 180)

    for _, h in ipairs(houses) do
        local houseId = h.id
        local playerAuctions = GetAuctions(houseId, 2) or {}
        if #playerAuctions > 0 then
            -- 先过滤真人挂单并收集涉及物品 ID，由 C++ 原生仅查询这几件物品的机器人最低单价（零全表拷贝）
            local humanAuctions = {}
            local neededEntries = {}
            for _, pa in ipairs(playerAuctions) do
                if not IsCharOwnedByBot(pa.owner) then
                    table.insert(humanAuctions, pa)
                    neededEntries[pa.entry] = true
                end
            end

            if #humanAuctions > 0 then
                local lowestBotUnit = GetLowestBotUnitPrices(houseId, neededEntries) or {}
                for _, pa in ipairs(humanAuctions) do
                    if AHBot.DailyStats.spentCopper >= dailyBudgetCopper then break end

                    local firstSeen = AHBot.PlayerFirstSeen[pa.id]
                    if not firstSeen then
                        firstSeen = now
                        AHBot.PlayerFirstSeen[pa.id] = now
                    end

                    if (now - firstSeen) >= minWait then
                        local price = pa.buyout or 0
                        if price == 0 and pb.AllowBidOnlyBuy then
                            price = (pa.bid and pa.bid > 0) and pa.bid or (pa.startBid or 0)
                        end

                        if price > 0 then
                            local info = GetOrLoadItemInfo(pa.entry)
                            if info and (pb.BuyPoorQuality or (info.quality or 1) >= 1) then
                                local unitPrice = price / math.max(1, pa.count or 1)
                                local _, chance = AHBot.EvaluatePlayerAuction(info, unitPrice, lowestBotUnit[pa.entry])
                                if chance > 0 and math.random() <= chance then
                                    if (AHBot.DailyStats.spentCopper + price) <= dailyBudgetCopper then
                                        local ok = BuyoutAuction(houseId, pa.id, 0, pb.InstantGoldMail)
                                        if ok then
                                            boughtCount = boughtCount + 1
                                            spentCopper = spentCopper + price
                                            AHBot.DailyStats.boughtCount = AHBot.DailyStats.boughtCount + 1
                                            AHBot.DailyStats.spentCopper = AHBot.DailyStats.spentCopper + price
                                            AHBot.PlayerFirstSeen[pa.id] = nil
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    if boughtCount > 0 then
        PrintInfo(string.format("[AHBot] 本轮收购玩家商品 %d 件，成交总额 %s（今日累计 %d 件 / %s）",
            boughtCount, AHBot.FormatMoney(spentCopper),
            AHBot.DailyStats.boughtCount, AHBot.FormatMoney(AHBot.DailyStats.spentCopper)))
    end
    return boughtCount, spentCopper
end

-- 监听玩家挂单，精确记录上架时刻
local function OnAuctionAdd(_, auctionId, owner)
    if owner and IsHumanPlayer(owner) then
        AHBot.PlayerFirstSeen[auctionId] = os.time()
    end
end

local function OnAuctionGone(_, auctionId)
    AHBot.PlayerFirstSeen[auctionId] = nil
end

-- 解析物品链接或纯数字 ID（支持直接 Shift+点击 聊天框物品链接）
local function ParseItemEntryFromArg(arg)
    if not arg then return nil end
    local fromLink = string.match(arg, "Hitem:(%d+)")
    if fromLink then return tonumber(fromLink) end
    local num = string.match(arg, "(%d+)")
    return num and tonumber(num) or nil
end

-- 游戏内 .ahbot 指令
local function OnAhbotCommand(_, player, command)
    if not command then return end
    local lower = string.lower(command)
    if lower ~= "ahbot" and string.sub(lower, 1, 6) ~= "ahbot " then
        return
    end

    local function reply(msg)
        if player then
            player:SendBroadcastMessage("|cffe0b354[AHBot]|r " .. msg)
        else
            PrintInfo("[AHBot] " .. msg)
        end
    end

    local sub, rest = string.match(command, "^%S+%s*(%S*)%s*(.*)$")
    sub = string.lower(sub or "")

    if sub == "" or sub == "help" then
        reply("可用指令：")
        reply("  .ahbot status          - 查看档位、各拍卖行挂单数与今日收购统计")
        reply("  .ahbot price [物品/ID] - 查看基准价、机器人上架区间与玩家卖出线")
        reply("  .ahbot refresh         - 立即执行一轮补货与轮换")
        reply("  .ahbot buy             - 立即评估收购玩家挂单（跳过等待时间）")
        reply("  .ahbot clear           - 清空机器人挂单（保留玩家商品）")
        return false
    end

    if sub == "status" then
        local cfg = AHBot.Config
        local tier = AHBot.ActiveTier
        reply(string.format("状态：%s | 档位：%s（目标 %d~%d 件，每 %d 秒刷新） | 收购：%s（%s）",
            cfg.Enabled and "已启用" or "已关闭",
            tier.Name, tier.MinItems, tier.MaxItems, tier.RefreshIntervalSec,
            cfg.PlayerBuy.Enabled and "开启" or "关闭",
            cfg.PlayerBuy.InstantGoldMail and "金币立即到账" or "原版1小时延迟"))
        local houses = GetManagedHouses()
        for _, h in ipairs(houses) do
            local botCount, playerCount = GetAuctionCounts(h.id)
            reply(string.format("  %s(#%d)：机器人 %d 件，玩家 %d 件",
                HOUSE_NAMES[h.id] or tostring(h.id), h.id, botCount or 0, playerCount or 0))
        end
        reply(string.format("今日收购：%d 件，支出 %s",
            AHBot.DailyStats.boughtCount or 0, AHBot.FormatMoney(AHBot.DailyStats.spentCopper or 0)))
        return false
    end

    if sub == "price" then
        local entry = ParseItemEntryFromArg(rest)
        if not entry then
            reply("用法：.ahbot price [Shift点击物品链接 或 物品ID]")
            return false
        end
        local info = GetOrLoadItemInfo(entry)
        if not info then
            reply("未找到物品 ID: " .. tostring(entry))
            return false
        end
        local baseList, listSrc = AHBot.GetBaseUnitPrice(info, false)
        local baseBuy, buySrc = AHBot.GetBaseUnitPrice(info, true)
        local cfg = AHBot.Config
        local pb = cfg.PlayerBuy
        local maxR = pb.OverpriceMaxRatio + ((info.quality or 1) >= 4 and (pb.EpicOverpriceBonus or 0.20) or 0)
        local okLink, itemLink = pcall(function() return GetItemLink and GetItemLink(entry, 4) end)
        local link = (okLink and itemLink) or ("#" .. tostring(entry))

        reply(string.format("%s（iLvl %d，品质 %d，卖店 %s）", link, info.itemLevel or 0, info.quality or 0, AHBot.FormatMoney(info.sellPrice or 0)))
        reply(string.format("  基准单价：%s（%s） | 机器人上架：%s ~ %s",
            AHBot.FormatMoney(baseList), listSrc,
            AHBot.FormatMoney(AHBot.RoundPrice(baseList * cfg.ListPriceMinMult)),
            AHBot.FormatMoney(AHBot.RoundPrice(baseList * cfg.ListPriceMaxMult))))
        reply(string.format("  玩家收购基准：%s（%s）", AHBot.FormatMoney(baseBuy), buySrc))
        reply(string.format("  秒买线(≤%.2fx): %s | 正常线(≤%.2fx): %s | 拒收线(>%.2fx): %s",
            pb.InstantBuyMaxRatio, AHBot.FormatMoney(baseBuy * pb.InstantBuyMaxRatio),
            pb.NormalBuyMaxRatio,  AHBot.FormatMoney(baseBuy * pb.NormalBuyMaxRatio),
            maxR,                  AHBot.FormatMoney(baseBuy * maxR)))
        return false
    end

    if sub == "refresh" then
        if not AHBot.Ready or not AHBot.Config.Enabled then
            reply("拍卖行机器人当前未启用，请在 App「设置 -> 拍卖行」开启并重启服务器。")
            return false
        end
        AHBot.RunRefreshTick(false, true)
        reply("已手动执行一轮补货与轮换。")
        return false
    end

    if sub == "buy" then
        if not AHBot.Ready or not AHBot.Config.Enabled then
            reply("拍卖行机器人当前未启用，请在 App「设置 -> 拍卖行」开启并重启服务器。")
            return false
        end
        local cnt, copper = AHBot.RunPlayerBuyerScan(true)
        reply(string.format("已立即扫描玩家挂单：成交 %d 件，金额 %s。", cnt, AHBot.FormatMoney(copper)))
        return false
    end

    if sub == "clear" then
        local houses = { HOUSE_ALLIANCE, HOUSE_HORDE, HOUSE_NEUTRAL }
        local removedTotal = 0
        for _, hid in ipairs(houses) do
            local guard = 0
            while guard < 200 do
                guard = guard + 1
                local n = TrimOldestBotAuctions(hid, 500) or 0
                removedTotal = removedTotal + n
                if n < 500 then break end
            end
        end
        reply(string.format("已清空 %d 件机器人挂单（玩家挂单已保留）。", removedTotal))
        return false
    end

    reply("未知子命令，请输入 .ahbot help 查看说明。")
    return false
end

-- 初始化引擎并启动定时器
local function StartAhbotEngine()
    -- 安全检测：确认 C++ 桥接补丁已就绪
    if not AddAuctionBatch or not GetAuctions or not BuyoutAuction or not RemoveAuctionBatch
        or not GetAuctionCounts or not GetBotEntryCounts or not TrimOldestBotAuctions or not GetLowestBotUnitPrices then
        PrintError("[AHBot] 缺少 mod-ale 拍卖行原生接口（请确认已编入最新 0002-auction-lua-api.patch）")
        return
    end

    math.randomseed(os.time())
    AHBot.ResolveActiveTier()

    if not AHBot.Config.Enabled then
        PrintInfo("[AHBot] 拍卖行机器人已在设置中关闭。")
        return
    end

    BuildCaches()
    AHBot.Ready = true

    -- 启动冷启动急速铺货检查
    ScheduleBurstIfNeeded()

    -- 日常刷新定时器
    local refreshMs = math.max(30000, (AHBot.ActiveTier.RefreshIntervalSec or 180) * 1000)
    CreateLuaEvent(function()
        local needBurst = AHBot.RunRefreshTick(false, false)
        if needBurst then
            ScheduleBurstIfNeeded()
        end
    end, refreshMs, 0)

    -- 玩家挂单扫描与收购定时器
    local buyMs = math.max(15000, (AHBot.Config.PlayerBuy.ScanIntervalSec or 120) * 1000)
    CreateLuaEvent(function()
        AHBot.RunPlayerBuyerScan(false)
    end, buyMs, 0)
end

-- 注册事件钩子
RegisterServerEvent(26, OnAuctionAdd)       -- AUCTION_EVENT_ON_ADD
RegisterServerEvent(27, OnAuctionGone)      -- AUCTION_EVENT_ON_REMOVE
RegisterServerEvent(28, OnAuctionGone)      -- AUCTION_EVENT_ON_SUCCESSFUL
RegisterServerEvent(29, OnAuctionGone)      -- AUCTION_EVENT_ON_EXPIRE
RegisterPlayerEvent(42, OnAhbotCommand)     -- PLAYER_EVENT_ON_COMMAND

-- 延迟 3 秒启动，确保 worldserver 与数据库完全就绪且支持 .reload ale
CreateLuaEvent(StartAhbotEngine, 3000, 1)
