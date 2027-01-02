-- =============================================================================
-- AzerothDroid AHBot (mod-ale Lua 5.2) - 默认配置与三档库存预设
-- 由 01_ahbot_overrides.lua 覆盖应用界面中的用户设置；也可直接 .reload ale 热重载
-- =============================================================================

AHBot = AHBot or {}

-- 三档规模预设（与安卓端「设置 -> 拍卖行」三档一一对应）
AHBot.Tiers = {
    light = {
        Name               = "轻量档",
        MinItems           = 800,
        MaxItems           = 1200,
        RefreshIntervalSec = 300,   -- 每 5 分钟一轮
        PostMin            = 80,
        PostMax            = 100,
        TrimMin            = 60,
        TrimMax            = 80,
        BurstBatchSize     = 80,    -- 冷启动每 8 秒批量上架 80 件（柔化手机瞬时 CPU/写库尖峰）
        BurstIntervalSec   = 8,
        StapleMinStacks    = 2,
        StapleMaxStacks    = 4,
    },
    standard = {
        Name               = "标准活跃档",
        MinItems           = 2500,
        MaxItems           = 3500,
        RefreshIntervalSec = 180,   -- 每 3 分钟一轮
        PostMin            = 150,
        PostMax            = 250,
        TrimMin            = 100,
        TrimMax            = 180,
        BurstBatchSize     = 100,   -- 冷启动每 8 秒批量上架 100 件（柔化手机瞬时 CPU/写库尖峰）
        BurstIntervalSec   = 8,
        StapleMinStacks    = 3,
        StapleMaxStacks    = 6,
    },
    mega = {
        Name               = "大服满仓档",
        MinItems           = 4500,
        MaxItems           = 6000,
        RefreshIntervalSec = 120,   -- 每 2 分钟一轮
        PostMin            = 300,
        PostMax            = 400,
        TrimMin            = 200,
        TrimMax            = 300,
        BurstBatchSize     = 120,   -- 冷启动每 8 秒批量上架 120 件（柔化手机瞬时 CPU/写库尖峰）
        BurstIntervalSec   = 8,
        StapleMinStacks    = 4,
        StapleMaxStacks    = 8,
    },
}

AHBot.Config = {
    Enabled                = true,
    Tier                   = "standard",   -- "light" | "standard" | "mega"

    -- 阵营与性能节流
    ActiveFactionOnly      = true,         -- 仅对有真人角色的阵营铺大仓；未建号阵营不白占库存
    NeutralHouseScale      = 0.25,         -- 分阵营模式下中立拍卖行占比（25%）
    PauseWhenNoRealPlayer  = true,         -- 无真人玩家在线时暂停日常刷新与扫单
    DeferInInstance        = true,         -- 有真人在副本/团本/战场中时延后大批量轮换，避免打本波动
    StaplesResident        = true,         -- 刚需物资多组常驻 + 阶梯价
    PlayerLevelBiasRatio   = 0.45,         -- 45% 随机补货向在线真人等级 ±10 级倾斜

    -- 机器人上架价格与时长
    DurationMinHours       = 4,
    DurationMaxHours       = 12,
    ListPriceMinMult       = 1.00,         -- 默认 1.00x ~ 1.30x（卖方点差，防倒卖机器人货）
    ListPriceMaxMult       = 1.30,
    BidStartMinRatio       = 0.78,         -- 起拍价占一口价比例
    BidStartMaxRatio       = 0.92,

    -- 随机货池分类配比（合计 100）
    CategoryWeights = {
        trade      = 35,   -- 商业材料（矿/草/布/皮/附魔/元素）
        consumable = 20,   -- 消耗品（合剂/药水/食物/卷轴）
        equipment  = 25,   -- 装绑装备（绿/蓝/紫武器与护甲）
        gem_glyph  = 15,   -- 宝石与雕文
        other      = 5,    -- 背包容器与专业图纸
    },

    -- 机器人收购玩家商品配置
    PlayerBuy = {
        Enabled                = true,
        ScanIntervalSec        = 120,      -- 每 2 分钟扫描一次玩家挂单
        MinWaitSec             = 180,      -- 上架后至少等待 3 分钟再评估买入
        InstantGoldMail        = true,     -- true = 成交金币立即到账，false = 原版 1 小时延迟

        -- 四段价格区间（相对物品基准单价 BaseUnitPrice）
        InstantBuyMaxRatio     = 0.85,     -- <= 0.85x : 95% 概率当轮秒买
        NormalBuyMaxRatio      = 1.15,     -- 0.85~1.15: 50% 概率逐轮买入
        OverpriceMaxRatio      = 1.40,     -- 1.15~1.40: 20% 线性衰减至 5%；超过则拒收
        EpicOverpriceBonus     = 0.20,     -- 史诗紫装自动放宽最高可卖上限 +0.20x

        AllowBidOnlyBuy        = true,     -- 允许收购仅设起拍价（无一口价）的玩家商品
        BuyPoorQuality         = false,    -- 是否收购灰色垃圾装
        DailyBudgetGold        = 50000,    -- 每日收购防刷金上限（金币）
        MinReferenceVendorMult = 2.5,      -- 基准价不低于卖店价 × 2.5
    },
}

-- 将当前 Tier 预设参数展开到 AHBot.ActiveTier
function AHBot.ResolveActiveTier()
    local tierKey = AHBot.Config.Tier or "standard"
    local preset = AHBot.Tiers[tierKey] or AHBot.Tiers.standard
    AHBot.ActiveTier = preset
    return preset
end

-- 供 01_ahbot_overrides.lua 调用，安全合并安卓设置界面的选项
function AHBot.ApplyOverrides(ov)
    if type(ov) ~= "table" then
        AHBot.ResolveActiveTier()
        return
    end
    local cfg = AHBot.Config
    if ov.Enabled ~= nil then cfg.Enabled = (ov.Enabled == true) end
    if type(ov.Tier) == "string" and AHBot.Tiers[ov.Tier] then cfg.Tier = ov.Tier end
    if ov.ActiveFactionOnly ~= nil then cfg.ActiveFactionOnly = (ov.ActiveFactionOnly == true) end
    if ov.PauseWhenNoRealPlayer ~= nil then cfg.PauseWhenNoRealPlayer = (ov.PauseWhenNoRealPlayer == true) end
    if ov.DeferInInstance ~= nil then cfg.DeferInInstance = (ov.DeferInInstance == true) end
    if ov.StaplesResident ~= nil then cfg.StaplesResident = (ov.StaplesResident == true) end
    if type(ov.ListPriceMinMult) == "number" then cfg.ListPriceMinMult = ov.ListPriceMinMult end
    if type(ov.ListPriceMaxMult) == "number" then cfg.ListPriceMaxMult = ov.ListPriceMaxMult end

    if type(ov.PlayerBuy) == "table" then
        local pb = cfg.PlayerBuy
        local src = ov.PlayerBuy
        if src.Enabled ~= nil then pb.Enabled = (src.Enabled == true) end
        if src.InstantGoldMail ~= nil then pb.InstantGoldMail = (src.InstantGoldMail == true) end
        if type(src.MinWaitSec) == "number" then pb.MinWaitSec = src.MinWaitSec end
        if type(src.InstantBuyMaxRatio) == "number" then pb.InstantBuyMaxRatio = src.InstantBuyMaxRatio end
        if type(src.NormalBuyMaxRatio) == "number" then pb.NormalBuyMaxRatio = src.NormalBuyMaxRatio end
        if type(src.OverpriceMaxRatio) == "number" then pb.OverpriceMaxRatio = src.OverpriceMaxRatio end
        if src.AllowBidOnlyBuy ~= nil then pb.AllowBidOnlyBuy = (src.AllowBidOnlyBuy == true) end
        if src.BuyPoorQuality ~= nil then pb.BuyPoorQuality = (src.BuyPoorQuality == true) end
    end

    if cfg.ListPriceMaxMult < cfg.ListPriceMinMult then
        cfg.ListPriceMaxMult = cfg.ListPriceMinMult
    end
    local pb = cfg.PlayerBuy
    if pb.NormalBuyMaxRatio < pb.InstantBuyMaxRatio then
        pb.NormalBuyMaxRatio = pb.InstantBuyMaxRatio
    end
    if pb.OverpriceMaxRatio < pb.NormalBuyMaxRatio then
        pb.OverpriceMaxRatio = pb.NormalBuyMaxRatio
    end

    AHBot.ResolveActiveTier()
end

AHBot.ResolveActiveTier()
