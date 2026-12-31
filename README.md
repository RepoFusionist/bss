# Atlas BSS 简体中文版

基于 [Chris12089/atlasbss 主分支 ef8bd44](https://github.com/Chris12089/atlasbss/tree/ef8bd446e10f3f26641630f670824d169f239c25) 重新整合。中文界面沿用 [Bss-bee/bss](https://github.com/Bss-bee/bss/tree/36019859ddf535a6f419240cfafd29cc71bddfa5) 和本分支历次修订。各补丁的版本与冲突处理见 [UPSTREAM.md](UPSTREAM.md)。

[鱼缸单文件](https://bot.sunxiaochuan258.de5.net/atlas/bss.lua) · [GitHub 单文件](https://raw.githubusercontent.com/RepoFusionist/bss/main/bss.lua) · [上次发布版](https://github.com/RepoFusionist/bss/tree/fb22d96791c3255dec5023642affa17b61b40a01)

## 本次更新

- 在「玩具 → 记忆配对」中设置自动翻牌、物品黑名单和稀有物品优先级。进入牌盘会暂时隐藏 Atlas，关闭后恢复。触摸或点击卡牌可手动接管本局。选牌长时间未确认时，停止本局的自动翻牌。
- 「采集 → 自动采集」是任务循环总开关。勾选战斗目标后，可在「战斗 → 普通怪刷新」查看出战状态。普通怪计时归零后会留出生成时间。普通采集可被打断，转化和首领战保持原有优先级。开启高层增益期间优先采集会推迟普通怪任务。
- 甲虫王和隧道熊采用专用战斗路线。保留椰子蟹、树桩蜗牛、Mondo 小鸡和凶恶蜜蜂。新增雪熊、蚂蚁挑战和机械熊挑战。突击小鸡仍只计时。
- 「采集 → 转化」分别设置进入椰子落点和使用椰子的背包占用率。两项均开启且满足使用阈值、库存、冷却和田地条件时才会消耗椰子。
- 增加轮换田地、任务角色优先级、田地增益、萤火虫、陨石、徽章、搅拌机、种植器奖励、蜂巢和蜂装功能。保留英文配置键及游戏内部名称。旧配置可继续加载，使用前请检查已有的消耗、替换和删除开关。
- 「设置 → 游戏翻译」优先匹配词库和游戏本身的中文译文。默认开启的在线补译会将未匹配的可见游戏文案发送到 [MyMemory](https://mymemory.translated.net/doc/spec.php)，排除聊天和可编辑输入框。可单独关闭在线补译。
- Webhook、远程控制面板、蜂装删除、贴纸丢弃和蜂巢重抽默认关闭。远程控制面板启用后允许外部服务修改部分设置。密钥、私人服务器链接和 Webhook 地址不参与共享配置导出。

## 本地构建与测试

将 Python 3.10 及以上、darklua 0.19.0、支持 const 语法的 Luau CLI 和 luau-compile 放入 PATH。在仓库根目录运行以下命令。

~~~sh
python tests/verify_sync.py
python build.py
~~~

测试使用模拟的时间、界面、任务、计时器和网络返回值，未连接 Roblox、Delta 或真实翻译服务。运行环境、游戏更新和不同设备的输入行为仍需实机验证。

本项目由第三方维护，保留上游版权声明，遵循 [GNU AGPL-3.0-only](LICENSE)。
