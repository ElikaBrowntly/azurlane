local contribution = require "packages.hidden-clouds.pkg.contribution"
local contribution2 = require "packages.hidden-clouds.pkg.contribution2"
local lan = require "packages.hidden-clouds.pkg.lanwanle"
local fate = require "packages.hidden-clouds.pkg.fate"
local RoyalNavy = require "packages.hidden-clouds.pkg.RoyalNavy"
local SakuraEmpire = require "packages.hidden-clouds.pkg.SakuraEmpire"
local mahjong_girls = require "packages.hidden-clouds.pkg.mahjong_girls"
local EagleUnion = require "packages.hidden-clouds.pkg.EagleUnion"
local yyfy_token = require "packages.hidden-clouds.pkg.yyfy_token"
local yugioh = require "packages.hidden-clouds.pkg.yugioh"
local skin = require "packages.hidden-clouds.pkg.hidden-clouds_skin"
local modes = require "packages.hidden-clouds.pkg.gamemodes"
-- 麻将占位牌包：必须作为本拓展的包一起返回，才能被登记到 Fk.pkg2ext。
-- 否则客户端的打包检查会把它当成“服务器未提供的卡牌扩展”而报错。
local mahjong_tiles = require "packages.hidden-clouds.pkg.gamemodes.yyfy_mahjong_tiles"

-- 自定义势力的注册：命运（fate）小包与“萌”势力一样，让神/魔将也能选到这些势力。
local fateKingdoms = {
  "yyfy_moon", "yyfy_Saber", "yyfy_Archer", "yyfy_Lancer", "yyfy_Rider",
  "yyfy_Caster", "yyfy_Assassin", "yyfy_Berserker", "yyfy_Foreigner", "yyfy_MoonCancer",
}

-- “萌”势力：服务器上有 moepack 时沿用它的 "moe"，否则使用本拓展自带的 "yyfy_moe"。
-- 两种情况都把势力注册进神/魔势力表，保证神将、魔将可以选到“萌”。
local moeKingdom = require "packages.hidden-clouds.moe_kingdom"
local moeKingdoms = { "yyfy_moe" }
if moeKingdom.name == "moe" then
  table.insert(moeKingdoms, 1, "moe")
end

Fk:loadTranslationTable {
  ["moe"] = "萌",
  ["yyfy_moe"] = "萌",
}

for _, godLike in ipairs({ "god", "evil" }) do
  Fk:appendKingdomMap(godLike, fateKingdoms)
  Fk:appendKingdomMap(godLike, moeKingdoms)
end

-- 本包有部分武将借用了其它拓展的技能（例如烂邓艾的「骤袭」来自 tenyear、部分武将用 ol/mobile 的技能）。
-- 如果服务器/客户端没有加载那个拓展，技能名会残留在武将的技能列表里：
--   * 客户端打开武将详情页时 Fk.skill_skels[name] 为 nil，直接报错、页面打不开；
--   * 开局给武将附加技能时也可能拿到 nil。
-- 等所有拓展加载完（postLoad）后，把本包武将身上“实际不存在的技能”清理掉；
-- 对应拓展存在时保持不变。这样少了谁也不会崩，只是少一个技能。
if Fk.addPostLoadFunc then
  Fk:addPostLoadFunc(function()
    for _, general in pairs(Fk.generals or {}) do
      if general.package and general.package.extensionName == "hidden-clouds" then
        local function exists(name)
          return Fk.skill_skels[name] ~= nil
        end
        general.all_skills = table.filter(general.all_skills or {}, function(e)
          return exists(e[1])
        end)
        general.other_skills = table.filter(general.other_skills or {}, exists)
        general.related_other_skills = table.filter(general.related_other_skills or {}, exists)
      end
    end
  end)
end

return {
  mahjong_tiles,
  contribution,
  contribution2,
  lan,
  fate,
  yugioh,
  RoyalNavy,
  SakuraEmpire,
  mahjong_girls,
  EagleUnion,
  yyfy_token,
  skin,
  modes
}
