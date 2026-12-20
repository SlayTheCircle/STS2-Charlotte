# 变更记录

本文件记录玩家与贡献者能够感知的变化。遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)；版本号以模组清单为来源，约定见[版本约定](docs/dev/versioning.md)，历史内部测试 ZIP 名称不构成正式发行版本。Release 工作流按 tag 从本文件提取对应 `## [版本]` 段落作为发行说明正文，段落缺失或为空即中止构建——发版前先完成 Unreleased 到版本段的整理。段内按 新增／变更／修复／移除 组织，不记录提交流水账。

## [Unreleased]

## [0.3.1] - 2026-12-20

### 兼容 / Compatibility

- 测试版游戏目标更新为 0.115.0（沿用 RitsuLib compat 0.114.0 ABI 基线），保留正式版 0.111.1；最低依赖升级为 RitsuLib 0.6.24。
- Updates the beta game target to 0.115.0 (using the RitsuLib compat 0.114.0 ABI baseline) while keeping stable 0.111.1. Raises the minimum RitsuLib dependency to 0.6.24.
- 测试版可选 Random Foreseer 适配更新为 0.20.x（`CombatActionPredictionProjection` 及新版 `Predict` 签名），正式版保持 0.13.21 起的 0.13.x。
- Updates the optional beta Random Foreseer integration to the 0.20.x series (`CombatActionPredictionProjection` and the updated `Predict` signature) while keeping 0.13.x starting at 0.13.21 on stable.

### 工坊摘要 / Workshop summary

测试版目标更新至游戏 0.115.0（保留正式版 0.111.1），最低依赖 RitsuLib 0.6.24，并适配测试版 Random Foreseer 0.20.x。

Updates the beta target to game 0.115.0 (keeping stable 0.111.1), requires RitsuLib 0.6.24 or newer, and adapts the optional beta Random Foreseer integration for 0.20.x.

## [0.3.0] - 2026-12-02

### 角色动画 / Character animations

- 夏洛蒂会举起留影机抓拍。连续攻击时，她会从当前手位接着拍摄。「摄影技巧」让首次攻击重复打出时，可以看到她连拍两次。
- Charlotte raises her camera to take a shot. Consecutive attacks continue from her current pose, so you can see her shoot twice when Photography Skill repeats an attack.
- 技能、能力与受击各有专属动作。生命降至四分之一时，她会改变待机姿势。倒下与复活采用定格画与短暂的单层虚影。
- Skills, powers and hits have distinct animations. Charlotte changes her stance at or below 25% HP. Her fall and recovery use held drawings with a brief afterimage.
- 商店里她会托腮思考，火堆旁则会坐着检查相机。
- At the shop she rests her chin on her hand. At a rest site she sits down to check her camera.

### 工坊摘要 / Workshop summary

夏洛蒂现在会举机抓拍、连续追拍，并在低血量、倒下和复活时切换姿势。商店和火堆也加入了专属循环动作。

Charlotte now raises her camera for attacks, takes consecutive shots, and changes pose at low HP, on defeat and on revival. She also has new idle animations at shops and rest sites.

## [0.2.1] - 2026-11-30

### 兼容 / Compatibility

- 支持游戏正式版 0.111.1 和测试版 0.114.0，依赖 RitsuLib 0.6.16 或更高版本。
- Supports game versions 0.111.1 stable and 0.114.0 beta. Requires RitsuLib 0.6.16 or newer.
- 可选的 Random Foreseer 适配已在正式版 0.13.21 和测试版 0.17.1 验证。适配会检查接口，遇到不兼容版本时角色仍可游玩。
- Optional Random Foreseer integration was verified with 0.13.21 on stable and 0.17.1 on beta. The character remains playable if the prediction adapter cannot bind.
- 修正多重取证和神来之笔的代表性预测。
- Fixes representative Multiple Exhibits and Masterstroke previews.

## [0.2.0] - 2026-11-14

### Compatibility

- 将活跃游戏目标调整为 0.107.1／0.113.0，升级 RitsuLib 最低依赖至 0.6.12，并更新变体打包与构建配置。
- Target game versions 0.107.1 / 0.113.0, require RitsuLib 0.6.12 or newer, and update variant packaging and build configuration.
- 测试分支以 0.113.0 替代 0.111.0；保留 0.107.1 稳定分支支持。更新前请关闭游戏，并先更新 RitsuLib。
- The beta target moves from 0.111.0 to 0.113.0 while stable 0.107.1 remains supported. Close the game and update RitsuLib before installing.


### 新增

- 五张联机限定卡：合影留念、众目睽睽、随行采访、同行特刊、此刻长存。包含跨玩家抽牌／格挡、逐玩家攻击触发、双方消耗联动与全体留影；支持简体中文和英文。
- 「此刻长存」升级将每张成功留影提供的全体格挡由 4 提升至 6。

### 移除

- 按最新 Mirror 设计移除「精力充沛」和「真实至上」及其能力。包含这些卡牌或能力的旧战斗存档不保证恢复；更新前请结束或放弃相关旧局。

### English summary

- Adds five multiplayer-only cards: Group Photo, Public Scrutiny, Embedded Interview, Joint Special Issue and Everlasting Moment, with Chinese/English text and matching artwork.
- Retires Second Wind and Truth Above and their powers. Finish or abandon old runs containing the removed content before updating.
- Includes the 0.113.0 compatibility update and requires RitsuLib 0.6.12 or newer.

## [0.1.5] - 2026-10-10

### 变更

- 「神来之笔」现在消耗抽牌堆与弃牌堆中的全部新闻，每张分别对随机敌人造成伤害；基础／升级伤害仍为 4／6。
- 「动作捕捉」升级新增固有和保留，维持每次打出留影纪念抽 1 张、消耗 1 张手牌。
- 「鞭辟入里」和「跟进调查」升级新增保留，保留原有虚弱层数／抽牌数量的升级收益。

### 修复

- 「唇枪舌剑」在持有者回合开始时正确从消耗牌堆回手，并累计本场战斗的伤害提升。回归改用卡牌自身的游戏钩子，解除对初始遗物及未能施加的 0 层隐藏能力的依赖。

## [0.1.4] - 2026-10-05

### 修复

- 欧洛巴斯事件海玻璃选项选中夏洛蒂时遗物标题不再显示裸键名：原版按角色分键查询 `SEA_GLASS.<角色>.title` 且无兜底，双语 `relics.json` 补入风味名「镜头玻璃 / Lens Glass」（模板 issue 登记的「原版按角色枚举 + 分键查询」自查项）。

## [0.1.3] - 2026-10-05

紧急热修：0.1.2 启动致命崩溃。

### 修复

- 启动即弹致命错误（ModelNotFoundException）：0.1.2 新增的「留影纪念」身份贴片以两参形式指向 CardModel 属性，Harmony 不解析属性 getter，补丁装配抛错中断 Mod 初始化，角色模型未能注册。两处贴片补 MethodType.Getter 后装配探针验证通过（0.1.2 全体用户受影响，工坊物品将随后重发）。

## [0.1.2] - 2026-10-03

设计师（Mirror）裁决复批第二批：14+3 题全部闭环，含三处对 0.1.1 代决的修正与一处实装缺口修复。

### 新增

- 「留影纪念」独立身份（设计师裁决 A1/D2/D3）：纪念克隆统一为**名为「留影纪念」的无色牌**——无色卡框与统一卡名按纪念标记贴片生效（原池不动，卡图／新闻判据／池过滤零影响），效果、类型、费用与卡图保持原牌，仍带消耗；「检索信息」的无色弃置判据自此名实相符。纪念名词出现处（延时摄影／线索收集／再拍一张／动作捕捉／逆光快门／野外调查／在岗值守／镜头盖／镜头清洁剂）直挂纪念说明悬停，文案与纪念牌本体同源。
- 「力透纸背」触发高亮（设计师附议，参考原版战士哥金光）：场上任意敌人意图带防御时，手牌中的本卡金光提示。

### 变更

- 「谨遵事实」合作口径（设计师裁决 A5）：聚焦伤害观察者改为场上全部玩家结算——搭档留影／打出新闻时己方能力同样触发；单人语义不变。
- 「连续抓拍」结算序改回先伤后影（设计师推翻 0.1.1 代决 C1：「让两个动作分立开来，就不会被卡结算」），双语文案改为「造成13点伤害。那之后，为随机1张手牌[留影]」。
- 「按下快门／快门追击」文案改为「每被攻击牌命中一次」消歧（设计师裁决 C2：行为不动——完全格挡仍触发，是机制不是 bug）。
- 「真实至上」移除格挡标记（设计师推翻 0.1.1 代决 A7：「能力牌吃敏捷那超模完了。万万不能带」）——灵巧附魔回到无法附上本卡的状态，格挡悬停一并放弃。
- 选牌口径统一为原版式「有消耗就消耗，没消耗就跳过」（设计师 B 批复，参考原版余烬／坚毅：空手可白嫖效果）：堆内不足 N 张时按现存张数处理（按图索骥／动作捕捉），不再整体跳过；「加班加点」能量改为无条件获得（空手跳过选牌后不再吞能量，原版燃烧契约同型）。

### 修复

- 「精彩纷呈」原牌打出后正确进入消耗牌堆：引擎在结算前预计算卡牌去向，此前在结算内补设的消耗标记赶不上本次路由，原牌被误送弃牌堆（且标记残留到回合末）；改走原版「去向覆写」缝（Shining Strike 同款），纪念版仍按自带消耗正常路由。
- 「动作捕捉」叠层消耗缺口：0.1.1 实装选 N 张却只消耗第 1 张，现全部消耗（维持设计师复批的抽 N 耗 N）；能力提示文案随层数显示数字。

## [0.1.1] - 2026-10-03

第二轮测试版：全卡审阅修复与美术补齐。

### 新增

- 先古获取管线：古老牙齿将「咔嚓！」升格为「笑一个！」；达弗的尘封魔典给予「看镜头！」；欧洛巴斯之触把初始遗物换装为「千织屋纪念版」。
- 专属美术：三个新事件肖像、四章世界线立绘与缩略图、「墨迹未干」专属图标、正式透明底选人半身图。
- 三十五张卡牌补全英文卡面文本；三张卡（看镜头！／早间特报／紧跟时事）升级差异上卡面。

### 修复

- 「精彩纷呈」留影纪念版不再自我留影（配剪贴相册的无限循环）。
- 八张计数卡（可靠信源／有力物证／掷地有声等）的伤害／费用／金框随打出即时刷新；「高危调查」伤害衰减实时可见。
- 留影状态牌／诅咒牌照卡面文案「将其消耗」并抽 1 张牌（原为保留在手）。
- 「美不胜收」选项三不再卡死。
- 「唇枪舌剑」补固有＋消耗（回归循环首次打通）；「多重取证」补消耗（堵住减费复制品无限自我复制）。
- 「看镜头！」X 费真实生效；「奋笔疾书」抽满手牌；「脑洞大开」改为每回合发放 1 张复制品；「现场报道」延迟聚焦段修复；「职业素养」能量不再被回合重置吞掉；「温馨笔触」留影回血半边接通；「切中要害」对续层聚焦同样触发。
- 留影纪念入抽牌堆滞空 2.2s→0.6s；「文思泉涌」稀有度归位。
- 设计裁决首批实装：七张卡选牌强制恰好 N；连续抓拍先留影后伤害；针砭时弊排除 X 费；动作捕捉抽 N 耗 N；真实至上补格挡标记；聚焦打击／闪光打击／羽笔打击挂「打击」标签（打击木偶等原版交互自此生效）。
- 悬浮注释全量补齐（126 处引用全部接线）：卡面点名卡牌处整卡悬浮（含事件选项的异鸟扑击／打击防御／会员卡）、效果词与消耗动词词条、双语对齐修正。

## [0.1.0] - 2026-10-02

首个测试版。「夏洛蒂」：枫丹蒸汽鸟报社记者，95 张专属卡牌（初始 4／先古 2／普通 20／罕见 36／稀有 26／新闻 7）、7 件遗物、4 瓶药水；核心机制 [留影]／[聚焦]／[新闻] 三线闭环，简体中文／英文双语。
- 世界线四章渐进解锁：首次游玩解锁角色，通关、击败 3 首领、进阶 1 依次解锁三张卡牌、三件遗物、三瓶药水。
- 先古之民对话 ×9 族（涅奥／达弗／佩尔／欧洛巴斯等，含建筑师终局），随遇见次数推进。
- 自建事件 ×3（美不胜收／商人的请求／激烈的辩论，含专属肖像）；原版事件新增夏洛蒂选项 ×5。
- 全套自备视觉：七姿势战斗小人（含攻击／施法／受击姿态切换）、选人界面、头像／地图标记、能量球；专属事件肖像与四章世界线立绘。
- 双游戏分支支持（0.107.1 稳定版／0.111.0 beta），工坊物品按当前游戏版本自动选择内容。
- 内容开发 SOP：从设计稿到可玩 Mod 的推荐路径（指导性质——阶段顺序是经验而非强制，硬约束单列）。
