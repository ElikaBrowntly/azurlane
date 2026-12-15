local ok, U = pcall(require, "packages.glory_days.utility")

local extension = Package:new("contribution2")
extension.extensionName = "hidden-clouds"
extension:loadSkillSkelsByPath("./packages/hidden-clouds/pkg/contribution2/skills")

-- 势力名：服务器有萌包（moepack）时用 "moe"，否则用本拓展自带的 "yyfy_moe"
local moe = require("packages.hidden-clouds.moe_kingdom").name

local Robbins = General:new(extension, "yyfy__Robbins", "west", 3)
Robbins:addSkills { "yyfy_plan", "yyfy_organize", "yyfy_lead", "yyfy_motivate", "yyfy_control", "yyfy_coordinate" }
Fk:loadTranslationTable
{
  ["yyfy"] = "",
  ["contribution2"] = "投稿 2",
  ["yyfy__Robbins"] = "罗宾斯",
  ["#yyfy__Robbins"] = "管理学大师",
  ["designer:yyfy__Robbins"] = "夜隐浮云"
}

local liubei = General:new(extension, "yyfy_mou__liubei", "shu", 4)
liubei:addSkills { "yyfy_rende", "yyfy_zhangwu" }
Fk:loadTranslationTable
{
  ["yyfy_mou"] = "谋？",
  ["yyfy_mou__liubei"] = "谋刘备",
  ["#yyfy_mou__liubei"] = "章武大帝",
  ["designer:yyfy_mou__liubei"] = "青菜白玉汤",
  ["~yyfy_mou__liubei"] = "汉室之兴，皆仰望丞相了……",
}

local zhanghua = General:new(extension, "yyfy_ex__zhanghua", "jin", 3)
zhanghua:addSkills { "yyfy_bihun", "yyfy_jianhe", "yyfy_chuanwu", "yyfy_nanxiang" }
Fk:loadTranslationTable
{
  ["yyfy_ex__zhanghua"] = "界张华",
  ["#yyfy_ex__zhanghua"] = "双剑化龙",
  ["designer:yyfy_ex__zhanghua"] = "幻矩",
  ["~yyfy_ex__zhanghua"] = "式乾之议，臣谏事具存，非不谏也……",
}

local zhouyu = General:new(extension, "yyfy_zhouyu", "wu", 4)
zhouyu:addSkills { "yyfy_huanli", "yyfy_difu" }
Fk:loadTranslationTable
{
  ["yyfy_zhouyu"] = "周瑜",
  ["#yyfy_zhouyu"] = "缚耳利群",
  ["designer:yyfy_zhouyu"] = "名字加载中……",
  ["~yyfy_zhouyu"] = "既生瑜，何生亮；既生瑜，何生亮！",
}

local guanyucaojinyu = General:new(extension, "yyfy_guanyucaojinyu", "shu", 4, 4, General.Bigender)
guanyucaojinyu.subkingdom = "wei"
guanyucaojinyu:addSkills { "yyfy_weizhen", "yyfy_wuming" }
guanyucaojinyu:addRelatedSkills{"lan__yuqi", "lan__shanshen"}
Fk:loadTranslationTable
{
  ["yyfy_guanyucaojinyu"] = "关羽&曹金玉",
  ["#yyfy_guanyucaojinyu"] = "威,红,历,牌",
  ["designer:yyfy_guanyucaojinyu"] = "夜隐浮云",
  ["~yyfy_guanyucaojinyu"] = "玉碎不改白，竹焚不毁节。/娘亲，雪人不怕冷吗？",
}

local luyusheng = General:new(extension, "yyfy_mou__luyusheng", "wu", 3, 3, General.Female)
luyusheng:addSkills { "yyfy_shixi", "jianbai", "zelie" }
Fk:loadTranslationTable
{
  ["yyfy_mou__luyusheng"] = "族陆郁生",
  ["#yyfy_mou__luyusheng"] = "精心坚白",
  ["designer:yyfy_mou__luyusheng"] = "幻矩",
  ["~yyfy_mou__luyusheng"] = "拉钩拉钩，明天见~",
  ["$zelie_yyfy_mou__luyusheng1"] = "不许哭，要做个大人。",
  ["$zelie_yyfy_mou__luyusheng2"] = "孔融让梨，是因为不爱吃梨子吗？"
}

local lvmeng = General:new(extension, "yyfy_mou__lvmeng", "wu", 4)
lvmeng:addSkills { "yyfy_hengye", "yyfy_yingbo" }
Fk:loadTranslationTable
{
  ["yyfy_mou__lvmeng"] = "谋吕蒙",
  ["#yyfy_mou__lvmeng"] = "",
  ["designer:yyfy_mou__lvmeng"] = "名字加载中……",
  ["~yyfy_mou__lvmeng"] = "愎而不备，岂罪于我？",
}

local longzhousanfei = General:new(extension, "yyfy_longzhousanfei", "wei", 4)
longzhousanfei.subkingdom = "wu"
longzhousanfei:addSkills { "xingzhao", "dianhu", "jianji", "lianpian" }
Fk:loadTranslationTable
{
  ["yyfy_longzhousanfei"] = "龙舟三废",
  ["#yyfy_longzhousanfei"] = "龙舟三废",
  ["designer:yyfy_longzhousanfei"] = "夜隐浮云",
  ["~yyfy_longzhousanfei"] = "偷工减料要不得啊……/魏王厚待于我，降魏又有何错？/恐不能再与兴霸兄……并肩奋战了……",
}

local qinluofu = General:new(extension, "yyfy_qinluofu", "han", 3, 3, General.Female)
qinluofu:addSkills { "yyfy_moshangsang", "yyfy_guose", "jilve__tianxiang", "yyfy_biyue", "yyfy_xiuhua", "jilve__chenyu", "jilve__luoyan" }
Fk:loadTranslationTable
{
  ["yyfy_qinluofu"] = "秦罗敷",
  ["#yyfy_qinluofu"] = "秦氏有好女",
  ["designer:yyfy_qinluofu"] = "夜隐浮云",
  ["~yyfy_qinluofu"] = "同心而离居，忧伤以终老。"
}

local jiaozhongqing = General:new(extension, "yyfy_jiaozhongqing", "han", 3)
jiaozhongqing:addSkills { "yyfy_tangshangqiamu", "yyfy_ziguadongnanzhi" }
Fk:loadTranslationTable
{
  ["yyfy_jiaozhongqing"] = "焦仲卿",
  ["#yyfy_jiaozhongqing"] = "孔雀东南飞",
  ["designer:yyfy_jiaozhongqing"] = "夜隐浮云"
}

local zhongqingmu = General:new(extension, "yyfy_zhongqingmu", "han", 3, 3, General.Female)
zhongqingmu:addSkills { "yyfy_chuichuangbiandanu", "yyfy_amuweiruqiu" }
zhongqingmu:addRelatedSkills{ "meiyan", "shuoyu", "zuobao" }
Fk:loadTranslationTable
{
  ["yyfy_zhongqingmu"] = "仲卿母",
  ["#yyfy_zhongqingmu"] = "封建家长典范",
  ["designer:yyfy_zhongqingmu"] = "夜隐浮云"
}

local weiyan = General:new(extension, "yyfy_shiqiang__weiyan", "shu", 4)
weiyan:addSkills { "zhuangshi", "yinzhan", "zhongao", "m_shiqiang" }
Fk:loadTranslationTable
{
  ["yyfy_shiqiang"] = "",
  ["yyfy_shiqiang__weiyan"] = "恃强魏延",
  ["#yyfy_shiqiang__weiyan"] = "矜忠跨万山",
  ["designer:yyfy_shiqiang__weiyan"] = "名字加载中……",

  ["~yyfy_shiqiang__weiyan"] = "志为大汉献身，纵死又有何恨？",
  ["!yyfy_shiqiang__weiyan"] = "延一腔赤血，终不负主公之恩。",
}

local yoshino = General:new(extension, "yyfy_TomotakeYoshino", moe, 3, 3, General.Female)
yoshino:addSkills { "yyfy_ciallo", "yyfy_fuhui", "yyfy_shenyue", "yyfy_0721" }
Fk:loadTranslationTable {
  ["yyfy_TomotakeYoshino"] = "朝武芳乃",
  ["#yyfy_TomotakeYoshino"] = "穗织的巫女",
  ["designer:yyfy_TomotakeYoshino"] = "夜隐浮云",
  ["~yyfy_TomotakeYoshino"] = "",
  ["cv:yyfy_TomotakeYoshino"] = "遥空"
}

local yoshino1 = General:new(extension, "yyfy_TomotakeYoshino1", moe, 3, 3, General.Female)
yoshino1:addSkills { "yyfy_ciallo", "yyfy_fuhui", "yyfy_shenyue", "yyfy_0721" }
Fk:loadTranslationTable {
  ["yyfy_TomotakeYoshino1"] = "朝武芳乃",
  ["~yyfy_TomotakeYoshino2"] = "",
}
local yoshino2 = General:new(extension, "yyfy_TomotakeYoshino2", moe, 3, 3, General.Female)
yoshino2:addSkills { "yyfy_ciallo", "yyfy_fuhui", "yyfy_shenyue", "yyfy_0721" }
Fk:loadTranslationTable {
  ["yyfy_TomotakeYoshino2"] = "朝武芳乃",
  ["~yyfy_TomotakeYoshino2"] = "",
}
local yoshino3 = General:new(extension, "yyfy_TomotakeYoshino3", moe, 3, 3, General.Female)
yoshino3:addSkills { "yyfy_ciallo", "yyfy_fuhui", "yyfy_shenyue", "yyfy_0721" }
Fk:loadTranslationTable {
  ["yyfy_TomotakeYoshino3"] = "朝武芳乃",
  ["~yyfy_TomotakeYoshino3"] = "",
}
local yoshino4 = General:new(extension, "yyfy_TomotakeYoshino4", moe, 3, 3, General.Female)
yoshino4:addSkills { "yyfy_ciallo", "yyfy_fuhui", "yyfy_shenyue", "yyfy_0721" }
Fk:loadTranslationTable {
  ["yyfy_TomotakeYoshino4"] = "朝武芳乃",
  ["~yyfy_TomotakeYoshino4"] = "",
}
local yoshino5 = General:new(extension, "yyfy_TomotakeYoshino5", moe, 3, 3, General.Female)
yoshino5:addSkills { "yyfy_ciallo", "yyfy_fuhui", "yyfy_shenyue", "yyfy_0721" }
Fk:loadTranslationTable {
  ["yyfy_TomotakeYoshino5"] = "朝武芳乃",
  ["~yyfy_TomotakeYoshino5"] = "",
}
yoshino1.total_hidden = true
yoshino2.total_hidden = true
yoshino3.total_hidden = true
yoshino4.total_hidden = true
yoshino5.total_hidden = true

local Mako = General:new(extension, "yyfy_HitachiMako", moe, 4, 4, General.Female)
Mako:addSkills { "yyfy_ciallo", "yyfy_renfa", "jiange__weizhu" }
Fk:loadTranslationTable
{
  ["yyfy_HitachiMako"] = "常陆茉子",
  ["#yyfy_HitachiMako"] = "调皮的忍者",
  ["designer:yyfy_HitachiMako"] = "夜隐浮云"
}

local Aya = General:new(extension, "yyfy_Aya", moe, 3, 3, General.Female)
Aya:addSkills { "yyfy_bingruo", "yyfy_jipin" }
Fk:loadTranslationTable
{
  ["yyfy_Aya"] = "绫",
  ["#yyfy_Aya"] = "500年前的女孩",
  ["designer:yyfy_Aya"] = "夜隐浮云"
}

local Murasame = General:new(extension, "yyfy_Murasame", moe, 3, 3, General.Female)
Murasame:addSkills { "yyfy_ciallo", "yyfy_shendao" }
Murasame.hidden = true
Fk:loadTranslationTable
{
  ["yyfy_Murasame"] = "丛雨",
  ["#yyfy_Murasame"] = "神刀的管理者",
  ["designer:yyfy_Murasame"] = "夜隐浮云"
}

local Lena = General:new(extension, "yyfy_Lena", moe, 3, 3, General.Female)
Lena:addSkills { "yyfy_ciallo", "yyfy_hufu", "yyfy_pingdai" }
Fk:loadTranslationTable
{
  ["yyfy_Lena"] = "蕾娜",
  ["#yyfy_Lena"] = "北欧的留学生",
  ["designer:yyfy_Lena"] = "夜隐浮云"
}

local Masaomi = General:new(extension, "yyfy_ArichiMasaomi", moe, 4)
Masaomi:addSkills { "yyfy_ciallo", "yyfy_gonglue", "yyfy_tongguan" }
Fk:loadTranslationTable
{
  ["yyfy_ArichiMasaomi"] = "有地将臣",
  ["#yyfy_ArichiMasaomi"] = "故事的主人公",
  ["designer:yyfy_ArichiMasaomi"] = "夜隐浮云"
}

local caiwenji = General:new(extension, "yyfy_mu__caiwenji", "qun", 3, 3, General.Female)
caiwenji:addSkills { "yyfy_shuangjia", "yyfy_beifen" }
Fk:loadTranslationTable
{
  ["yyfy_mu"] = "",
  ["yyfy_mu__caiwenji"] = "界乐蔡文姬",
  ["#yyfy_mu__caiwenji"] = "胡笳十八拍",
  ["designer:yyfy_mu__caiwenji"] = "名字加载中……",
  ["~yyfy_mu__caiwenji"] = "天何薄我，天何薄我……"
}

local zhangjiao = General:new(extension, "lan__zhangjiao", "qun", 3)
zhangjiao:addSkills { "lan__leiji", "lan__guidao", "lan__tiangong", "lan__tianjie", "lan__huangtian" }
Fk:loadTranslationTable {
  ["lan__zhangjiao"] = "烂张角",
  ["#lan__zhangjiao"] = "张角布兰德",
  ["designer:lan__zhangjiao"] = "焉民",
  ["~lan__zhangjiao"] = "逆天而行，必遭天谴啊"
}

local shi__zhouyu = General:new(extension, "yyfy_shi__zhouyu", "wu", 4)
shi__zhouyu:addSkills { "yyfy_chiyun", "yyfy_yanhui", "yyfy_fentao", "yyfy_xiongzi" }
Fk:loadTranslationTable {
  ["yyfy_shi"] = "势？",
  ["yyfy_shi__zhouyu"] = "水火势周瑜",
  ["#yyfy_shi__zhouyu"] = "燎琰涤浪",
  ["designer:yyfy_shi__zhouyu"] = "名字加载中……",
  ["!yyfy_shi__zhouyu"] = "无需耽于此胜，以后只道平常。",
  ["~yyfy_shi__zhouyu"] = "大业终有成时，只恨未与伯符共见呐。"
}

local naiyazi = General:new(extension, "yyfy_naiyazi", "god", 9, 9, General.Female)
naiyazi:addSkills { "yyfy_yuxi", "yyfy_qianmian", "yyfy_red" }
Fk:loadTranslationTable {
  ["yyfy_naiyazi"] = "奈亚子",
  ["#yyfy_naiyazi"] = "21世纪精神病人",
  ["designer:yyfy_naiyazi"] = "今天也依旧不幸"
}

local nyarlathotep = General:new(extension, "yyfy_Nyarlathotep", "god", 10, 10, General.Agender)
nyarlathotep:addSkills { "yyfy_jingshenruqin", "yyfy_bukemingzhuang" }
nyarlathotep.hidden = true
Fk:loadTranslationTable {
  ["yyfy_Nyarlathotep"] = "奈亚拉托提普",
  ["#yyfy_Nyarlathotep"] = "蠕行的混沌",
  ["designer:yyfy_Nyarlathotep"] = "今天也依旧不幸/夜隐浮云"
}

local yi__liushan = General:new(extension, "yyfy_yi__liushan", "evil", 3)
yi__liushan:addSkills { "yyfy_kongquan" }
Fk:loadTranslationTable {
  ["yyfy_yi"] = "疑？",
  ["yyfy_yi__liushan"] = "疑刘禅",
  ["#yyfy_yi__liushan"] = "蚀心入魔",
  ["designer:yyfy_yi__liushan"] = "夜隐浮云"
}

local tumo__caocao = General:new(extension, "yyfy_tumo__caocao", "qun", 4)
tumo__caocao:addSkills { "lan__xixiang", "yyfy__tumo", "yyfy_chengmo" }
Fk:loadTranslationTable {
  ["yyfy_tumo"] = "",
  ["yyfy_tumo__caocao"] = "屠魔曹操",
  ["#yyfy_tumo__caocao"] = "屠魔终成魔",
  ["designer:yyfy_tumo__caocao"] = "夜隐浮云"
}

local mo__lvbu = General:new(extension, "yyfy_mo__lvbu", "qun", 4)
mo__lvbu:addSkills { "yyfy_duoqi", "yyfy_kuangmo", "yyfy_gangquan", "wushuang" }
Fk:loadTranslationTable {
  ["yyfy_mo"] = "魔？",
  ["yyfy_mo__lvbu"] = "界魔吕布",
  ["#yyfy_mo__lvbu"] = "荡宇的捷拳",
  ["designer:yyfy_mo__lvbu"] = "夜隐浮云",
  ["~yyfy_mo__lvbu"] = "人间无敌，该去地狱挑战了。"
}

local Turing = General:new(extension, "yyfy_AlanTuring", "west", 3)
Turing:addSkills { "yyfy_1", "yyfy_0" }
Fk:loadTranslationTable {
  ["yyfy_AlanTuring"] = "艾伦·图灵",
  ["#yyfy_AlanTuring"] = "计算机之父",
  ["designer:yyfy_AlanTuring"] = "夜隐浮云"
}

local yangci = General:new(extension, "yyfy_mou__yangci", "qun", 3)
yangci:addSkills { "yyfy_qieyi", "yyfy_jianzhi", "yyfy_quhuo" }
Fk:loadTranslationTable {
  ["yyfy_mou__yangci"] = "族杨赐",
  ["#yyfy_mou__yangci"] = "固世笃忠贞",
  ["designer:yyfy_mou__yangci"] = "夜隐浮云",
  ["illustrator:yyfy_mou__yangci"] = "黯荧岛",

  ["$yyfy_quhuo_yyfy_mou__yangci1"] = "为师为父，所在授业解惑。",
  ["$yyfy_quhuo_yyfy_mou__yangci2"] = "荧惑守心，宋景退殿，唯德可祛蛇变。",
  ["~yyfy_mou__yangci"] = "泰山颓，梁木坏，哲人菱。",
}

local wangkuang = General:new(extension, "yyfy_mou__wangkuang", "qun", 4)
wangkuang:addSkills { "yyfy_renxia" }
Fk:loadTranslationTable {
  ["yyfy_mou__wangkuang"] = "谋王匡",
  ["#yyfy_mou__wangkuang"] = "任侠纵横",
  ["designer:yyfy_mou__wangkuang"] = "夜隐浮云/一维无限",
  ["~yyfy_mou__wangkuang"] = "人心不古，世态炎凉。"
}

local sunhanhua = General:new(extension, "yyfy_mou__sunhanhua", "wu", 3, 3, General.Female)
sunhanhua:addSkills { "yyfy_cailian", "yyfy_dangmo", "yyfy_jihui", "yyfy_xiajv" }
Fk:loadTranslationTable {
  ["yyfy_mou__sunhanhua"] = "谋孙寒华",
  ["#yyfy_mou__sunhanhua"] = "",
  ["designer:yyfy_mou__sunhanhua"] = "夜隐浮云"
}

return extension