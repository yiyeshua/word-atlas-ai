<div align="center">

# 词光 · Word Atlas — Android 移植版

**把单词变成画面，让复习有迹可循 —— 现在装进口袋。**

基于开源项目 [词光 Word Atlas](https://github.com/designfuchen/word-atlas) 的 Android 移植：用 Capacitor 把纯 React 前端打包成可离线使用的原生 APK。

[![Code: MIT](https://img.shields.io/badge/Code-MIT-17283B?style=flat-square)](LICENSE)
[![Dataset: CC BY 4.0](https://img.shields.io/badge/Dataset-CC_BY_4.0-AD5038?style=flat-square)](CONTENT_LICENSE.md)
[![Platform: Android](https://img.shields.io/badge/Platform-Android-3DDC84?style=flat-square&logo=android)](BUILD.md)

</div>

---

## 这是什么

上游「词光」是一款以插画和语境为核心的雅思背词应用：7,298 个词条、一词一画、英美发音、FSRS 间隔复习、WebGL2 词汇星图，本地优先、无需账号。

**本仓库是它的 Android 移植版**，目标是让这款工具能作为真正的 App 装在手机上离线使用。前端代码沿用上游（React 19 + TypeScript + Vite），外壳改用 **Capacitor**（Android WebView），不涉及 Rust / Tauri。

> 上游项目由 [@designfuchen](https://github.com/designfuchen) 制作，本移植版仅做打包与移动端适配，词库与素材版权归原作者所有。

## 与上游的区别

| | 上游词光 | 本移植版 |
| :--- | :--- | :--- |
| 形态 | Web 应用 / iOS 原生 App | **Android APK**（WebView 壳） |
| 前端 | React 19 + Vite | 相同，沿用上游代码 |
| 打包 | — / Tauri（iOS） | **Capacitor 7 + Gradle**，JDK 21 / SDK 36 |
| 资源路径 | Web 部署 | 相对路径 `./`，适配本地 WebView |
| 媒体资源 | 在线 + 缓存 | 完整打包进 APK，可离线使用 |

## 构建 Android APK

完整说明见 [BUILD.md](BUILD.md)。简要流程（Git Bash，Windows 环境）：

```bash
npm ci                 # 安装前端依赖
npm run build          # 构建前端到 dist/
npx cap sync android   # 同步资源到 Android 工程
bash build-apk.sh      # 编译并签名，产出 APK
```

产物：`android/app/build/outputs/apk/release/app-release.apk`

**已验证的构建结果**（2026-12-13）：包名 `com.evan.wordatlas`、versionName `1.0`、应用名「词光」、minSdk 24 / targetSdk 36、v2 签名、权限仅 `INTERNET`。完整版 APK 约 639MB（含全部插画与录音）。

构建环境已固化在 `build-apk.sh` 与 `BUILD.md` 中：JDK 21、Android SDK 36、本地 Gradle 8.14.3、国内 Maven 镜像、Vite 相对路径。首次全量构建因 3.7 万个媒体文件较慢（约 20 分钟），后续增量构建很快。

> **注意**：签名证书（`android-signing/word-atlas.jks`）与密码配置被 `.gitignore` 排除，**不在本仓库中**。自行构建前需按 `BUILD.md` 生成自己的证书并配置 `android/keystore.properties`。

## 前端本地运行

需要 Node.js 20+ 和 npm：

```bash
npm ci
npm run dev        # 打开 http://localhost:5188
npm test           # 单元测试
npm run check:atlas  # 词库结构与媒体校验
```

## 数据

词库与媒体资源完整收录于本仓库：

| 资源 | 内容 | 入口 |
| :--- | :--- | :--- |
| 词条 | 7,298 条，CEFR A1–C2、19 个话题 | [JSON](data/word-atlas.json) · [CSV](data/word-atlas.csv) |
| 例句 | 14,596 条，附中文翻译 | [字段说明](docs/dataset.md) |
| 插画 | 7,298 幅 WebP + 缩略图 | [img/](public/atlas/img/) · [thumb/](public/atlas/thumb/) |
| 录音 | 22,905 段英音/美音/例句朗读 | [audio/](public/atlas/audio/) |

## 授权

| 范围 | 许可 |
| :--- | :--- |
| 应用代码（上游 + 本移植版改动） | [MIT](LICENSE) |
| 词库文本、插画、录音、音效 | [CC BY 4.0](CONTENT_LICENSE.md)，署名 Word Atlas contributors（词光） |

应用为本地优先，无账号，学习进度保存在设备本地。内容由生成式 AI 与 ElevenLabs 制作，未经逐条人工审校；非官方雅思词表。

[English](README.en.md) · [完整打包文档](BUILD.md)
