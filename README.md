# Atlas BSS 简体中文版

[Atlas BSS](https://github.com/Chris12089/atlasbss) 的简体中文汉化版本，基于原项目 v1.3.0 构建，以单文件 `bss.lua` 分发。

## 本分支修复

基于 [Bss-bee/bss](https://github.com/Bss-bee/bss/tree/36019859ddf535a6f419240cfafd29cc71bddfa5)，于 2026-12-28 修复两处界面问题。

- 记忆配对黑名单使用内置词库。不同配对模式的同名物品分别更新，缺失的列表按空表处理。
- 只有移动端切换按钮可见时，启动最小化才会隐藏主窗口，防止旧配置导致两个入口同时消失。

## 文件

| 文件 | 说明 |
| --- | --- |
| `bss.lua` | 汉化后的单文件脚本（由原项目源码构建，未混淆） |
| `LICENSE` | GNU AGPL-3.0-only 许可证 |

## 使用

在支持 Luau 的执行环境中加载 `bss.lua` 运行：

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/RepoFusionist/bss/main/bss.lua"))()
```

- `;`：打开 / 关闭主界面（输入框聚焦时无效）
- `Ctrl + F`：打开设置搜索
- `Esc`：关闭搜索

## 汉化说明

- 界面文案、通知、错误提示、悬浮提示与更新日志已汉化为简体中文。
- 下拉选项显示中文，配置存档、配置键和逻辑判断仍使用英文原值，兼容原版配置。
- NPC 名称和专有名词保留英文，例如 `Beesmas`、`Dapper Bear`、`Onett`、`Bee Bear`、`Bucko Bee`、`Riley Bee`、`Honey Bee`。
- 开发页（Dev）保持英文，仅在开发模式下显示。
- 窗口标题为 `Atlas 简体中文版 v1.3.0`。

## 注意事项

- 本仓库为第三方汉化修改版，非原作者官方发布。
- 部分较长的中文标题或提示在窄窗口下可能显示不完整。
- 原项目已知问题：`hive_rj_bee_types`、`hive_mutations_bee_types` 两个下拉框没有选项来源。
- 本项目仅供学习与交流，请遵守游戏服务条款；使用风险由使用者自行承担。

## 致谢与许可

- 原作者：[Chris12089](https://github.com/Chris12089)
- 原项目：[Chris12089/atlasbss](https://github.com/Chris12089/atlasbss)
- 本项目遵循 **GNU AGPL-3.0-only** 许可证，详见 [LICENSE](LICENSE)。原版权与许可声明均已保留。
