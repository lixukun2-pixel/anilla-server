-- =============================================================================
-- AzerothDroid AHBot - WLK 3.3.5a 三层定价模型与刚需常驻清单
-- 价格单位统一为铜币：1 金 = 10000 铜，1 银 = 100 铜
-- =============================================================================

AHBot = AHBot or {}

local C = 1
local S = 100
local G = 10000

-- 第一层：3.3.5a 常见核心物资锚定单价表（可随时按口味调整后 .reload ale）
AHBot.AnchorPrices = {
    -- ===== 矿石与金属锭 =====
    [2770]  = 15 * S,       -- 铜矿石
    [2840]  = 25 * S,       -- 铜锭
    [2771]  = 35 * S,       -- 锡矿石
    [3576]  = 50 * S,       -- 锡锭
    [2841]  = 45 * S,       -- 青铜锭
    [2772]  = 55 * S,       -- 铁矿石
    [3575]  = 80 * S,       -- 铁锭
    [3859]  = 120 * S,      -- 钢锭
    [3858]  = 110 * S,      -- 秘银矿石
    [3860]  = 160 * S,      -- 秘银锭
    [10620] = 150 * S,      -- 瑟银矿石
    [12359] = 220 * S,      -- 瑟银锭
    [23424] = 90 * S,       -- 魔铁矿石
    [23445] = 220 * S,      -- 魔铁锭
    [23425] = 160 * S,      -- 精金矿石
    [23446] = 350 * S,      -- 精金锭
    [23427] = 250 * S,      -- 恒金矿石
    [36909] = 120 * S,      -- 钴矿石 (1.2G)
    [36916] = 220 * S,      -- 钴锭 (2.2G)
    [36912] = 150 * S,      -- 萨隆邪铁矿石 (1.5G)
    [36913] = 320 * S,      -- 萨隆邪铁锭 (3.2G)
    [36910] = 12 * G,       -- 泰坦神铁矿石 (12G)
    [41163] = 26 * G,       -- 泰坦神铁锭 (26G)
    [37663] = 95 * G,       -- 泰坦精钢锭 (95G)

    -- ===== 草药 =====
    [2447]  = 12 * S,       -- 宁神花
    [765]   = 15 * S,       -- 银叶草
    [2452]  = 40 * S,       -- 雨燕草
    [3818]  = 60 * S,       -- 枯叶草
    [13463] = 120 * S,      -- 梦叶草
    [13464] = 100 * S,      -- 黄金参
    [13465] = 140 * S,      -- 山鼠草
    [13466] = 160 * S,      -- 瘟疫花
    [13467] = 150 * S,      -- 冰盖草
    [13468] = 18 * G,       -- 黑莲花
    [22785] = 75 * S,       -- 魔草
    [22786] = 95 * S,       -- 梦露花
    [22789] = 160 * S,      -- 泰罗果
    [22793] = 220 * S,      -- 法力蓟
    [36901] = 120 * S,      -- 金苜蓿 (1.2G)
    [36904] = 110 * S,      -- 卷丹 (1.1G)
    [36907] = 130 * S,      -- 塔兰德拉的玫瑰 (1.3G)
    [36903] = 180 * S,      -- 蛇信草 (1.8G)
    [36905] = 260 * S,      -- 巫妖花 (2.6G)
    [36906] = 280 * S,      -- 冰棘草 (2.8G)
    [36908] = 35 * G,       -- 冰霜莲花 (35G)

    -- ===== 布料与裁缝 =====
    [2589]  = 8 * S,        -- 亚麻布
    [2592]  = 22 * S,       -- 毛料
    [4306]  = 28 * S,       -- 丝绸
    [4338]  = 45 * S,       -- 魔纹布
    [14047] = 65 * S,       -- 符文布
    [21877] = 45 * S,       -- 灵纹布
    [33470] = 80 * S,       -- 霜纹布 (0.8G)
    [41510] = 420 * S,      -- 霜纹布卷 (4.2G)
    [41511] = 14 * G,       -- 魔化霜纹布卷 (14G)
    [41594] = 55 * G,       -- 月影布 (55G)
    [41593] = 55 * G,       -- 乌纹布 (55G)
    [41595] = 55 * G,       -- 法纹布 (55G)

    -- ===== 皮革与毛皮 =====
    [2318]  = 12 * S,       -- 轻皮
    [2319]  = 25 * S,       -- 中皮
    [4234]  = 40 * S,       -- 重皮
    [4304]  = 55 * S,       -- 厚皮
    [8170]  = 85 * S,       -- 硬甲皮
    [21887] = 65 * S,       -- 结缔皮
    [33568] = 110 * S,      -- 北地皮 (1.1G)
    [38425] = 7 * G,        -- 厚北地皮 (7G)
    [44128] = 65 * G,       -- 极地毛皮 (65G)
    [38558] = 150 * S,      -- 蛛魔几丁质
    [38557] = 150 * S,      -- 冰虫鳞片
    [38561] = 180 * S,      -- 冰冷的龙鳞

    -- ===== 附魔材料 =====
    [10940] = 35 * S,       -- 奇异之尘
    [11083] = 65 * S,       -- 灵魂之尘
    [11137] = 80 * S,       -- 幻象之尘
    [11176] = 110 * S,      -- 梦境之尘
    [16204] = 140 * S,      -- 幻影之尘
    [22445] = 120 * S,      -- 奥法之尘
    [22446] = 5 * G,        -- 强效位面精华
    [22449] = 6 * G,        -- 大块棱光碎片
    [34054] = 200 * S,      -- 无限之尘 (2G)
    [34056] = 450 * S,      -- 次级宇宙精华 (4.5G)
    [34055] = 14 * G,       -- 强效宇宙精华 (14G)
    [34053] = 4 * G,        -- 小块梦境碎片 (4G)
    [34052] = 12 * G,       -- 梦境碎片 (12G)
    [34057] = 30 * G,       -- 深渊水晶 (30G)

    -- ===== 永恒元素与宝珠 =====
    [37700] = 120 * S,      -- 结晶空气
    [37701] = 80 * S,       -- 结晶土
    [37702] = 180 * S,      -- 结晶火焰
    [37704] = 90 * S,       -- 结晶生命
    [37703] = 110 * S,      -- 结晶暗影
    [37705] = 120 * S,      -- 结晶水
    [35623] = 14 * G,       -- 永恒空气
    [35624] = 9 * G,        -- 永恒之土
    [36860] = 20 * G,       -- 永恒火焰
    [35625] = 10 * G,       -- 永恒生命
    [35627] = 12 * G,       -- 永恒暗影
    [35622] = 14 * G,       -- 永恒之水
    [43102] = 35 * G,       -- 冰冻宝珠
    [45087] = 180 * G,      -- 符文宝珠
    [47556] = 320 * G,      -- 十字军宝珠
    [49908] = 650 * G,      -- 源生萨隆邪铁

    -- ===== WLK 原石与多彩宝石 =====
    [36918] = 35 * G,       -- 血玉石
    [36924] = 22 * G,       -- 天蓝石
    [36921] = 25 * G,       -- 秋色石
    [36930] = 25 * G,       -- 帝黄晶
    [36927] = 20 * G,       -- 森翠玉
    [36933] = 22 * G,       -- 曙光猫眼石
    [36919] = 130 * G,      -- 赤玉石（史诗红）
    [36925] = 80 * G,       -- 巨锆石（史诗蓝）
    [36922] = 105 * G,      -- 王者琥珀（史诗黄）
    [36931] = 100 * G,      -- 紫黄晶（史诗橙）
    [36928] = 85 * G,       -- 祖尔之眼（史诗绿）
    [36934] = 95 * G,       -- 恐惧石（史诗紫）
    [41266] = 45 * G,       -- 大地侵攻钻石
    [41334] = 45 * G,       -- 天焰钻石

    -- ===== 合剂、爆发药水与食物 =====
    [46377] = 25 * G,       -- 无尽怒气合剂
    [46376] = 25 * G,       -- 冰霜巨龙合剂
    [46379] = 24 * G,       -- 石血合剂
    [46378] = 22 * G,       -- 纯净魔精合剂
    [40211] = 450 * S,      -- 加速药水
    [40212] = 450 * S,      -- 狂野魔法药水
    [40093] = 400 * S,      -- 不灭药水
    [33447] = 180 * S,      -- 符文治疗药水
    [33448] = 180 * S,      -- 符文法力药水
    [43015] = 12 * G,       -- 鲜鱼宴
    [43000] = 250 * S,      -- 龙鳞鱼片
    [42999] = 250 * S,      -- 焦烤龙鳞鱼
    [40195] = 180 * S,      -- 侏儒油
    [44493] = 260 * G,      -- 附魔武器 - 狂暴 卷轴

    -- ===== 背包容器 =====
    [21841] = 12 * G,       -- 灵纹布包 (16格)
    [41599] = 35 * G,       -- 霜纹包 (20格)
    [41600] = 160 * G,      -- 冰川背包 (22格)
}

-- 刚需常驻物品清单（{ entry, stackChoices }），每轮优先保底在架 StapleMinStacks~StapleMaxStacks 组
AHBot.StaplesList = {
    -- 矿与锭
    { 36909, { 5, 10, 20 } },  -- 钴矿石
    { 36912, { 10, 20 } },     -- 萨隆邪铁矿石
    { 36910, { 5, 10, 20 } },  -- 泰坦神铁矿石
    { 36916, { 5, 10, 20 } },  -- 钴锭
    { 36913, { 10, 20 } },     -- 萨隆邪铁锭
    { 41163, { 2, 5, 10 } },   -- 泰坦神铁锭
    { 37663, { 1, 2, 4 } },    -- 泰坦精钢锭
    -- 草药
    { 36901, { 10, 20 } },     -- 金苜蓿
    { 36904, { 10, 20 } },     -- 卷丹
    { 36907, { 10, 20 } },     -- 塔兰德拉的玫瑰
    { 36903, { 10, 20 } },     -- 蛇信草
    { 36905, { 10, 20 } },     -- 巫妖花
    { 36906, { 10, 20 } },     -- 冰棘草
    { 36908, { 1, 2, 5 } },    -- 冰霜莲花
    -- 布与皮
    { 33470, { 20 } },         -- 霜纹布
    { 41510, { 5, 10 } },      -- 霜纹布卷
    { 33568, { 10, 20 } },     -- 北地皮
    { 38425, { 5, 10 } },      -- 厚北地皮
    { 44128, { 1, 2, 4 } },    -- 极地毛皮
    -- 附魔
    { 34054, { 10, 20 } },     -- 无限之尘
    { 34055, { 3, 5, 10 } },   -- 强效宇宙精华
    { 34052, { 2, 5, 10 } },   -- 梦境碎片
    { 34057, { 1, 2, 5 } },    -- 深渊水晶
    -- 永恒与宝珠
    { 36860, { 1, 3, 5 } },    -- 永恒火焰
    { 35622, { 1, 3, 5 } },    -- 永恒之水
    { 35623, { 1, 3, 5 } },    -- 永恒空气
    { 35624, { 1, 3, 5 } },    -- 永恒之土
    { 35625, { 1, 3, 5 } },    -- 永恒生命
    { 35627, { 1, 3, 5 } },    -- 永恒暗影
    { 43102, { 1, 2, 5 } },    -- 冰冻宝珠
    { 45087, { 1, 2 } },       -- 符文宝珠
    { 47556, { 1, 2 } },       -- 十字军宝珠
    { 49908, { 1, 2 } },       -- 源生萨隆邪铁
    -- 宝石
    { 36919, { 1, 2 } },       -- 赤玉石
    { 36925, { 1, 2 } },       -- 巨锆石
    { 36922, { 1, 2 } },       -- 王者琥珀
    { 36931, { 1, 2 } },       -- 紫黄晶
    { 36928, { 1, 2 } },       -- 祖尔之眼
    { 36934, { 1, 2 } },       -- 恐惧石
    { 41266, { 1 } },          -- 大地侵攻钻石
    { 41334, { 1 } },          -- 天焰钻石
    -- 消耗品与背包
    { 46377, { 1, 2, 5 } },    -- 无尽怒气合剂
    { 46376, { 1, 2, 5 } },    -- 冰霜巨龙合剂
    { 46379, { 1, 2, 5 } },    -- 石血合剂
    { 46378, { 1, 2, 5 } },    -- 纯净魔精合剂
    { 40211, { 5, 10 } },      -- 加速药水
    { 40212, { 5, 10 } },      -- 狂野魔法药水
    { 40093, { 5, 10 } },      -- 不灭药水
    { 33447, { 5, 10, 20 } },  -- 符文治疗药水
    { 33448, { 5, 10, 20 } },  -- 符文法力药水
    { 43015, { 2, 5, 10 } },   -- 鲜鱼宴
    { 21841, { 1 } },          -- 灵纹布包
    { 41599, { 1 } },          -- 霜纹包
    { 41600, { 1 } },          -- 冰川背包
}

-- 时代装等基数（铜）
local function EraBasePrice(iLvl)
    if iLvl <= 20 then
        return math.max(5 * S, iLvl * 150)              -- 5s ~ 30s
    elseif iLvl <= 45 then
        return 30 * S + (iLvl - 20) * 600               -- 30s ~ 1.8G
    elseif iLvl <= 65 then
        return 180 * S + (iLvl - 45) * 1800             -- 1.8G ~ 5.4G
    elseif iLvl <= 115 then
        return 540 * S + (iLvl - 65) * 3200             -- 5.4G ~ 21.4G (TBC)
    elseif iLvl <= 187 then
        return 21 * G + (iLvl - 115) * 6500             -- 21G ~ 68G (WLK 升级/5人本)
    elseif iLvl <= 219 then
        return 68 * G + (iLvl - 187) * 28000            -- 68G ~ 158G (Naxx/Uld)
    else
        return 158 * G + (iLvl - 219) * 85000           -- 158G ~ 540G (ToC/ICC 装绑)
    end
end

local QUALITY_MULT = {
    [0] = 0.25,   -- 粗糙(灰)
    [1] = 0.70,   -- 普通(白)
    [2] = 1.15,   -- 优秀(绿)
    [3] = 2.60,   -- 精良(蓝)
    [4] = 7.50,   -- 史诗(紫)
}

local function CategoryMultiplier(class, subclass, stackable)
    if class == 2 then return 1.35 end                  -- 武器
    if class == 4 then return 1.05 end                  -- 护甲
    if class == 1 then return 1.25 end                  -- 背包容器
    if class == 3 then return 0.90 end                  -- 宝石
    if class == 16 then return 0.55 end                 -- 雕文
    if class == 9 then return 0.95 end                  -- 图纸配方
    if class == 0 then                                  -- 消耗品
        if subclass == 3 then return 0.60 end           -- 合剂
        if stackable and stackable >= 5 then return 0.14 end
        return 0.25
    end
    if class == 7 then                                  -- 商业材料
        if stackable and stackable >= 10 then return 0.08 end
        return 0.35
    end
    return 0.50
end

-- 将铜价按真实玩家习惯取整，观感自然
function AHBot.RoundPrice(copper)
    copper = math.floor(copper + 0.5)
    if copper < 10 then return 10 end
    if copper >= 100 * G then
        return math.floor((copper + 5000) / G) * G
    elseif copper >= 10 * G then
        return math.floor((copper + 500) / (10 * S)) * (10 * S)
    elseif copper >= 1 * G then
        return math.floor((copper + 50) / S) * S
    else
        return math.floor((copper + 5) / 10) * 10
    end
end

-- 格式化铜币为可读的 金/银/铜 字符串
function AHBot.FormatMoney(copper)
    copper = math.max(0, math.floor(copper + 0.5))
    local g = math.floor(copper / G)
    local s = math.floor((copper % G) / S)
    local c = copper % S
    if g > 0 then
        return string.format("%d金%02d银", g, s)
    elseif s > 0 then
        return string.format("%d银%02d铜", s, c)
    else
        return string.format("%d铜", c)
    end
end

-- 计算单个物品的基准单价（返回 basePrice, sourceTag）
-- forBuying=true 时对 NPC 无限出售商品强制套用 0.85x 买价封顶，防 NPC 倒卖刷金
function AHBot.GetBaseUnitPrice(item, forBuying)
    if not item then return 100, "默认" end
    local entry = item.entry
    local sellPrice = item.sellPrice or 0
    local buyPrice = item.buyPrice or 0
    local buyCount = item.buyCount or 1
    if buyCount < 1 then buyCount = 1 end

    local basePrice
    local sourceTag

    local anchor = AHBot.AnchorPrices[entry]
    if anchor then
        basePrice = anchor
        sourceTag = "WLK锚定价表"
    else
        local iLvl = item.itemLevel or 1
        local quality = item.quality or 1
        local qMult = QUALITY_MULT[quality] or 1.0
        local cMult = CategoryMultiplier(item.class or 0, item.subclass or 0, item.stackable or 1)
        local formulaPrice = math.floor(EraBasePrice(iLvl) * qMult * cMult)
        local vendorFloor = math.floor(sellPrice * (AHBot.Config.PlayerBuy.MinReferenceVendorMult or 2.5))
        basePrice = math.max(50, formulaPrice, vendorFloor)
        sourceTag = "装等品质公式"
    end

    -- NPC 商人无限出售物品封顶保护
    local vendorSet = AHBot.VendorItems
    if vendorSet and vendorSet[entry] and buyPrice > 0 then
        local npcUnitBuy = math.max(1, math.floor(buyPrice / buyCount))
        local cap = forBuying and math.floor(npcUnitBuy * 0.85) or math.floor(npcUnitBuy * 1.15)
        if basePrice > cap then
            basePrice = math.max(10, cap)
            sourceTag = "NPC商人封顶"
        end
    end

    return basePrice, sourceTag
end

-- 计算机器人上架价格（返回 startBid, buyout, unitBase）
function AHBot.ComputeListingPrices(item, count, forceMult)
    count = math.max(1, count or 1)
    local unitBase = AHBot.GetBaseUnitPrice(item, false)
    local cfg = AHBot.Config
    local minM = cfg.ListPriceMinMult or 1.00
    local maxM = cfg.ListPriceMaxMult or 1.30
    local mult = forceMult or (minM + math.random() * (maxM - minM))

    local unitBuyout = unitBase * mult
    -- 严防买机器人货直接卖商店刷金：单价至少为卖店价 × 1.25
    local minSafeUnit = math.floor((item.sellPrice or 0) * 1.25) + 10
    if unitBuyout < minSafeUnit then
        unitBuyout = minSafeUnit
    end

    local buyout = AHBot.RoundPrice(unitBuyout * count)
    if buyout < 20 then buyout = 20 end

    local bidMin = cfg.BidStartMinRatio or 0.78
    local bidMax = cfg.BidStartMaxRatio or 0.92
    local startBid = AHBot.RoundPrice(buyout * (bidMin + math.random() * (bidMax - bidMin)))
    if startBid < 10 then startBid = 10 end
    if startBid > buyout then startBid = buyout end

    return startBid, buyout, unitBase
end

-- 评估玩家上架商品的收购概率
-- 返回：bandName, chance(0..1), ratio, refUnitPrice, maxRatio, sourceTag
function AHBot.EvaluatePlayerAuction(item, playerUnitPrice, lowestBotUnitPrice)
    local pb = AHBot.Config.PlayerBuy
    local refUnit, sourceTag = AHBot.GetBaseUnitPrice(item, true)

    -- 买卖点差防倒卖：若同拍卖行已有更便宜的机器人货，收购参考价受机器人最低价约束
    if lowestBotUnitPrice and lowestBotUnitPrice > 0 then
        local botCap = math.floor(lowestBotUnitPrice * 0.95)
        if playerUnitPrice > lowestBotUnitPrice then
            -- 比拍卖行里机器人挂的现价还贵，明显高估，直接按机器人最低价压低参考线
            if botCap < refUnit then
                refUnit = math.max(10, botCap)
                sourceTag = sourceTag .. "+市价锚定"
            end
        end
    end

    if refUnit < 1 then refUnit = 1 end
    local ratio = playerUnitPrice / refUnit

    local rInstant = pb.InstantBuyMaxRatio or 0.85
    local rNormal  = pb.NormalBuyMaxRatio or 1.15
    local rMax     = pb.OverpriceMaxRatio or 1.40
    if (item.quality or 1) >= 4 then
        rMax = rMax + (pb.EpicOverpriceBonus or 0.20)
    end

    -- 额外防倒卖护栏：如果玩家定价高于机器人当前最低现价的 1.02 倍，绝不收购（防买机器人货加价卖回）
    if lowestBotUnitPrice and lowestBotUnitPrice > 0 and playerUnitPrice > lowestBotUnitPrice * 1.02 then
        return "高于在售机器人价(拒收)", 0.0, ratio, refUnit, rMax, sourceTag
    end

    if ratio <= rInstant then
        return "低价秒买区", 0.95, ratio, refUnit, rMax, sourceTag
    elseif ratio <= rNormal then
        return "正常市场区", 0.50, ratio, refUnit, rMax, sourceTag
    elseif ratio <= rMax then
        local span = math.max(0.01, rMax - rNormal)
        local t = (ratio - rNormal) / span
        local chance = 0.20 - t * 0.15   -- 从 20% 线性衰减至 5%
        return "偏贵博弈区", chance, ratio, refUnit, rMax, sourceTag
    else
        return "高价拒收区", 0.0, ratio, refUnit, rMax, sourceTag
    end
end
