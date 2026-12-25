# NotchStats

[中文](README.md) | [English](README.en.md)

一个用 **AppKit + Swift** 写的 macOS **刘海板仪表盘**：鼠标移到屏幕顶部中间（刘海）就展开悬浮面板，里面有系统监控、行情、AI 新闻、AI 学习、专注计时、音乐、GitHub 发现、AI 影响，以及 R1 / 缠论研究入口。

> 单文件 Swift 应用（`main.swift`，约 800 KB），不依赖 Electron，不依赖第三方包，支持 macOS 13+。

![NotchStats 小恐龙插件](docs/notch-dino.png)

## 功能

- **刘海悬浮面板**：悬停在刘海展开、液态拉伸/收缩动画，贴合刘海下方，不常驻胶囊。
- **系统**：CPU / 内存 / 网络 / 电池 / 磁盘卡片、进程 Top、安全内存清理、熄屏、休眠、菜单栏迷你模式、主题、背景天气（雪 / 雨 / 日出 / 月亮）。
- **行情**：BTC / ETH / SOL / BNB / XRP / DOGE + 黄金（PAXG/USDT 现货代理），24h 涨跌、迷你走势、宏观日历（非农 / 美联储 / CPI 等）、AI 市场影响分析。
- **AI 新闻**：聚合新闻标题，面板内中文摘要 / 翻译，支持搜索和分类。
- **AI 学习**：20 篇 AI 入门路线、提示词、测验、间隔复习、学习日报。
- **专注**：番茄钟、自定义倒计时、进度条、跑马灯格言（支持长文，无字数上限）。
- **小恐龙**：刘海面板底部第 13 个插件图标，跳仙人掌小游戏；空格 / ↑ / 点击跳跃，按分数提速，最高分本地保存。
- **音乐**：本地音频文件 / 文件夹，网易云音乐在线搜索（VIP/版权曲可能无法播放）。
- **GitHub 发现**：本周热点 + 分类；可选 `GITHUB_TOKEN` 提高请求额度。
- **AI 影响 / 信息差**：宏观和 AI 影响笔记、每周信息差日报。
- **R1 / 缠论研究入口**：R1 纸面研究（A0/A1）和缠论结构查看。它们只做研究 / 纸面跟踪，**不接 API key、不下单、不碰资金**，需要可选的 NotchTrade 配套应用。
- **提醒与隐私锁**：关键词 / 到价 / 倒计时提醒、指纹或密码锁、提示音、夜间免打扰。
- **中英文界面**、设置、开机自启、扩展中心（剪贴板历史、提醒事项、日历）。

## 环境要求

- macOS 13 Ventura 或更新
- Xcode Command Line Tools（`xcode-select --install`）或 Xcode
- Swift 5 工具链

## 构建与运行

建议 clone 到 `~/NotchStats`（内置开发工具和"安装新版"按钮默认使用这个路径）：

```bash
git clone https://github.com/nanchangj/NotchStats.git ~/NotchStats
cd ~/NotchStats
./scripts/build.sh          # 构建 build/NotchStats.app 并安装到 ~/Applications
```

只构建、不安装、不启动：

```bash
BUILD_ONLY=1 ./scripts/build.sh
```

脚本会生成 `build/NotchStats.app`，复制 `Support/Info.plist` 和 `Resources/`，并做临时签名。也可以直接打开 `build/NotchStats.app`。

启动后把鼠标移到屏幕顶部中间（刘海）即可展开。如果 macOS 首次请求日历 / 提醒事项权限，可以允许，也可以拒绝；不影响其他功能。

> 开源构建使用独立 bundle id `com.notchtrade.notchstats`，和之前的私有本地版本分开。

## 可选集成（未打包）

- **NotchTrade**：交易终端 / 纸面交易 / R1 账本配套应用**不在本仓库**。R1、缠论和"打开看盘"这些入口会寻找 `~/Applications/NotchTrade.app`；没装时会提示找不到。NotchStats 核心功能可以独立运行。
- **DeepSeek Harness / Codex / agent-bridge / notch-progress**：协作工位 / 开发台是给本地 DSH + Codex 工作流用的可选集成；辅助脚本不随仓库分发，面板可能提示缺少脚本。它们不影响构建和核心使用。
- **DeepSeek API**：可选的 AI 翻译 / 摘要会读取本地 `~/.deepseek_api_key`；没有 key 时会回退到其他免费翻译方式，或显示原文。
- **AI logo / 演示音乐 / 学校校徽 / M5 图片**：为商标、版权和隐私考虑已从仓库移除，代码会自动回退。想恢复视觉效果可以把自有素材放进 `Resources/`，文件名见 `Resources/README.md`。

## 数据与隐私

- 设置保存在本机 `UserDefaults`（`com.notchtrade.notchstats`）；进度、R1 镜像等数据在 `~/Library/Application Support/NotchStats/`。
- 网络数据来自公开接口（Binance 现货行情、公开宏观 / AI 新闻页面、GitHub API、网易云搜索等）。内置功能不接 API key、不接券商账户、不执行下单。**NotchStats 不会下单。**
- 日历 / 提醒事项只有在你授权后才会读取；剪贴板历史仅在开启时记录文本，最多 20 条。
- R1 / 缠论 / 行情内容只做研究记录，不是投资建议；历史或模拟表现不代表未来收益。

## 素材

源码会按文件名查找可选图片 / 音频；缺失时会回退到系统图标或文字。想补全视觉可以看 `Resources/README.md`。

## 已知限制

- 这是一个个人仪表盘项目，不是安全加固产品；在含敏感数据的机器上运行前请自行检查代码。
- AI 新闻 / 宏观数据来自公开页面和接口，可能失效或限流。
- 刘海面板针对带刘海的 MacBook 调校；其他显示器也能用，但位置可能需要微调。
- 在线音乐受网易云版权和可用性限制。
- NotchTrade 联动和 R1 账本是可选的，需要另一个独立应用。

## 许可证

MIT —— 见 [LICENSE](LICENSE)。

欢迎 fork、提 Issue、提 PR。
