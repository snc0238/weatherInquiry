[README.md](https://github.com/user-attachments/files/29844976/README.md)
# 易词典 · EasyDict for HarmonyOS

> 一款简洁、纯净、离线可用的英语词典 App，基于 **HarmonyOS（ArkTS / ArkUI）** 原生重构。

本项目是 Android 版 [EasyDict](https://github.com/QX-Tao/EasyDict) 的 **HarmonyOS 移植版**，在保留原版交互与视觉风格的基础上，使用鸿蒙原生的 ArkTS 语言与 ArkUI 声明式框架重新实现，适配 HarmonyOS NEXT 设备。

- 🔗 本项目仓库：https://github.com/snc0238/EasyDict_HarmonyOS
- 🔗 原项目（Android）：https://github.com/QX-Tao/EasyDict

---

## ✨ 功能特性

- **单词查询**：调用有道词典接口，展示音标、释义、词性、复数/时态等词形变化。
- **详情页**：例句、短语、同/反义词、网络释义，以及**柯林斯高阶**与**英英**双词典分栏展示。
- **发音**：单词、例句、每日一句均支持真人发音（基于 AVPlayer）。
- **麦克风语音输入**：集成 Core Speech Kit 语音识别，说话即可查词。
- **每日一句**：每日英语美句，支持朗读与收藏。
- **单词本 / 生词本**：本地收藏与单词本管理，离线可查。
- **搜索历史**：自动记录查询历史，快速复查。
- **词典卡片自定义**：可自由开关首页各词典卡片的显示与顺序。
- **语法检查**：英文文本语法纠错。
- **主题与个性化**：主题色切换、欢迎页倒计时等个性化设置。
- **离线词典**：内置本地 RDB 数据库，无网络也能查词。

## 🛠 技术栈

- **语言**：ArkTS（TypeScript 超集）
- **UI 框架**：ArkUI 声明式开发范式
- **本地存储**：关系型数据库 RDB、Preferences（用户设置）
- **音频**：AVPlayer
- **语音识别**：Core Speech Kit
- **网络**：@ohos.net.http
- **目标平台**：HarmonyOS NEXT（phone / tablet / 2in1）

## 📦 环境要求

- DevEco Studio（推荐最新稳定版）
- HarmonyOS SDK（API 对应工程 `build-profile.json5` 配置）
- 一台 HarmonyOS NEXT 真机或模拟器

## 🚀 构建与运行

1. 使用 DevEco Studio 打开本工程根目录。
2. 等待 `hvigor` 同步依赖完成。
3. 使用调试签名或个人签名配置进行签名（`File → Project Structure → Signing Configs`）。
4. 连接真机 / 启动模拟器，点击 **Run** 或执行 `hvigorw assembleHap` 构建 HAP，安装后运行。

## 📁 目录结构

```
entry/src/main/ets/
├── entryability/        # 应用入口 Ability
├── pages/               # 各页面（首页、详情、单词本、设置、关于等）
├── ...                  # 组件、工具类、数据模型、ViewModel 等
```

## 📄 关于原项目

本项目是对 [QX-Tao/EasyDict](https://github.com/QX-Tao/EasyDict)（Android / Kotlin）的鸿蒙移植与复刻，感谢原作者 [@QX-Tao](https://github.com/QX-Tao) 的开源工作。词典数据来源与原版一致。

## 📜 许可证

本项目遵循原项目的开源许可协议。第三方素材（图标等）版权归各自作者所有。

---

> 如有问题或建议，欢迎在 [Issues](https://github.com/snc0238/EasyDict_HarmonyOS/issues) 中反馈。
