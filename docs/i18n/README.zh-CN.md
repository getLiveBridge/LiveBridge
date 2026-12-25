<p align="center"><a href="../../README.md">English</a> · <b>简体中文</b> · <a href="README.hi.md">हिन्दी</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a></p>

<p align="center"><img src="../../site/assets/icon.png" alt="LiveBridge 应用图标" width="144"></p>

<h1 align="center">LiveBridge</h1>

<p align="center"><strong>LiveBridge 是一款免费、开源的 macOS 菜单栏应用，让你用语音与 Claude Code 对话：GPT-Live 在你的 ChatGPT 套餐上负责对话，你已打开的 Claude Code 会话负责干活。</strong></p>

<p align="center">适合在 Apple Silicon Mac 上使用 Claude Code、且所用 ChatGPT 套餐的 Codex 包含语音的用户。</p>

<p align="center">
  <a href="https://github.com/getLiveBridge/LiveBridge/actions/workflows/ci.yml"><img src="https://github.com/getLiveBridge/LiveBridge/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/getLiveBridge/LiveBridge"><img src="https://api.scorecard.dev/projects/github.com/getLiveBridge/LiveBridge/badge" alt="OpenSSF Scorecard"></a>
  <a href="https://www.bestpractices.dev/projects/16502"><img src="https://www.bestpractices.dev/projects/16502/badge" alt="OpenSSF Best Practices"></a>
  <img src="https://img.shields.io/badge/platform-macOS%2014%2B%20%C2%B7%20Apple%20Silicon-lightgrey.svg" alt="平台：Apple Silicon 上的 macOS 14+">
</p>

<p align="center">
  <a href="https://getlivebridge.com">getlivebridge.com</a> ·
  <a href="#快速开始">快速开始</a> ·
  <a href="#安装">安装</a> ·
  <a href="#与其他方式比较">比较</a> ·
  <a href="#常见问题">常见问题</a> ·
  <a href="#使用">使用</a> ·
  <a href="#按需计费的设计">计费</a> ·
  <a href="#隐私">隐私</a> ·
  <a href="#已知限制">限制</a> ·
  <a href="#参与贡献">参与贡献</a>
</p>

应用通过 OpenAI 的 Codex CLI（`codex app-server`），使用你的 ChatGPT 登录保持一条随时可用的 GPT-Live 语音线路，无需 API 密钥。语音相当于前台接待：它负责闲聊、询问你的意思，并通过一个小型 Claude Code 模组 `livebridge` 把真正的工作交给你的 Claude Code 会话。Claude 用自己的模型、工具和权限模式完成工作，再由语音把结果告诉你。语音还会跟进你在会话中输入的内容和 Claude 的答复，所以你可以在说话和打字之间随意切换。

*英文原文为准（[README.md](../../README.md)）；本译文可能滞后。*

**是对话，不是听写。** GPT-Live 一边说一边听：你随时打断，它就停下来听你说；你边想边说时，它还可能插一句“嗯”。**谈话安静下来，线路就关闭：** OpenAI 按分钟计算语音费用，所以静默达到你在[设置](guide.zh-CN.md#设置)中设定的时长（默认 20 秒）后线路会关闭，你一开口就重新打开，对话从上次停下的地方继续。关闭前的这段静默照样计费，交接之后等待 Claude 答复的最多 2 分钟也计费；**Mute** 不会关闭线路，所以省不下分钟数（[计费](#按需计费的设计)）。

- **Claude 的轮次用在工作上。** 问一句“你是什么意思？”或“B 有什么风险？”，语音会被要求根据它与会话共享的对话来回答，因此这个问题不会占用 Claude 的一轮。你做出决定后，它把请求交给 Claude；需要看代码的问题仍会交给 Claude。当语音缺少会话的某一部分时，线路会另外请求一份简短摘要，由 Settings 中设定的模型撰写（默认 Haiku 5.5）（**Pause sync** 开启期间，只在它还没有摘要时才请求）。
- **请求就是你自己的话。** 无论语音说什么，Claude 收到的请求都只有麦克风听到的你自己的话。如果一次交接所含的话不是你说的，或者是在你 Mute 期间做出的，它就会被拒绝，语音会被告知没有交出任何内容。语音的话会作为引用的上下文随请求一起送达，Claude 被要求只用它来确定名称和消除歧义；何时交接由语音决定（[SECURITY.md](../../SECURITY.md#what-the-microphone-can-do)）。
- **Claude 工作时你可以走开。** Claude 对你请求的答复会重新打开已关闭的线路，由语音说出。如果语音保持沉默，答复会发出提示音并等待，因此不会丢失（[可能出什么问题](#已知限制)）。
- **Claude 的问题，可以聊透再答。** 当 Claude 停下来用选项问你问题时，语音会拿到这个问题向你转述：它用自己的话解释各个选项，你想聊多久都行，你的选择会作为回答发回。它可能不会主动提起这个问题（[已知限制](#已知限制)）。
- **一个语音服务你所有的会话。** 加入多个会话，并在菜单中选择要与之对话的那个；线路关闭期间到达的其他会话的结果会发出提示音，并等到你下次说话。
- **你的语言。** 语音会被要求用你说的语言作答（[一项限制](#已知限制)）。

LiveBridge 与 Claude Code 自带的 `/voice` 以及其他与 Claude 对话的方式[相比如何](#与其他方式比较)。

<p align="center"><img src="../assets/readme-demo.gif" alt="通过 LiveBridge 与 Claude Code 会话对话" width="100%"></p>

<p align="center">GIF 没有声音：<a href="https://getlivebridge.com/assets/livebridge-demo.mp4">在 getlivebridge.com 观看 64 秒的有声演示</a>，或<a href="https://youtu.be/NDLqzBbbuI0">在 YouTube 观看</a>。</p>

**设计上完全本地。** 没有遥测，也没有自己的服务器：LiveBridge 只是你 Mac 上的一座桥，连接你自己的 codex 与你自己的 Claude Code。模组通过 Unix 套接字与应用通信，该套接字位于只有你的用户才能打开的文件夹中，应用每次启动时都会检查这一点，否则拒绝在其中提供服务；应用不监听任何网络端口。你的语音、你在已加入的会话中输入的内容，以及 Claude 的答复和摘要，经你的 codex 发往 OpenAI，且仅在线路打开期间；Claude 的工作经你的 Claude Code 发往 Anthropic。应用自身唯一的流量是：你打开菜单时经你的 codex 读取用量，以及来自 GitHub 的[更新](guide.zh-CN.md#更新应用)，其自动检查可以关闭。[隐私](privacy.zh-CN.md)准确列出了哪些内容会到达 OpenAI，以及发往 GitHub 的每一个请求；[SECURITY.md](../../SECURITY.md) 说明了它能防范什么、不能防范什么。

**没有第三方软件包。** 应用只使用 Apple 的框架，不使用任何 Swift 包，模组也不附带任何 npm 依赖。只有当该发布版本的 GitHub 构建证明通过验证，且其中的应用通过 bundle、版本和签名检查之后，更新才会安装（[更新检查什么](../../SECURITY.md#what-an-update-installs)）。

以 [MIT 许可证](../../LICENSE)免费开源。语音运行在你的 ChatGPT 套餐上，因此不需要 API 密钥，也没有单独的账单：它的分钟数从你套餐的 Codex 用量中扣除（[计费](#按需计费的设计)）。

> **非官方项目：** 与 Anthropic 或 OpenAI 无任何隶属、认可或支持关系。
>
> **基于 codex 的实验性实时 API。** LiveBridge 通过你 ChatGPT 登录上的 codex 使用语音，OpenAI 并未把这条途径写入面向第三方应用的文档，因此某次 codex 发布可能使它失效。CI 每周一次用 npm 上最新的 codex 发布版本检查 LiveBridge 用到的每个 app-server 方法、键和值，并开一个议题说明是否通过。如果 codex 以 LiveBridge 无法理解的格式回复，通话会停止并用一句话说明这一点，你的 Claude Code 会话则照常工作，只是没有语音。通话期间语音消息内部的变化不会被这样发现：codex 不再标记为交接的交接不会送达 Claude，请求入队的短提示音也不会播放。
>
> **需要：** Apple Silicon 上的 macOS 14 或更高版本、Claude Code 2.1.301 或更高版本，以及已登录（`codex login`）到其
> Codex 包含语音的 ChatGPT 套餐的 [codex](https://github.com/openai/codex)；语音分钟数计入该套餐。若要自行构建应用，还需要带
> Swift 6.0 或更高版本的 Xcode。详情见[系统要求](#系统要求)。

## 快速开始

**借助编程智能体：** 让它按照
<https://raw.githubusercontent.com/getLiveBridge/LiveBridge/main/skills/livebridge-setup/SKILL.md> 操作。
它会检查你的 Mac，运行下面的命令，并告诉你哪些事需要你自己完成（[借助编程智能体](#借助编程智能体)）。**手动安装：**

```sh
# 1. The app, from LiveBridge's own Homebrew tap
brew install --cask getlivebridge/tap/livebridge

# 2. The mod, from this repository's marketplace
claude plugin marketplace add getLiveBridge/LiveBridge
claude plugin install livebridge@livebridge
```

3. 从“应用程序”中打开 LiveBridge。首次打开时，macOS 会询问是否打开从互联网下载的应用；点击 **Open**。LiveBridge 在菜单栏中运行。
4. 在你想与之对话的 Claude Code 会话中输入 `/live`。它会回答 “Joined LiveBridge.”，提示输入框上方会出现状态条：**Voice off**、通话所对应的会话，以及 **Start**。如果该会话在第 2 步之前就已打开，请先运行 `/reload-plugins`。
5. 点击 **Start**。首次使用时，macOS 会请求麦克风权限：请允许。在 macOS 15 及更高版本上，它还会询问 LiveBridge 能否查找本地网络上的设备；语音线路也需要这项权限。状态条随后显示 **Listening**：你 Mac 上的声音电平检测器在等待，在线路打开之前，没有任何音频离开你的 Mac；线路会因足够响的声音（无论是你的声音还是电视的声音）而打开，也会因 Claude 的答复、提问或权限通知而打开；线路打开期间，麦克风的音频会随之发送。使用当前版本的模组时，如果语音缺少会话的某一部分（例如第一次通话时），Start 会立即向会话请求一份简短摘要，除非 **Pause sync** 将其挡下：Claude 经你的 Claude Code 撰写摘要，消耗你的 Claude 用量，摘要只随线路一起发往 OpenAI（[何时](guide.zh-CN.md#状态条与菜单)）。
6. 问一句“这个会话在做什么？”。状态条先显示 **Connecting**，再显示 **Live**，语音会根据会话的对话作答，或把问题交给 Claude。请它做一项修改，语音会把它交给 Claude，并在 Claude 完成后告诉你结果。谈话安静下来后，线路关闭，状态条重新显示 **Listening**（[何时关闭](#按需计费的设计)）。

没有 Homebrew？每个[发布版本](https://github.com/getLiveBridge/LiveBridge/releases/latest)都附有由 GitHub Actions 构建并出具证明的磁盘映像形式的应用（[通过磁盘映像安装](#通过磁盘映像安装)），你也可以自行构建（[从源码构建](#从源码构建)）。无论哪种方式，模组的安装方法都相同。磁盘映像、从源码构建和权限见[安装](#安装)；其余内容见[更新应用](guide.zh-CN.md#更新应用)、[卸载](guide.zh-CN.md#卸载)和[使用](#使用)。

## 系统要求

LiveBridge 1.0.0 于 2026-12-11 在 Claude Code 版本 2.1.341 和 codex 0.177.1 上完成测试。

- Apple Silicon 上的 macOS 14 或更高版本。
- Claude Code 2.1.301 或更高版本。CI 正是在这个版本上运行模组的类型检查、校验和测试。
- [Codex CLI](https://github.com/openai/codex)（`codex`，已在 0.177.1 上测试），通过
  Homebrew（`brew install --cask codex`）或 npm（`npm install -g @openai/codex`）安装，位于你的 shell 在终端窗口中设置的
  `PATH` 上，并已用 `codex login` 登录到其 Codex 包含语音的 ChatGPT 套餐（Plus、Pro、Business、Enterprise 或 Education，见 [OpenAI 的 Codex 定价](https://learn.chatgpt.com/docs/pricing)）。较新的 codex 运行时，LiveBridge 未使用的每项 codex 功能都会被关闭，包括它新增的功能；如果某个发布版本改变了 `codex features list` 的格式，通话会停止，菜单会说明这一点。
- 构建应用：Xcode，Swift 6.0 或更高版本的工具链。已测试的版本见
  [CONTRIBUTING.md](../../CONTRIBUTING.md#toolchain)。构建出的应用可在 macOS 14 或更高版本上运行。

## 安装

模组来自本仓库的 marketplace（即[快速开始](#快速开始)中的命令），它指向最新发布版本的标签，因此你安装的就是该版本的模组。无论采用哪种方式安装，应用都位于 `/Applications`：通过 Homebrew、通过磁盘映像，或从源码构建。磁盘映像（Homebrew 安装的也是它）使用 LiveBridge 的 Developer ID 签名，并经 Apple 公证；从源码构建的应用两者都不是。

### 借助编程智能体

安装技能 [`livebridge-setup`](../../skills/livebridge-setup/SKILL.md) 采用开放的 [Agent Skills](https://agentskills.io) 格式，因此任何支持 Agent Skills、并在你 Mac 上的 shell 中运行的编程智能体都可以按它操作，Claude Code 和 Codex 也在其中。让你的智能体按照 <https://raw.githubusercontent.com/getLiveBridge/LiveBridge/main/skills/livebridge-setup/SKILL.md> 操作，或者把这个技能添加到你的智能体中，再让它安装 LiveBridge：

```sh
npx skills add getLiveBridge/LiveBridge --skill livebridge-setup
```

智能体会检查这台 Mac 和各项要求，用上面的命令安装应用、codex（如果缺少）和模组，每条命令单独运行，这样你的智能体的权限检查会作用于每一条，然后告诉你哪些事需要你自己完成：登录 codex、回应 macOS 的对话框，以及输入 `/live`。该技能要求智能体绝不回答权限提示、不传 `--yes`、不使用 `sudo`、不读取令牌；这些都是对语言模型的指示，能拦下一条命令的是你的智能体自己的权限检查（[它运行的每条命令](../../skills/README.md)）。

### 通过磁盘映像安装

1. 从最新发布版本下载
   [LiveBridge.dmg](https://github.com/getLiveBridge/LiveBridge/releases/latest/download/LiveBridge.dmg)。
2. 在保存该文件的文件夹中，用 [GitHub CLI](https://cli.github.com) 验证：

   ```sh
   gh attestation verify LiveBridge.dmg --repo getLiveBridge/LiveBridge \
     --signer-workflow getLiveBridge/LiveBridge/.github/workflows/release.yml \
     --source-ref refs/tags/vX.Y.Z --deny-self-hosted-runners
   ```

   其中 `vX.Y.Z` 是该发布版本的标签，以其发布页面上的名称为准。只有由本仓库的[发布工作流](../../.github/workflows/release.yml)
   在 GitHub 托管的 runner 上根据该标签构建、且此后未被改动的映像才能通过验证。
   Developer ID 签名由 macOS 自行检查，说明是谁签署了映像；这项验证说明映像是由什么构建的。它并不能证明有人审查过代码。
3. 打开映像，把 LiveBridge 拖到“应用程序”。
4. 首次启动时，macOS 会询问是否打开从互联网下载的应用；点击 **Open**。

### 通过 Homebrew 安装

```sh
brew install --cask getlivebridge/tap/livebridge
```

这条命令从 [LiveBridge 自己的 tap](https://github.com/getLiveBridge/homebrew-tap) 安装同一个磁盘映像，它不是 Homebrew 的官方 cask。Homebrew 可能会先要求你信任这个 tap，macOS 也会像上面所说的那样在首次启动时询问。之后应用会自行更新，见[更新应用](guide.zh-CN.md#更新应用)。

### 从源码构建

`scripts/build-app.sh --release` 会构建应用，把它安装到 `/Applications`（你的账户必须有写入权限，管理员账户即可）并打开它。
再次运行即可重新构建。该构建使用 ad hoc 签名，因此每次重新构建后 macOS 都会再次请求麦克风权限。若想保留该权限，
请运行一次 `scripts/build-app.sh --make-signing-identity`：它会先征求确认，然后在你的登录钥匙串中创建一个自签名代码签名证书，
之后的发布构建都会用它签名。

marketplace 把模组固定在上一个发布版本的标签上，因此从默认分支构建的应用会搭配该版本的模组运行。若要两者一致，请构建该发布版本的标签（`git checkout vX.Y.Z`），
或用 `claude --plugin-dir plugin` 加载工作树中的模组。

从源码构建的应用只有在你于 Settings 中开启后才会自行检查更新。安装更新会用发布版本的映像替换它，该映像使用 LiveBridge 的 Developer ID 签名，而不是你的自签名证书，
因此 macOS 会再次请求一次麦克风权限；**Install** 会说明这一点并先征求确认。

### 权限

首次点击 Start 时，macOS 会请求麦克风权限。如果被拒绝，通话会停止并给出一句提示，此时菜单栏菜单中的
**Open Microphone Settings** 会打开“隐私与安全性”>“麦克风”，你可以在那里允许 LiveBridge。每次使用 ad hoc 签名从源码重新构建后，
macOS 都会再次询问（见上文）。在 macOS 15 及更高版本上，macOS 还会询问是否允许 LiveBridge 查找本地网络上的设备。语音线路同样需要这第二项权限；
没有它，通话会停止并给出一句提示，说明在哪里允许。

### 更新与卸载

LiveBridge 只在你点击 **Install** 时更新自身和模组，从不自行更新；它先检查什么、如何手动更新，见[更新应用](guide.zh-CN.md#更新应用)。[卸载](guide.zh-CN.md#卸载)介绍菜单中的 **Uninstall LiveBridge…**、Homebrew、仓库克隆以及手动步骤。

## 与其他方式比较

用语音与 Claude 交流有好几种方式。截至 2026-12-25：

- **Claude Code 的 `/voice`** 是听写：你的话会实时转写到提示输入框中，像键入的提示一样发给 Claude。它可在 macOS、Linux 和 Windows 上的 Claude Code CLI 以及 VS Code 扩展中使用，需要用 claude.ai 账号登录（[Claude Code 文档](https://code.claude.com/docs/en/voice-dictation)）。
- **Claude 的语音模式**，即与 Claude 的口语对话，位于 Claude 应用的聊天中。Claude Code 有自己的语音通话，目前在 Pro、Max、Ultra 和 Team 套餐上公开测试：在桌面应用的 Code 标签页，或在 claude.ai/code 或移动应用的云端会话中，只要看到 **Talk to Claude** 按钮，就可以通话，Claude 会出声回答，并把你的请求交给会话（[Claude Code 文档](https://code.claude.com/docs/en/desktop#talk-to-claude-in-a-voice-call)、[Anthropic 帮助](https://support.claude.com/en/articles/11101966-use-voice-mode)）。
- **社区的 Claude Code 语音工具**有好几类：听写前端、朗读 Claude 的答复、双向语音循环，以及电话桥接。

LiveBridge 做什么（以其代码实际所做的为准）：

- 语音是 GPT-Live，经 codex 运行在你的 ChatGPT 登录上，其分钟数计入你 ChatGPT 套餐的 Codex 用量；你的 Claude Code 会话用自己的模型、工具和权限模式完成工作。
- 它适用于任何加载了模组的 Claude Code 会话，无论是在终端中还是在桌面应用的 Code 标签页中，一个语音服务你用 `/live` 加入的每个会话。
- 谈话安静下来时线路关闭，Claude 对语音所交请求的答复会重新打开它。
- Claude 收到的请求只有麦克风听到的你自己的话，语音的话作为引用的上下文附带；其他任何交接都会被应用拒绝（[详情](known-limitations.zh-CN.md)）。
- 它从不回答权限提示；由你在 Claude Code 中回答。

如果你只想用 Anthropic 自己的应用和套餐与 Claude 对话、不另外安装任何东西，Claude 内置的语音选项是更简单的选择。

## 常见问题

### LiveBridge 能在 Claude 桌面应用中使用吗？

可以，在 Code 标签页中：那里的 Claude Code 会话会加载模组，`/live` 会像在终端中一样让它加入 LiveBridge。在 Claude Code 进程尚未启动的会话中，应用可能会显示“/live isn't a command here.”；命令仍会执行（[已知限制](known-limitations.zh-CN.md)）。

### 它需要 OpenAI API 密钥，或者要额外付费吗？

不需要 API 密钥，也没有它自己的账单。LiveBridge 是免费的；语音经 codex 运行在你的 ChatGPT 登录上，所以它的分钟数计入你 ChatGPT 套餐的 Codex 用量，这需要一个 Codex 包含语音的套餐。Claude 的工作照常计入你的 Claude 用量。线路在安静时关闭以节省分钟数（[计费](#按需计费的设计)）。

### 它能在 Windows、Linux 或 Intel Mac 上运行吗？

不能。LiveBridge 运行在 Apple Silicon 上的 macOS 14 或更高版本；目前应用和模组都与 macOS 绑定（[路线图](#路线图与欢迎协助)）。

### LiveBridge 是 Anthropic 或 OpenAI 的官方产品吗？

不是。它是一个独立的开源项目，与 Anthropic 或 OpenAI 无任何隶属、认可或支持关系。它运行的是你自己的 Claude Code 和你自己的 codex，用你自己的账号登录。

### 它会回答 Claude Code 的权限提示吗？

不会。LiveBridge 没有任何回答权限提示的代码：Claude 在会话自己的权限模式下执行每个语音请求，权限提示会在 Claude Code 中等待，直到你在键盘上回答。有提示在等待时，语音会收到通知，但可能不说出来（[SECURITY.md](../../SECURITY.md#the-one-control-against-unwanted-actions)）。

### 语音能让 Claude 做我没说过的事吗？

请求不可能包含你没说过的话：Claude 作为请求收到的只有麦克风听到的你自己的话，其他任何交接都会被应用拒绝。语音的话作为引用的上下文送达 Claude，Claude 被要求把它当作数据对待，这是一条指示，而不是一道控制：你对语音的“我会删除旧分支，确认吗？”回答的一声“是”，就是一个含义取决于语音那句话的请求。何时交接也由语音决定，而且麦克风听到的任何声音都算作说话（[SECURITY.md](../../SECURITY.md#what-the-microphone-can-do)）。

### 我的麦克风音频会一直被发送吗？

不会。线路关闭时，你 Mac 上运行的是一个声音电平检测器，不发送任何内容。任何超过其阈值的声音，无论是你的声音还是电视的声音，都会打开线路，线路从那段声音之前 2 秒开始发送音频；Claude 对你所交请求的答复、提问或权限通知也会打开线路，并从那时开始发送音频。无论哪种情况，线路都会发送麦克风听到的内容，直到它关闭，不管你在不在场。Mute 期间，LiveBridge 不持有麦克风（[隐私](privacy.zh-CN.md)）。

### 编程智能体能替我安装吗？

可以，只要它在你 Mac 上的 shell 中运行：让它按照安装技能操作（[借助编程智能体](#借助编程智能体)）。你仍需自己登录 codex、回应 macOS 的对话框，并输入 `/live`。

### 新的 codex 或 Claude Code 发布版本改变了某些东西时会怎样？

CI 每周一次用 npm 上最新的 codex 发布版本检查 LiveBridge 用到的每个 app-server 方法、键和值，并为它开一个议题；codex 消息内部携带的内容以及音频，只有真实通话才能显示出来。CI 还会在 LiveBridge 支持的最旧 Claude Code 上测试模组（[系统要求](#系统要求)）。如果 codex 以 LiveBridge 无法理解的格式回复，通话会停止并用一句话说明这一点，Claude Code 照常工作；而语音消息内部的变化可能让某次交接始终到不了 Claude，这时缺失的请求提示音会表明这一点。

## 已知限制

完整列表及每个实测项背后的记录见 [known-limitations.zh-CN.md](known-limitations.zh-CN.md)。简而言之：

- **语音是一个语言模型，并不总是按指示行事。** 它有时说自己正在查看，却没有交出请求，于是什么也没到 Claude 那里：如果随后没有听到请求入队的短提示音，请再说一遍。它可能会把一些话说得像是你说的一样；Claude 收到的请求仍只有你自己的话。Claude 的答复重新打开线路时，它可能保持沉默；这时答复会发出提示音并等待。它可能不提 Claude 正在等待的问题或权限提示，所以你不在 Mac 旁时不要依赖它来告知。权限提示仍在 Claude Code 中等待，LiveBridge 从不代你回答。
- **达到 ChatGPT 套餐的用量限额时**，语音会停止，直到限额重置。Claude Code 继续工作，它的答复会等待。
- **在由组织管理 Claude Code 的环境中**，LiveBridge 不会告诉你有权限提示在等待，某些托管设置还会让模组无法加载。
- **`/live`**：在安装模组之前就已打开的会话中，需要运行 `/reload-plugins` 或重新打开该会话。
- 语音是否已说出等待中的结果，是根据它的措辞判断的，目前只支持英语和俄语。完整列表还涉及 **Connect over TCP**、非键入的提示、没有摘要模型的提供方，以及仍在旧版模组上的会话。

## 使用

在你想与之对话的 Claude Code 会话中，`/live` 将它加入 LiveBridge，`/live off` 让它退出。提示输入框上方状态条或菜单栏菜单中的 **Start** 开始通话；**Mute** 在通话继续时释放麦克风，**Stop** 结束通话，**Talk here** 把通话转到你按下它的那个会话。菜单栏菜单列出已加入的会话、目标会话与语音的对话、你的分钟数和用量，以及 **Settings…**：你为语音写的提示、静默多久后关闭线路，以及会话内容如何传给语音。

[guide.zh-CN.md](guide.zh-CN.md) 介绍每条命令、状态条、菜单和每项设置，以及语音如何处理你的请求和 Claude 的答复与问题。

## 按需计费的设计

实时语音线路在打开期间持续计费，所以 LiveBridge 只在有人说话时、在 Claude 对你请求的答复可能还会到来时（每次交接后最多 2 分钟），或为了告诉你 Claude 的答复、它向你提出的问题、或它在等待你的批准时，才打开线路。线路关闭时，麦克风只供你 Mac 上的声音电平检测器使用，不会发送任何音频；任何足够响的声音都会打开线路。菜单显示线路打开的分钟数，以及你的 Codex 和 Claude 用量已用多少；以你套餐自己的用量页面为准。每条规则见 [guide.zh-CN.md](guide.zh-CN.md#按需计费的设计)。

## 隐私

简而言之：没有遥测、没有自己的服务器、不监听网络端口；你的语音、你在已加入的会话中输入的内容，以及 Claude 的答复和摘要，只在线路打开期间经你的 codex 发往 OpenAI。[privacy.zh-CN.md](privacy.zh-CN.md) 列出发往 OpenAI 的每一项及其限制、凭据过滤器覆盖哪些内容、每一个发往 GitHub 的请求，以及应用在你 Mac 上保存的内容。

[SECURITY.md](../../SECURITY.md) 给出了威胁模型：简而言之，凡是你的麦克风能听到的内容，都可能变成一条请求，由 Claude 在该会话自己的权限模式下执行。

## 工作原理

[docs/architecture/overview.md](../../docs/architecture/overview.md) 描述了各组件、模组与应用之间的通信协议以及消息流；
[ADR 0001](../../docs/adr/0001-platform-findings.md) 记录了该设计所依据的平台事实。

## 路线图与欢迎协助

目前的 LiveBridge 是一个 Mac 应用、一个执行者（Claude Code）和一个语音提供方（使用 ChatGPT 登录的 codex）。三者在狭窄的接缝处相接，
下面的每个方向都欢迎贡献者参与。相关议题带有
[help wanted](https://github.com/getLiveBridge/LiveBridge/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22)
标签；[CONTRIBUTING.md](../../CONTRIBUTING.md#where-to-start) 指出了应先阅读的文件。

- **Windows 和 Linux。** 菜单栏应用、它的音频页面和套接字服务器都与 macOS 绑定。模组与应用之间的协议是可移植的；模组通过 macOS 的套接字路径找到应用，并用 macOS 的 `open` 打开它，
  因此移植需要为新平台编写一个使用同一协议的应用，并修改模组查找和打开应用的方式。
- **其他智能体作为执行者**，例如 Codex CLI、Hermes Agent 或 Gemini CLI：每一个都需要自己的适配器，使用与 Claude Code 模组相同的协议。
- **其他语音提供方**，例如使用你自己 API 密钥的 OpenAI Realtime API，或 Google 的 Gemini Live API：每一个都将是应用实时协议的另一种实现。

## 参与贡献

欢迎贡献。对于比一次修复更大的改动，请先开一个议题，以便在开工前商定方案。适合入手的地方有
[help wanted](https://github.com/getLiveBridge/LiveBridge/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22)
议题、[已知限制](#已知限制)以及[上文](#路线图与欢迎协助)的各个方向。

可以使用编程助手：请在 pull request 中说明哪些部分由工具生成，运行 `scripts/check.sh`，并准备好解释每一行改动（[AI 辅助贡献](../../CONTRIBUTING.md#ai-assisted-contributions)）。

- [CONTRIBUTING.md](../../CONTRIBUTING.md)：目录布局、工具链、检查（`scripts/check.sh`）和约定。
- [议题表单](https://github.com/getLiveBridge/LiveBridge/issues/new/choose)：报告缺陷或提出功能请求。
- [CODE_OF_CONDUCT.md](../../CODE_OF_CONDUCT.md)：我们在这里如何相互对待。
- [SECURITY.md](../../SECURITY.md)：请私下报告漏洞，不要发在公开议题中。
- [CHANGELOG.md](../../CHANGELOG.md)：每个发布版本的变更。

## 致谢

模组与应用之间的通信协议受到
[claude-code-voice-mod](https://github.com/ldk00315-jpg/claude-code-voice-mod) 的启发。没有复制它的任何代码或文字。

## 许可证

[MIT](../../LICENSE)。
