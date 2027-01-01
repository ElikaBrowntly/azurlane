-- SPDX-License-Identifier: GPL-3.0-or-later
local extension = Package:new("yyfy_mahjong_girls")
extension.extensionName = "hidden-clouds"
extension:loadSkillSkelsByPath("./packages/hidden-clouds/pkg/mahjong_girls/skills")

local sunquan = General:new(extension, "yyfy_mj__sunquan", "wu", 4)
sunquan:addSkills { "yyfy_mj_zhiheng" }

local saki = General:new(extension, "yyfy_mj__MiyanagaSaki", "qun", 3, 3, General.Female)
saki:addSkills { "yyfy_mj_rinshan" }

Fk:loadTranslationTable {
  ["yyfy_mahjong_girls"] = "天才麻将少女",
  ["yyfy_mj"] = "天麻",
  ["yyfy_mj__sunquan"] = "孙权",
  ["yyfy_mj__MiyanagaSaki"] = "宫永咲",
  ["yyfy_mj_zhiheng"] = "制衡",
  [":yyfy_mj_zhiheng"] = "你的回合限1次，你可弃置1张牌，然后摸1张牌。",
  ["#yyfy_mj_zhiheng"] = "制衡：可弃一张牌再摸一张（可被荣和），取消则保留手牌",
  ["#yyfy_mj_exchange_or_discard"] = "点选手牌，再点同一张打出；可先开启制衡",
  ["yyfy_mj_rinshan"] = "岭上开花",
  [":yyfy_mj_rinshan"] = "你的初始手牌必定包含一组暗刻；你的杠不破坏门前清；若你已听牌，你<a href='yyfy_mj_rinshan_note'>必定可以</a>岭上开花。",
  ["yyfy_mj_rinshan_note"] = "开杠时无论摸到什么牌，都可以视为岭上开花自摸",
  ["#yyfy_mj_rinshan"] = "岭上开花：是否将岭上牌视为 %arg 自摸？",
  ["#yyfy_mj_pick"] = "选择本场武将（可重复）：孙权 · 制衡／宫永咲 · 岭上开花",
  ["#yyfy_mj_exchange"] = "%arg 发动制衡，弃出 %arg2，仅可荣和",
}
return extension
