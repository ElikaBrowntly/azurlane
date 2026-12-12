local extension = Package:new("yyfy_gamemodes", Package.SpecialPack)
extension.extensionName = "hidden-clouds"
extension:loadSkillSkelsByPath("./packages/hidden-clouds/pkg/gamemodes/rule_skills")
-- 双阴国战自带的规则/标记技能（不再依赖 hegemony 拓展包）
extension:loadSkillSkelsByPath("./packages/hidden-clouds/pkg/gamemodes/heg_skills")

-- 麻将模式占位牌包（具体牌面由作者后续补充）
-- 注意：它已改到拓展的 init.lua 中随拓展一起安装，否则不会被登记到
-- Fk.pkg2ext 里，客户端打包检查会把它当成“服务器未提供的卡牌扩展”。

local heg_mode = require "packages.hidden-clouds.pkg.gamemodes.new_hegemony_mode"
extension:addGameMode(heg_mode)

local yyfy_mahjong_mode = require "packages.hidden-clouds.pkg.gamemodes.yyfy_mahjong_mode"
extension:addGameMode(yyfy_mahjong_mode)

Fk:loadTranslationTable{
  ["yyfy_gamemodes"] = "夜隐浮云",
}

return extension
