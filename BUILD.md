# 词光 · Word Atlas Android 打包说明

本目录是基于开源项目 [词光 Word Atlas](https://github.com/designfuchen/word-atlas) 的 Android 移植版。
前端是纯 React 19 + TypeScript + Vite，因此采用 **Capacitor**（Android WebView 壳）打包，
不使用 Tauri / Rust 内核。`src-tauri/` 目录是早期尝试的残留，最终产物与其无关。

代码 MIT，词库文本/插画/录音 CC BY 4.0（署名 Word Atlas contributors（词光））。

## 一键构建

在 Git Bash 中执行：

```bash
bash build-apk.sh
```

脚本做两件事：
1. 设置 JDK21 / Android SDK 环境变量
2. 调用本地 Gradle 执行 `assembleRelease`（绕过 wrapper 下载）

产物位置：

```
android/app/build/outputs/apk/release/app-release.apk
```

已复制一份好找的命名版：

```
releases/词光-WordAtlas-v1.0.apk
```

## 已验证的构建结果（2026-12-13）

- 包名 `com.evan.wordatlas`，versionName `1.0`（versionCode 1），应用名“词光”
- minSdk 24 / targetSdk 36 / compileSdk 36
- APK 体积约 **639MB**（含全部 7,298 张插画 + 22,905 段录音，属完整版；嫌大可做精简版）
- 签名：v2 scheme，证书 CN=Word Atlas / OU=Evan，SHA-256 `e8139be6...f837a886`
- 权限仅 `INTERNET` + Capacitor 的动态广播权限，无多余敏感权限
- 首次全量构建：资源哈希+压缩约 20+ 分钟；取消后续跑因增量复用仅 2 分 29 秒完成
  （125 个任务中 122 个 UP-TO-DATE，只执行了 3 个）——**所以中途取消不会丢进度，重跑很快**

## 已固化的配置（不要重复排查）

| 项目 | 值 |
| --- | --- |
| 打包方案 | Capacitor 7 + Android Gradle Plugin |
| JDK | `D:\Android\jdk-21.0.13.1+2`（Microsoft OpenJDK 21，AGP 要求） |
| ANDROID_HOME / ANDROID_SDK_ROOT | `D:\Android\Sdk` |
| Android platform | 36（`android/variables.gradle` 中 compileSdk / targetSdk = 36） |
| minSdkVersion | 24 |
| Build-tools | 36.0.0 |
| Gradle | 8.14.3，本地解压于 `/d/Android/gradle-dist/gradle-8.14.3/bin/gradle.bat` |
| 国内 Maven 镜像 | 阿里云 google / gradle-plugin / public，写在 `android/build.gradle` |
| 应用 ID | `com.evan.wordatlas` |
| 应用名 | 词光 |
| WebDir | `dist`（`capacitor.config.ts`） |
| 签名证书 | `android-signing/word-atlas.jks`（不入库，需自行生成） |
| 证书别名 | `wordatlas` |
| 证书密码 | 见你本机 `android/keystore.properties`（**勿提交到公开仓库**） |
| 签名配置 | `android/keystore.properties` + `android/app/build.gradle` |
| Vite 资源路径 | `base` 由 `TAURI_ENV_PLATFORM` 决定用 `./`，Web 部署用 `ATLAS_BASE` |

## 签名证书若丢失，重建命令

```bash
# 把 <你的密码> 替换成自己设定的密码（store 与 key 可用同一密码）
keytool -genkey -v -keystore android-signing/word-atlas.jks \
  -alias wordatlas -keyalg RSA -keysize 2048 -validity 10000 \
  -storepass <你的密码> -keypass <你的密码> \
  -dname "CN=Word Atlas, OU=Evan, O=Personal, L=Shenzhen, ST=Guangdong, C=CN"
```

然后把 `android/keystore.properties`（**不要提交**）配置为：

```properties
password=<你的密码>
keyAlias=wordatlas
storeFile=<word-atlas.jks 的绝对路径>
```

`android/keystore.properties` 与 `android-signing/*.jks` 都已被 `.gitignore` 排除，不会进入公开仓库。

## 前端更新后重新打包

```bash
npm run build          # 产出 dist/
npx cap sync android   # 复制 dist/ 到 android/app/src/main/assets/public
bash build-apk.sh      # 编译并签名
```

## 踩坑记录

1. **GitHub clone 极慢**：约 37,761 个文件，GitHub 源 ~50KB/s。改用 GitCode 镜像
   `https://gitcode.com/gh_mirrors/wo/word-atlas.git` 后 2 分钟完成。
2. **Tauri 方案已放弃**：Rust 交叉编译 Android target 长期卡住（rustup 缓存清华源
   404、手动安装 rust-std 目录结构错误、libtauri 编译十余分钟无产物），用户取消后
   切换到 Capacitor。纯 Web 前端不需要 Rust 内核。
3. **Gradle wrapper 下载极慢**：官方 `services.gradle.org` 10 分钟只下 11MB；腾讯云
   镜像 89% 断线且续传失败。最终从阿里云镜像下载完整包，用 JDK 的 `jar.exe xf`
   解压（PowerShell `Expand-Archive` 与 Python `zipfile` 均因路径/删除保护失败）。
   构建脚本直接用本地 Gradle，不再走 wrapper。
4. **JDK17 编译失败**：报“无效的源发行版：21”。Capacitor 7 / AGP 需要 JDK 21，
   已安装 Microsoft JDK 21 并更新脚本中的 `JAVA_HOME`。
5. **AndroidX 要求 compileSdk 36**：`androidx.core:core-ktx:1.17.0` 需要 SDK 36，
   已安装 `platforms;android-36` + `build-tools;36.0.0` 并把 variables.gradle 改回 36。
6. **Vite base 路径**：本地 WebView 用 `file://` 协议加载资源，必须让 `vite.config.ts`
   在打包时输出相对路径 `./`，否则 APK 打开白屏。
7. **network_security_config.xml**：已创建并挂到 `AndroidManifest.xml`，
   默认禁止明文流量，仅信任系统证书。
8. **资源量巨大导致打包慢**：`assets/public` 有 37,657 个文件（7,298 张插画 +
   22,905 段录音 + 词库数据），`mergeReleaseAssets` / `compressReleaseAssets` /
   D8 / 打包签名合计约 20 分钟，属正常现象，不是卡死。判断标准：Gradle daemon
   进程 CPU 是否持续占用（可用 `Get-Process java` 采样）。

## 数据与许可遵循

- 应用代码：MIT
- 词库文本、插画、录音：CC BY 4.0，署名 "Word Atlas contributors（词光）"
- 应用为本地优先，无账号，学习进度保存在设备本地。
