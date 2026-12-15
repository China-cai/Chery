# CheryConnect · 奇瑞智联 iOS App（无 Mac 构建版）

> 这是一个可以在**纯 Windows** 环境构建并安装到 iPhone 的完整 iOS 项目。
> 不需要 Mac，不需要付费开发者账号。

**快速路径** → 看 [WINDOWS_SETUP.md](WINDOWS_SETUP.md) 跟着 3 步走，30 分钟搞定。

## 🚀 你要做的事

```
① 把这个文件夹 push 到 GitHub → 跑 Actions 云构建 → 拿到 .ipa
② Windows 装 AltStore → 数据线推到 iPhone → 完成
```

### 1. GitHub 仓库创建 + push

**方式 A：如果我帮你装好了 Git（PowerShell 脚本）：**
```powershell
# 双击运行: setup-git-and-push.ps1
# 脚本会自动 git init + add + commit，然后让你输入 GitHub 仓库地址
```

**方式 B：手动 GitHub Desktop（最简单）：**
1. 下载 [GitHub Desktop](https://desktop.github.com) 安装
2. 登录你的 GitHub 账号
3. 点 "File → Add Local Repository" → 选这个 CheryConnect 文件夹
4. 点 Publish Repository → 选 GitHub 创建新仓库 → Publish
5. 完成！

**方式 C：GitHub 网页拖文件（零安装）：**
1. github.com/new → 创建空仓库 `CheryConnect`（不要勾 README/gitignore）
2. 仓库页面 → **Add file → Upload files**
3. 把 CheryConnect 文件夹里所有文件**拖拽进去**（包括 .github 目录）
4. Commit message 随便写 → **Commit changes**

### 2. Actions 构建

1. 仓库页面 → 顶部 **Actions**
2. 左侧选 **Build iOS IPA** → **Run workflow** → main 分支
3. 等 5-10 分钟
4. Actions 运行完成 → 页面底部 **Artifacts** → 下载 `CheryConnect-unsigned.zip`
5. 解压 zip → 拿到 `CheryConnect.ipa`

### 3. Windows 安装到 iPhone

详细步骤看 [WINDOWS_SETUP.md](WINDOWS_SETUP.md)：
- 装 AltStore Windows（GitHub Releases 下载）
- 装 Apple Devices App（Microsoft Store）
- iPhone 插 Windows → AltStore Install .ipa → 推送到手机
- iPhone 设置 → VPN与设备管理 → 信任

✅ **打开 CheryConnect → 输入你的奇瑞车主手机号 + 密码 → 开始用**

## 📁 仓库结构

```
CheryConnect/
├── .github/workflows/build.yml   ← GitHub Actions 云构建
├── .gitignore
├── project.yml                   ← XcodeGen 项目描述（无签名）
├── README.md
├── WINDOWS_SETUP.md              ← 📖 Windows 完整安装指南
└── CheryConnect/
    ├── CheryConnectApp.swift     ← @main App 入口 + 5 Tab
    ├── Info.plist
    ├── CheryConnect.entitlements
    ├── CheryVehicleSDK/          ← 嵌入式 SDK（21 Swift + 3 JSON）
    ├── Models/                   ← 4 个展示模型
    ├── Services/                  ← 6 个业务服务
    └── Views/                     ← 14 个 SwiftUI 视图
```

## ⚙️ Actions 构建参数

build.yml 里已经配置好：
- `runs-on: macos-14`
- `CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" CODE_SIGNING_ALLOWED=NO`
- 输出 unsigned `.ipa`，保存在 Artifact 里

## ⚠️ 已知限制

| 限制 | 说明 |
|------|------|
| AltStore 7 天有效期 | 免费 Apple ID 签名只能 7 天，保持 Windows 开着 AltStore 会自动续 |
| iOS ≥ 16.6.1 无 TrollStore | 这个版本以上 TrollStore 不可用，只能用 AltStore |
| 车控密码验证 UI | 部分车型控制前需 RSA 密码验证，目前 Service 层已提供接口，UI 待补 |
| 模拟器不能用 | 云端 API 需要真实 HTTPS 网络 + STSP RSA 真机流程，直接上真机 |

## 🎯 TrollStore 备选（iOS 14 - 16.6.1 强烈推荐）

刷一次永久免签名！任何 .ipa 双击直接装。详细步骤见 [WINDOWS_SETUP.md §第 5 步](WINDOWS_SETUP.md)。

## 🆘 出错了怎么办

把这些信息发给我：
1. GitHub Actions 红色报错（或截图）
2. AltStore 具体报错文字
3. 你的 iOS 版本

我帮你调。