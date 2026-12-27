# GitWan（极玩开源）

> **现代极客卡片风的跨平台开源项目发现与沉浸阅读平台（Web 在线版 · Flutter Android / iOS）**
>
> 🌐 **在线网页版（GitHub Pages）**：https://buguoshixc.github.io/gitwan/
>
> 融合“双列瀑布流的轻快逛街感”与“GitHub 开发者工具的实用深度”——零后端、零月费云端早报流水线，支持社区 **Fork 一键自建 & 免编译切换数据源**。

---

## ✨ 核心亮点

- **零成本云端内容池（方案 A）**：GitHub Actions 每日定时混合选品（Trending HTML 容错抓取 + GitHub Search 7d/30d 新仓 + 8 大内置技术栈），默认直接通过 `GITHUB_TOKEN` 调用 **GitHub Models** 合并批处理洗稿（全天仅 4~6 次请求，0 元成本、Fork 零密钥配置），推送至 orphan `data` 分支；异常时自动降级原版英文元数据，绝不断更。
- **双列瀑布流发现 & 60 天滚动中文池**：消费按周分片的千级中文精编池，下拉「换一批」新批次顶部插入并以「上次看到这里」分割线分隔；进入实时英文搜索自动切「原仓极客卡」并在顶部提供手动「AI 批量翻中文」按钮，绝不后台偷跑 Token。
- **精编每日开源早报**：14 天冷却去重（Star 翻倍豁免并标注 `🔥 热度再起`），含趋势速览、8~12 张精编项目大卡、往期日历回溯，以及底部 **「一键离线缓存本期 README」**（地铁无网精读）。
- **两段式详情 + 原生 Markdown 沉浸阅读器**：
  - 图文详情页：多图轮播 + 手势缩放预览、真实 Star / Follow、本地稍后读 / 收藏夹 / 私密笔记分离、一键复制 **「Agent 安装提示词」**；
  - 原生沉浸阅读器：自动探测仓库自带中文 README（`README_zh.md` / `README_CN.md` / 顶栏链接）一键切换、自动折叠 shields 徽章、按亮暗主题解析 `<picture>` 与 `#gh-dark-mode-only`/`#gh-light-mode-only` 双图、相对路径自动补全 raw URL、语法高亮代码块一键复制、浮动 TOC 目录、浅色/深色/护眼羊皮纸三套阅读主题、复杂 HTML 一键切 WebView 原文兜底。
- **双轨订阅与 GraphQL Release 雷达**：8 大高活跃技术栈自由订阅 + 自定义/AI 频道；底层用 **GitHub GraphQL 别名批量查询**（单次 40~50 仓）追踪「置顶核心仓 + 最近 Star 前 60 活跃仓」正式版发布，默认过滤 `prerelease`/`draft`，支持单仓静默与 AI 升级亮点提炼。
- **GitHub Device Flow + PAT 双登录**：零后端设备码登录 + PAT 兜底，游客免登录可完整浏览静态池；登录后展示 API 剩余配额、同步真实 Star/Following，所有凭证均经 Android Keystore / iOS Keychain 硬件加密存储。
- **4 大 OpenAI 兼容 AI 场景**：支持 DeepSeek / OpenAI / OpenRouter / 硅基流动 / 本地 Ollama 与任意自定义接口，内置每日 Token 预算控制、SSE 流式输出与系统提示词防注入声明：
  1. AI 自然语言探索；
  2. README 底部 AI 伴读抽屉（按章节切片提取 6,000~8,000 字省 Token + 单章节按需翻译）；
  3. Release 亮点提炼（新增特性 / 破坏性变更 / 升级建议，SQLite 本地缓存）；
  4. AI 生成自定义频道规则（严格 JSON 校验后永久本地生效）。
- **本地可解释兴趣画像**：7 天半衰期衰减 + 抗噪门槛（隐式深度阅读需 ≥2 个同类仓库），个人页透明展示每条兴趣证据并支持逐项移除/恢复、隐私开关与一键彻底清空。

---

## 🏗️ 系统架构

```mermaid
flowchart LR
  subgraph GH_CI["GitHub Actions（每日 06:30 UTC+8）"]
    F1["混合选品\nTrending + Search + 8 大栈"]
    F2["三层封面提取\nREADME 图 -> 自定义 Social -> Poster"]
    F3["方案 A 批处理洗稿\nGitHub Models / 自定义 LLM / 降级"]
    F1 --> F2 --> F3
  end

  subgraph DATA["Orphan data 分支"]
    D1["manifest.json"]
    D2["daily/YYYY-MM-DD.json"]
    D3["channels/{stack}.json"]
    D4["feed/weeks/YYYY-Www.json"]
  end

  subgraph APP["GitWan Flutter App"]
    NET["Dio 多源回退\n自定义源 -> Pages -> jsDelivr"]
    DB["Drift SQLite\n离线缓存/收藏/笔记/行为画像"]
    SEC["FlutterSecureStorage\nGitHub Token & AI Key"]
    UI["4 Tab 瀑布流 & 原生沉浸阅读器"]
    NET --> DB --> UI
    SEC --> NET
  end

  F3 --> DATA --> NET
  APP <--> GH["GitHub REST & GraphQL API"]
  APP <--> LLM["用户自选 OpenAI 兼容模型"]
```

---

## 🚀 零成本 Fork 自建（甚至免编译复用官方 APK）

社区用户只需 3 步即可拥有完全属于自己的每日开源早报与技术栈内容池，**无需搭建 Flutter 环境、无需购买任何 API Key**：

1. **Fork 本仓库**到你的 GitHub 账号。
2. **启用 GitHub Actions 与 Pages**：
   - 在你的仓库 `Actions` 页面启用并手动触发一次 **Daily GitWan Data Pipeline**（Workflow 默认使用仓库自带 `GITHUB_TOKEN` 与 `models: read` 权限，0 密钥配置；如需切自选模型，可在 `Settings → Secrets` 添加 `LLM_API_KEY`、`LLM_BASE_URL`、`LLM_MODEL`）；
   - 在 `Settings → Pages` 中将 Source 设为 **Deploy from a branch**，分支选择 `data`、目录选择 `/ (root)`。
3. **免编译切换数据源**：
   - 直接下载本仓库 [GitHub Releases](https://github.com/buguoshixc/gitwan/releases) 的官方 APK 安装；
   - 打开 App 进入 **「我的 → 设置 → 数据源」**，将自定义静态数据源填入 `https://<你的用户名>.github.io/gitwan`（或 `https://cdn.jsdelivr.net/gh/<你的用户名>/gitwan@data`），点「多源测速」即可立即生效！

---

## 🛠️ 本地开发与验证

### 1. 数据管线（`pipeline/`）

```bash
cd pipeline
npm install
npm run typecheck
npm test

# 本地试跑（默认自动降级，传入 GITHUB_TOKEN 提升 Search API 限额）
npm run run-pipeline -- --out-dir ./out
```

### 2. 网页版客户端（`web/`）

```bash
cd web
npm install
npm run dev      # 本地开发预览
npm run build    # TypeScript 类型检查 + 生产构建（输出至 web/dist）
```

推送至 `main` 分支（修改 `web/**`）后，`.github/workflows/deploy-web.yml` 会自动构建并将网页版与 `data` 分支 JSON 数据同源合并发布到 GitHub Pages（`https://<你的用户名>.github.io/gitwan/`），与 Android 客户端共用同一份静态数据源且互不干扰。

### 3. Flutter 客户端（`app/`）

```bash
cd app
flutter pub get
dart run build_runner build
flutter analyze
flutter test

# 构建调试包 / 发布包
flutter build apk --debug
flutter build apk --release
```

可通过 `--dart-define` 在编译期自定义仓库与 OAuth Client ID：

```bash
flutter build apk --release \
  --dart-define=GITWAN_REPO_OWNER=your-name \
  --dart-define=GITWAN_REPO_NAME=gitwan \
  --dart-define=GITWAN_GITHUB_CLIENT_ID=your-oauth-client-id
```

---

## 🔐 安全与隐私原则

- 仓库中不包含任何真实 API Key、GitHub Token 或 Android 签名密钥。
- 本地签名 Keystore 请置于已被 `.gitignore` 忽略的 `.secrets/` 目录；GitHub Actions 自动发布签名包请配置以下 4 个 Secrets：
  - `ANDROID_KEYSTORE_BASE64`
  - `ANDROID_KEYSTORE_PASSWORD`
  - `ANDROID_KEY_ALIAS`
  - `ANDROID_KEY_PASSWORD`
- 客户端全部敏感凭证使用 `flutter_secure_storage`（Android Keystore / iOS Keychain）加密保存；全部用户行为画像与私密笔记仅存手机本地 SQLite。

---

## 📄 开源协议

MIT License. 详见设计蓝图 [DESIGN_BLUEPRINT.md](./DESIGN_BLUEPRINT.md)。
