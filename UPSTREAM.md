# 上游整合记录

2026-12-31 以 [主分支 ef8bd446](https://github.com/Chris12089/atlasbss/tree/ef8bd446e10f3f26641630f670824d169f239c25) 的模块化源码为基础，按功能整合当时开放的 57 个补丁。表内链接指向对应版本与原作者。重叠实现只注册一次，旧版生成文件、游戏转储和独立开发脚本不进入发布包。

记忆配对在本地模拟了输入已恢复但服务端没有确认的情形。主线累计发出 3 次选择，中文版发出 1 次后等待确认并交还手动操作。双方在明确等待响应期间均未选牌。

## 对照 36ad577 后补齐的 12 项

| 项目 | 采用的行为与冲突处理 | 模拟用例 |
| --- | --- | --- |
| 01 甲虫王护符 | #139 保留旧护符优先，其次执行 #46 自定义条件，未设置条件时比较新旧护符。共用一次奖励答复 | `compat` |
| 02 玩具路线 | #46 的两种滑翔翼路线同时接入开关、路线成本和实际移动，保留门、装备和跳跃限制 | `routes`、`toy_trips`、`actions` |
| 03 闪光点 | 按 #158 在全部任务注册后应用保存的顺序 | `compat` |
| 04 圣诞任务 | #46 的四条队列独立排序，同类保留 #159 的角色顺序 | `actions`、`legacy` |
| 05 种植器 | 按 #46 检查回合、冒烟和真实退化值，继续保留轮换和黑名单，对途中开启回合也暂停 | `rounds`、`actions` |
| 06 故障驱动器 | #46 历史最高轮次达到 15 才可购买，同时检查资源 | `rounds` |
| 07 机械熊升级 | #46 每轮按名称去重，保留 #60 层数上限和重试保护，换轮清空 | `rounds` |
| 08 砰砰蘑菇 | 优先读取实际数据，兼容 #46 属性、数值对象、备用标签及时间，缺少计时时才按首次观测估算 | `targets` |
| 09 指引之星 | #164 的实体跟随与 #46 田地创建、销毁事件共存 | `targets` |
| 10 视角锁定 | #46 备用按钮，两个入口均缺失时安全返回 | `compat` |
| 11 通知 | 补齐 #46 的六类统计和采集状态，累计与发送成功后扣减的增量分开。保留类别开关和本机私有配置 | `delivery`、`sprouts` |
| 12 重连 | 采用 #58 的下载与编译重试，保留本机 HTTPS 地址。已经启动的脚本不重复执行 | `delivery` |

第二轮核对还补了旧角色优先级迁移、总印记与 #137 分类型印记并用、#148 捐赠阈值即时更新、机械熊刷新次数限制、共享配置隔离及 WebSocket 断线恢复。测试覆盖已保存配置与新增配置同时存在、重连后旧连接回调、非预期消息及类别关闭。

## 上游仍未完成的控件

在表内版本找不到完整执行动作的有 17 个开关，保留原设置。战斗前的幼年之爱条件、风之蜜蜂主动追击、Mondo 提前到场、Robo 派对、软糖信标、绅士熊商店购买和机械熊专用精准、增益及贴纸堆叠占 15 个。另两个是只识别任务的愤怒代币和只触发标志的备用组合换田。风之蜜蜂击杀统计、普通增益和普通贴纸堆叠有独立实现。

关联的 10 个选项为风之蜜蜂等级上下限和次数、Mondo 提前时间、派对怪物名单、信标田地、商店槽位及机械熊三项起始轮次。`tests/verify_wiring.py` 核对开关与按钮的处理函数。

中文版补接了 3 个原本无响应的按钮。机械熊选蜂和升级页面直接修改当前挑战已有的规则，选蜂按数字蜂、颜色和等级排序，未增加逐只指定顺序的功能。绅士熊商店参考 [#180 的库存读取方式](https://github.com/Chris12089/atlasbss/pull/180)，只显示缓存中的装备和潜力，未加入自动购买或该补丁的通知改动。`tests/fixtures/panels.luau` 测试 28 个子页面入口的开关和重开，以及两处物品间隔入口共用配置的行为。

## 逐项来源

| 补丁 | 源版本 | 上游标题 | 整合方式 |
| --- | --- | --- | --- |
| [#45](https://github.com/Chris12089/atlasbss/pull/45) | [676c7ce7](https://github.com/Chris12089/atlasbss/commit/676c7ce763788ff1adebf7ed22abe38290e20b18) | Fix Discord webhooks and autoload profiles | 定时通知和会话统计。自动加载档案写入前重新读取，保留主线备份、迁移和私有字段机制。 |
| [#46](https://github.com/Chris12089/atlasbss/pull/46) | [7c17265d](https://github.com/Chris12089/atlasbss/commit/7c17265d5541428c02f1f3b65ae1ec85c47165ad) | Atlas automation, token collection, and Farm Lobs improvements | 按功能移植战斗、任务动作、田地轮换、怪物规避、抛射物反弹、种植器奖励、贴纸、护符、增益道具、代币分类及三维拾取、机械熊材料、通知事件、图表测试、配置和搜索。任务按新版队列调度，接取和提交使用主线 NPC 对话。采集和拾取类别与已有的单项优先级共存。喂食由喂食开关独立控制，保留天赋蜂和皇家果冻黑名单保护。 |
| [#50](https://github.com/Chris12089/atlasbss/pull/50) | [7abb4ce2](https://github.com/Chris12089/atlasbss/commit/7abb4ce26f1ad86a6847e548392697fc145cc4f9) | fix: respect closed gates, cannon requirements and jump height in routes | 接入路线限制和跳跃高度检测。 |
| [#53](https://github.com/Chris12089/atlasbss/pull/53) | [1234061e](https://github.com/Chris12089/atlasbss/commit/1234061eca866bdb2a88b9e84e1b8745337a4dc0) | Choose farming fields from active quest objectives | 合入田地选择。在手动指定任务角色顺序时优先尊重该顺序。 |
| [#58](https://github.com/Chris12089/atlasbss/pull/58) | [b53e4949](https://github.com/Chris12089/atlasbss/commit/b53e49497af3eefc9fe3b7e691ff75f4315be978) | feat: add auto rejoin, window scale, window background and anonymous … | 匿名显示覆盖游戏提示，保留背景与缩放。主线重连监视器支持本机独立保存的自定义 HTTPS 地址，默认使用鱼缸。 |
| [#59](https://github.com/Chris12089/atlasbss/pull/59) | [1f89739b](https://github.com/Chris12089/atlasbss/commit/1f89739b3d1afc3bbbaae4fbccc67e05989b14fa) | Fix target precision and character handling at low FPS | 将低帧率目标保护、精度和重选逻辑移至新版调度器，角色重建由主线负责。 |
| [#60](https://github.com/Chris12089/atlasbss/pull/60) | [13881200](https://github.com/Chris12089/atlasbss/commit/138812009449f0747d925d6343c7e35beead14e5) | feat: auto robo bear challenge | 使用新版任务队列与独立 NPC 对话模块。 |
| [#62](https://github.com/Chris12089/atlasbss/pull/62) | [66fb231c](https://github.com/Chris12089/atlasbss/commit/66fb231c5546a6013a917ff787c2ec1efead602d) | feat: kill the mobs selected in the combat tab | 沿用本分支计时、任务抢占和战后收集修复。 |
| [#63](https://github.com/Chris12089/atlasbss/pull/63) | [0c6ef564](https://github.com/Chris12089/atlasbss/commit/0c6ef564370ec5d5abce9f8c4aabaad8158a0915) | feat: make the free field boosters work and farm the boosted field | 合入并适配当前模块。 |
| [#65](https://github.com/Chris12089/atlasbss/pull/65) | [8ffbf2d7](https://github.com/Chris12089/atlasbss/commit/8ffbf2d71a2b10678286e992ad85f93388dbd141) | feat: recover when the account stops earning | 合入并适配当前模块。 |
| [#73](https://github.com/Chris12089/atlasbss/pull/73) | [40e4c312](https://github.com/Chris12089/atlasbss/commit/40e4c312d4bb04a4c23665c1ddbb390c20b052b1) | feat: kill Mondo Chick | 共用多目标避让，保留小鸡战斗和返回采集修复。 |
| [#76](https://github.com/Chris12089/atlasbss/pull/76) | [a9513256](https://github.com/Chris12089/atlasbss/commit/a9513256f986a3a8fb4fdff81b2c2aedf167e530) | feat: add Vicious Bee combat and boss timers | 沿用本分支的击杀缓存、刷新倒计时和凶恶蜂日常。 |
| [#87](https://github.com/Chris12089/atlasbss/pull/87) | [0656d214](https://github.com/Chris12089/atlasbss/commit/0656d214eb1cb506a6b2b64a1e578032f389498e) | feat: change settings from the dashboard | 接入可选控制面板，默认关闭，私有字段与部分高影响操作仅限本地。 |
| [#95](https://github.com/Chris12089/atlasbss/pull/95) | [813723c3](https://github.com/Chris12089/atlasbss/commit/813723c3e3a5adcb2cb613bf6c594a003836d3d4) | fix: farm mythic meteors and untargeted showers, use real fall timing | 适配新粒子监听及过期清理。 |
| [#96](https://github.com/Chris12089/atlasbss/pull/96) | [51d9b1d3](https://github.com/Chris12089/atlasbss/commit/51d9b1d3781dd1860a71970f9a24ac9c23e1caa5) | feat: show real beequip potential and wax predictor | 合入并适配当前模块。 |
| [#101](https://github.com/Chris12089/atlasbss/pull/101) | [ef912333](https://github.com/Chris12089/atlasbss/commit/ef91233312a2dbb2f18128c6f2efe661ea9d5956) | feat: farm more bubbles, optional golden priority | 合入并适配当前模块。 |
| [#118](https://github.com/Chris12089/atlasbss/pull/118) | [0ea54fec](https://github.com/Chris12089/atlasbss/commit/0ea54fec28d750b3000f5396721dda5a4868c3e5) | feat: equip the tool a quest asks for | 合入并适配当前模块。 |
| [#119](https://github.com/Chris12089/atlasbss/pull/119) | [6d81950d](https://github.com/Chris12089/atlasbss/commit/6d81950df187e8c0a99c72fb9cc5abc5249184c5) | feat: stand in precise marks to build scorching star | 合入并适配当前模块。 |
| [#120](https://github.com/Chris12089/atlasbss/pull/120) | [e0d69822](https://github.com/Chris12089/atlasbss/commit/e0d6982294289a2b4a4f76e83f4e55f20657eaf8) | feat: use the items a quest asks for | 合入并适配当前模块。 |
| [#122](https://github.com/Chris12089/atlasbss/pull/122) | [6669d158](https://github.com/Chris12089/atlasbss/commit/6669d158abefe8b75d95a913a41ea1b1330d5061) | feat: use the toys a quest asks for | 合入并适配当前模块。 |
| [#123](https://github.com/Chris12089/atlasbss/pull/123) | [f03824f6](https://github.com/Chris12089/atlasbss/commit/f03824f6a12bf0850219dd4a801c7af68b5b05b5) | feat: level up the hive with treats | 喂食与蜂巢重抽分别注册。 |
| [#124](https://github.com/Chris12089/atlasbss/pull/124) | [11708d2d](https://github.com/Chris12089/atlasbss/commit/11708d2dd62c1db4c54db643f631bbd06b50bc6b) | feat: auto blender | 合入并适配当前模块。 |
| [#130](https://github.com/Chris12089/atlasbss/pull/130) | [d1339637](https://github.com/Chris12089/atlasbss/commit/d13396377344a47fd4497bf1a6e0aff6677cd4a9) | feat: linked marks for flame heat and scorching precise crosshair settings | 合入火焰和精准准星设置，采用新版调度接口。 |
| [#135](https://github.com/Chris12089/atlasbss/pull/135) | [2bfd98d3](https://github.com/Chris12089/atlasbss/commit/2bfd98d3d7b8108096f697d99d6573317a9c5b64) | feat: auto nectar condenser | 合入并适配当前模块。 |
| [#136](https://github.com/Chris12089/atlasbss/pull/136) | [5e237d1f](https://github.com/Chris12089/atlasbss/commit/5e237d1f38a909214eab72bcfe6a21399fe00d9a) | feat: auto royal jelly and mutations with a hive picture | 分离蜂巢重抽模块，避免覆盖喂食。 |
| [#137](https://github.com/Chris12089/atlasbss/pull/137) | [f1736a71](https://github.com/Chris12089/atlasbss/commit/f1736a71a5e33227691a0a03f193491723899cf4) | feat: update smiley conditions for combo caps, mark types, and raise field boost sliders | 合入并适配当前模块。 |
| [#138](https://github.com/Chris12089/atlasbss/pull/138) | [13288128](https://github.com/Chris12089/atlasbss/commit/132881286c9364f5046400d50dd89b53cae36f07) | fix: prevent spurious task cancellations and precise target ping-pong | 保留跨田地取消保护，重叠的精准分组采用 #140。 |
| [#139](https://github.com/Chris12089/atlasbss/pull/139) | [532b23c8](https://github.com/Chris12089/atlasbss/commit/532b23c85289f389c81b59a80838dfb7a88b73a7) | feat: auto king beetle and tunnel bear | 手动勾选甲虫王和隧道熊时只运行专用路线，避免与 #46 抢占。 |
| [#140](https://github.com/Chris12089/atlasbss/pull/140) | [4a0890a7](https://github.com/Chris12089/atlasbss/commit/4a0890a7625ed77d86030bd61331aa399cf14c88) | feat: maintain Focus and Red Boost with partial Precise targets | 合入并适配当前模块。 |
| [#141](https://github.com/Chris12089/atlasbss/pull/141) | [02c61e21](https://github.com/Chris12089/atlasbss/commit/02c61e21a9e8e69975acd341f8660eb29dcb482c) | feat: add gather time limit | 合入并适配当前模块。 |
| [#142](https://github.com/Chris12089/atlasbss/pull/142) | [087f154d](https://github.com/Chris12089/atlasbss/commit/087f154d09dc9a021cefaf40b9bc9dc966b6d815) | feat: add Memory Match Rare Hunt mode with item priorities | 接入按模式保存的稀有物品优先级。保留中文版的单次选牌确认、触控接管、界面复原和超时退出。 |
| [#145](https://github.com/Chris12089/atlasbss/pull/145) | [d9f58b57](https://github.com/Chris12089/atlasbss/commit/d9f58b5702ad49e87c958973c38cbc02f6abf965) | fix: follow puffshroom spores for quests | 合入并适配当前模块。 |
| [#148](https://github.com/Chris12089/atlasbss/pull/148) | [139c7fad](https://github.com/Chris12089/atlasbss/commit/139c7fade1993facd73853100a40f067f8751e4a) | feat: auto donate cloud vials to the wind shrine | 合入并适配当前模块。 |
| [#149](https://github.com/Chris12089/atlasbss/pull/149) | [62752390](https://github.com/Chris12089/atlasbss/commit/62752390d917ed8da8fea3a825a1c4c1b95bc1cf) | feat: auto delete beequips | 合入删除前检查与撤销等待，默认关闭。 |
| [#152](https://github.com/Chris12089/atlasbss/pull/152) | [70325150](https://github.com/Chris12089/atlasbss/commit/7032515097619c1b4b2f865f3724d70c6b9bf44a) | feat: shorter toy and planter trips, and get around stuck spots | 合入并适配当前模块。 |
| [#153](https://github.com/Chris12089/atlasbss/pull/153) | [0651bab0](https://github.com/Chris12089/atlasbss/commit/0651bab0976c730ffa5cd2ea9193b7b3539a9caa) | fix: improved maintain cool breeze func | 合入并适配当前模块。 |
| [#154](https://github.com/Chris12089/atlasbss/pull/154) | [253a234b](https://github.com/Chris12089/atlasbss/commit/253a234bf64feb78d9813b42cfa399db99f13ec2) | feat: auto snowbear | 雪熊任务与 #156 内容相同，合用 #156 扩展后的战斗与规避实现。 |
| [#156](https://github.com/Chris12089/atlasbss/pull/156) | [b9b25c5d](https://github.com/Chris12089/atlasbss/commit/b9b25c5df1fe094232dcb23fb9d8e41f993ca119) | feat: play the ant challenge | 与雪熊共享战斗工具。 |
| [#158](https://github.com/Chris12089/atlasbss/pull/158) | [db3b9161](https://github.com/Chris12089/atlasbss/commit/db3b91610fca631cdc3bdf0be811b589307aea7d) | feat: chase fireflies and farm sparkles | 合入并适配当前模块。 |
| [#159](https://github.com/Chris12089/atlasbss/pull/159) | [31502c16](https://github.com/Chris12089/atlasbss/commit/31502c160639e9b67d8e7e46b8861dba34cfa585) | feat: prioritise quests by bear | 排序组件与旧版优先级名称兼容。 |
| [#162](https://github.com/Chris12089/atlasbss/pull/162) | [1d525557](https://github.com/Chris12089/atlasbss/commit/1d5255574ffe65271c8b2dfdd8e0de31b0023c51) | feat: farm and claim badges | 合入并适配当前模块。 |
| [#163](https://github.com/Chris12089/atlasbss/pull/163) | [6836e35f](https://github.com/Chris12089/atlasbss/commit/6836e35f2666f34bdc0389883c6438e082214e36) | fix: farm winds never starts | 合入并适配当前模块。 |
| [#164](https://github.com/Chris12089/atlasbss/pull/164) | [bbb6c73a](https://github.com/Chris12089/atlasbss/commit/bbb6c73a68de6af4dbb9744ab21db01346918147) | feat: farm fields with a guiding star | 合入并适配当前模块。 |
| [#165](https://github.com/Chris12089/atlasbss/pull/165) | [0e6d3198](https://github.com/Chris12089/atlasbss/commit/0e6d3198d3a3dcc7685b644db0997d0c4ee9b248) | fix: keep looting sprouts after dying | 合入并适配当前模块。 |
| [#166](https://github.com/Chris12089/atlasbss/pull/166) | [a3b662d2](https://github.com/Chris12089/atlasbss/commit/a3b662d298b91e08ed0c3b3b74a15ee9b2b06997) | fix: keep settings saved under their old names | 保留旧配置与采集任务名称迁移。 |
| [#167](https://github.com/Chris12089/atlasbss/pull/167) | [51603e28](https://github.com/Chris12089/atlasbss/commit/51603e28fb0ae861648f6776561af9be94f07576) | fix: gummy bee flag stuck after dying | 合入并适配当前模块。 |
| [#168](https://github.com/Chris12089/atlasbss/pull/168) | [9b61a810](https://github.com/Chris12089/atlasbss/commit/9b61a810b858cc95d167f5cdb502c56d47f5e7f6) | fix: empty ping in the disconnect webhook | 合入并适配当前模块。 |
| [#169](https://github.com/Chris12089/atlasbss/pull/169) | [8eb9b37a](https://github.com/Chris12089/atlasbss/commit/8eb9b37a950eb7ff66485994249c0561eaede710) | refactor: share the duped token code with smiley | 合入并适配当前模块。 |
| [#170](https://github.com/Chris12089/atlasbss/pull/170) | [82c84aa3](https://github.com/Chris12089/atlasbss/commit/82c84aa3b7d48c97dade223b4d99104fcc949b9b) | refactor: share the switch icon code | 合入并适配当前模块。 |
| [#171](https://github.com/Chris12089/atlasbss/pull/171) | [5fbf7b93](https://github.com/Chris12089/atlasbss/commit/5fbf7b93cd1c96e4bb7420b2eb8a95bd0004a839) | refactor: merge the priority token loops | 合入并适配当前模块。 |
| [#172](https://github.com/Chris12089/atlasbss/pull/172) | [b9665842](https://github.com/Chris12089/atlasbss/commit/b9665842e8f6cfbcea25e093c4526baa31b464f6) | refactor: share the bloom and petal priority schema | 合入并适配当前模块。 |
| [#173](https://github.com/Chris12089/atlasbss/pull/173) | [3771ebe1](https://github.com/Chris12089/atlasbss/commit/3771ebe145c6ddbb8f7819aafe47ea8ddd1455a8) | refactor: share boss weapon and server link code | 合入并适配当前模块。 |
| [#174](https://github.com/Chris12089/atlasbss/pull/174) | [e1208628](https://github.com/Chris12089/atlasbss/commit/e12086282fc354e38d5e40cada28244ad9d69046) | Optimize dropdown rendering and remove redundant icon lookups | 合入并适配当前模块。 |
| [#175](https://github.com/Chris12089/atlasbss/pull/175) | [9bc333af](https://github.com/Chris12089/atlasbss/commit/9bc333af92e8600b44dc2f7e67a042feaf5bfebd) | Optimize color picker redraws and task lookups, simplify slider code | 合入并适配当前模块。 |
| [#176](https://github.com/Chris12089/atlasbss/pull/176) | [9b67e3ee](https://github.com/Chris12089/atlasbss/commit/9b67e3ee8a6c189c05770c4471160098f36da7c7) | Reuse search result lists and clean up keyboard navigation | 合入并适配当前模块。 |
| [#177](https://github.com/Chris12089/atlasbss/pull/177) | [ccd1b6f9](https://github.com/Chris12089/atlasbss/commit/ccd1b6f9dea53c03b72a673f07e4203271af66aa) | Reuse ground hits and candidate lists in glide route planning | 合入并适配当前模块。 |
| [#178](https://github.com/Chris12089/atlasbss/pull/178) | [e2c4822e](https://github.com/Chris12089/atlasbss/commit/e2c4822e4ce528d11dffffe71bbdd085a3434ad4) | Add Star Signs and Cub Buddy skins to Configure Stickers | 星座与小熊皮肤可在堆叠菜单选择，不进入丢弃列表。 |
