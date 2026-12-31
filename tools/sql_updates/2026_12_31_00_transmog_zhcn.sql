-- Polished Simplified Chinese localization for mod-transmog NPC, menus, help texts, and mobile quick actions.
-- Runs after upstream 2026_12_11_set_disclaimer_boss_whisper.sql; fully idempotent.
SET NAMES utf8mb4;

-- 1. Transmogrifier NPCs (190010 summoned by Super Hearthstone, 190011 portable pet template)
REPLACE INTO `creature_template_locale` (`entry`, `locale`, `Name`, `Title`) VALUES
(190010, 'zhCN', '随身幻化师', '幻化大师'),
(190011, 'zhCN', '随身幻化师', '幻化大师');

-- 2. Help texts (npc_text 601083 = transmog guide, 601084 = set guide)
REPLACE INTO `npc_text_locale` (`ID`, `Locale`, `Text0_0`) VALUES
(601083, 'zhCN', '幻化功能可以让你在不改变装备属性的前提下，自由更换已装备武器与护甲的外观。\r\n幻化所涉及的装备将与你绑定，且无法退还或交易。\r\n点击「刷新菜单」可实时更新当前装备图标与幻化费用。\r\n\r\n开启外观收藏衣柜后，你穿戴过、任务奖励获得、出售给商人或通过「一键收录背包外观」收录的装备外观，都会永久解锁到账号衣柜中，无需长期占用背包。\r\n\r\n规则说明：\r\n- 仅护甲与武器支持幻化（枪械、弓、弩可互相幻化；鱼竿无法幻化）。\r\n- 可在服务端 App「设置 → 模块 → 幻化」中自由调整跨护甲、跨主副手、橙装、白灰装、职业/种族/等级限制及费用倍率。\r\n- 幻化效果在你持有该装备期间始终生效；若将装备存入公会银行或邮寄给他人，幻化会被自动清除。\r\n- 随时可以在幻化师处免费移除单件或全部装备的幻化。'),
(601084, 'zhCN', '你可以保存自定义的幻化套装方案。\r\n\r\n保存方法：先将身上装备逐件幻化为你满意的外观，然后进入「管理幻化套装 → 保存当前套装」，确认列表后输入套装名称即可保存。\r\n\r\n使用方法：在「管理幻化套装」中点选已保存的套装，再点击「应用此套装」即可一键套用。\r\n注意：套用套装时会按当前服务器的幻化规则校验并扣除对应费用，旧的幻化效果将被覆盖。\r\n\r\n删除方法：进入对应套装页面，点击「删除此套装」即可。');

-- 3. New mobile quick-action strings (IDs 90-94): base English + zhCN locale
REPLACE INTO `module_string` (`module`, `id`, `string`) VALUES
('mod-transmog', 90, 'Claim all bag appearances'),
('mod-transmog', 91, 'This will scan your backpack and bags, bind all eligible uncollected armor and weapons to you, and unlock their appearances in your account collection.\n\nDo you wish to continue?'),
('mod-transmog', 92, 'Dismiss portable transmogrifier'),
('mod-transmog', 93, 'Dismiss the portable transmogrifier now? You can summon it again anytime from your Hearthstone.'),
('mod-transmog', 94, 'Farewell! Summon me again whenever you wish to change your look.');

-- 4. Polished zhCN strings for mod-transmog menus, prompts, feedback, and mobile quick actions
REPLACE INTO `module_string_locale` (`module`, `id`, `locale`, `string`) VALUES
('mod-transmog',  1, 'zhCN', '装备幻化成功！'),
('mod-transmog',  2, 'zhCN', '该装备槽位为空。'),
('mod-transmog',  3, 'zhCN', '所选外观物品无效。'),
('mod-transmog',  4, 'zhCN', '源外观物品不存在。'),
('mod-transmog',  5, 'zhCN', '目标装备不存在。'),
('mod-transmog',  6, 'zhCN', '所选装备无法进行此项幻化。'),
('mod-transmog',  7, 'zhCN', '你的金币不足。'),
('mod-transmog',  8, 'zhCN', '你的幻化代币不足。'),
('mod-transmog',  9, 'zhCN', '已移除装备的幻化外观。'),
('mod-transmog', 10, 'zhCN', '未发现可移除的幻化外观。'),
('mod-transmog', 11, 'zhCN', '输入的套装名称无效。'),
('mod-transmog', 12, 'zhCN', '已开启幻化外观显示，重新登录或切换地图后生效。'),
('mod-transmog', 13, 'zhCN', '已隐藏所有幻化外观显示，重新登录或切换地图后生效。'),
('mod-transmog', 14, 'zhCN', '所选物品不适合用于幻化。'),
('mod-transmog', 15, 'zhCN', '所选物品无法用于目标玩家的幻化。'),
('mod-transmog', 16, 'zhCN', '正在同步幻化外观衣柜...'),
('mod-transmog', 17, 'zhCN', '幻化外观同步完成。'),
('mod-transmog', 18, 'zhCN', '幻化师将切换为商人预览界面（外观过多时可能受客户端上限影响）。'),
('mod-transmog', 19, 'zhCN', '幻化师已切换为对话列表模式。'),
('mod-transmog', 20, 'zhCN', '幻化功能是如何运作的？'),
('mod-transmog', 21, 'zhCN', '管理幻化套装'),
('mod-transmog', 22, 'zhCN', '移除全部装备幻化'),
('mod-transmog', 23, 'zhCN', '确定要免费清除身上所有已装备物品的幻化外观吗？'),
('mod-transmog', 24, 'zhCN', '刷新菜单'),
('mod-transmog', 25, 'zhCN', '幻化套装是如何运作的？'),
('mod-transmog', 26, 'zhCN', '保存当前套装'),
('mod-transmog', 27, 'zhCN', '返回上一级'),
('mod-transmog', 28, 'zhCN', '应用此套装'),
('mod-transmog', 29, 'zhCN', '应用此套装将使对应装备与你绑定，且无法退还或交易。\n是否继续？\n\n'),
('mod-transmog', 30, 'zhCN', '删除此套装'),
('mod-transmog', 31, 'zhCN', '确定要删除套装：'),
('mod-transmog', 32, 'zhCN', '请输入套装名称'),
('mod-transmog', 33, 'zhCN', '搜索外观...（支持中文名）'),
('mod-transmog', 34, 'zhCN', '当前搜索：'),
('mod-transmog', 35, 'zhCN', '请输入要搜索的装备名称关键词（留空清除筛选）：'),
('mod-transmog', 36, 'zhCN', '你将隐藏此槽位的装备外观。\n是否继续？\n\n'),
('mod-transmog', 37, 'zhCN', '隐藏该部位外观'),
('mod-transmog', 38, 'zhCN', '确定要免费移除该部位的幻化外观吗？'),
('mod-transmog', 39, 'zhCN', '使用此外观幻化将使装备与你绑定，且无法退还或交易。\n是否继续？\n\n'),
('mod-transmog', 40, 'zhCN', '上一页'),
('mod-transmog', 41, 'zhCN', '下一页'),
('mod-transmog', 42, 'zhCN', '已永久收录至你的账号外观衣柜。'),
('mod-transmog', 43, 'zhCN', '幻化后物品提示中暂不显示套装效果，但套装加成依然完全生效。\n如不再提醒，可输入 |cFFFFFFFF.transmog disclaimer off|r。'),
('mod-transmog', 44, 'zhCN', '已开启套装加成提示。'),
('mod-transmog', 45, 'zhCN', '已关闭套装加成提示。'),
('mod-transmog', 81, 'zhCN', '无法收录外观：服务器当前未开启外观收藏衣柜系统。'),
('mod-transmog', 86, 'zhCN', '已从背包收录 {} 件新外观至账号衣柜！'),
('mod-transmog', 87, 'zhCN', '背包中没有可收录的新外观。'),
('mod-transmog', 88, 'zhCN', '你已经收集了该装备的外观。'),
('mod-transmog', 90, 'zhCN', '一键收录背包外观'),
('mod-transmog', 91, 'zhCN', '将扫描行囊与全部背包中可装备且尚未收集的武器和护甲，使其与你绑定并永久收录至账号外观衣柜。\n（已收集或不可装备的物品不会被改动）\n\n是否继续？'),
('mod-transmog', 92, 'zhCN', '解散随身幻化师'),
('mod-transmog', 93, 'zhCN', '确定现在送走随身幻化师吗？需要时可随时通过超级炉石重新召唤。'),
('mod-transmog', 94, 'zhCN', '后会有期！需要更换外观时随时召唤我。');

-- 5. Fallback vendor helper items zhCN localization
REPLACE INTO `item_template_locale` (`ID`, `locale`, `Name`, `Description`) VALUES
(57575, 'zhCN', '隐藏该部位外观', '隐藏当前装备槽位的外观。'),
(57576, 'zhCN', '清除当前幻化', '移除当前装备槽位的幻化外观。');
