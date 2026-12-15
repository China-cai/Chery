# 🖥️ Windows 无 Mac 安装 CheryConnect 到 iPhone

整条链路 **不需要 Mac**，不需要付费开发者账号，只有 3 步：

```
① GitHub Actions 云构建 unsigned .ipa  →  ② 下载到 Windows  →  ③ AltStore 推送到 iPhone
```

**预估总耗时**：GitHub Actions 5-10 分钟 + AltStore 安装 10 分钟。

---

## 📋 前置准备清单

| 东西 | 获取方式 |
|------|----------|
| GitHub 账号 | [github.com](https://github.com) 免费注册 |
| Apple ID | 你自己的（免费，用 AltStore 重签名需要）|
| AltStore Windows | [GitHub Releases 下载](https://github.com/rileytestut/AltStore/releases) → 下载 `AltStore-Setup.msi` |
| Apple Devices App | Windows Store 搜 "Apple Devices" 安装（新版 iTunes）|
| 数据线 | iPhone 连 Windows 的 USB-C / Lightning |
| .NET Desktop Runtime | AltStore 需要，下载 [.NET 8](https://dotnet.microsoft.com/download/dotnet/8.0) 或 AltStore 首次启动时会提示装 |

---

## 第 1 步：上传代码到 GitHub

1. [github.com/new](https://github.com/new) 创建新仓库，比如叫 `CheryConnect`
2. **不要初始化 README / gitignore**（保持空仓库）
3. 把你本地的整个 `CheryConnect/` 文件夹（包含所有 Swift 源码、project.yml、.github/ 目录）push 上去

**Windows 上 Git 命令（如果你没装 Git）：**
```bash
# 1. 安装 Git: https://git-scm.com/download/win

# 2. 在 CheryConnect/ 文件夹里右键 → Git Bash Here
git init
git add .
git commit -m "Initial commit: CheryConnect iOS App"
git branch -M main
git remote add origin https://github.com/<你的用户名>/CheryConnect.git
git push -u origin main
```

**或者拖上去（最简单）：**
1. GitHub 仓库页面 → **Add file** → **Upload files**
2. 把整个 CheryConnect 文件夹里所有文件**拖拽上去**（包括 .github/ 隐藏目录）
3. Commit message 随便写 → **Commit changes**

⚠️ **上传前确认** `.github/workflows/build.yml` 文件在目录里！

---

## 第 2 步：触发 GitHub Actions 云构建

1. 仓库页面 → 顶部 **Actions** 标签
2. 左侧选 **Build iOS IPA**
3. 右边点 **Run workflow** 绿色按钮 → 选 `main` 分支 → Run
4. 等 5-10 分钟（首次稍久，xcodebuild archive 需要时间）
5. 构建完成后，页面底部 **Artifacts** 栏出现 `CheryConnect-unsigned.zip`
6. 点 Artifact 名称下载，得到 zip → 解压 → 拿到 `CheryConnect.ipa`

> 💡 如果 Actions 失败：点开 Build job 看红色错误，把错误信息发给我，我来修。常见原因：project.yml 的 scheme 名不匹配、缺失某个 Swift 文件编译错误。

---

## 第 3 步：Windows 上用 AltStore 推送到 iPhone

### 3.1 一次性：安装 AltStore 到 iPhone

1. **数据线连 iPhone 和 Windows**
2. iPhone 弹出「信任此电脑？」→ **信任** → 输入锁屏密码
3. 打开 **Apple Devices** App → 确认能看到你的 iPhone
4. 运行 **AltStore Windows**（开始菜单搜 AltStore）
5. AltStore 菜单 → **Install AltStore** → 选你的 iPhone
6. 输入你的 **Apple ID + 密码**（免费的就行）
   - ⚠️ 如果 Apple 说需要 App 专用密码（2FA 账号），去 [appleid.apple.com](https://appleid.apple.com) → 安全 → App 专用密码 → 生成
7. AltStore 自动注入 → iPhone 桌面出现 **AltStore** 图标

### 3.2 iPhone 上：信任 AltStore 开发者证书

1. iPhone 设置 → **通用** → **VPN与设备管理**（iOS 16+ 在「隐私与安全」里找）
2. 点你的 Apple ID → **信任** → **再次信任**
3. 打开 AltStore App 确认能进去

### 3.3 安装 CheryConnect

1. AltStore Windows 运行中（保持打开！）
2. AltStore 托盘图标右键（右下角系统托盘）→ **Install .ipa**
3. 选择刚才下载的 `CheryConnect.ipa`
4. 等进度条走完 → iPhone 桌面出现 CheryConnect 车图标 🚗
5. 打开 App → **设置 → 通用 → VPN与设备管理** → 再信任一次（每次签名 App 都要信任）

✅ **完成！** 在 iPhone 上打开 CheryConnect，输入你的奇瑞车主手机号 + 密码。

---

## ⏰ 7 天到期怎么办？

**免费 Apple ID 签名有效期 7 天**，到期后 CheryConnect 会打不开。

解决方法：**保持 AltStore Windows 开着 + 数据线插着** → AltStore 会自动给所有签名过的 App 续期（每 7 天一次）。

或者手动：AltStore Windows → **Refresh All** → 重新签一次，再推到 iPhone。

---

## 🎯 进阶：iPhone iOS 14 - 16.6.1 → 刷 TrollStore（推荐！）

如果你的 iPhone 系统版本在 **iOS 14 ~ 16.6.1**，强烈推荐刷 TrollStore：

- ✅ **永久免签名** — 一次安装，终身有效
- ✅ 双击 .ipa 直接装，不需要 AltStore，不需要 Apple ID
- ❌ 仅限 iOS 14 ~ 16.6.1（iOS 16.6.1.1+ 苹果修补了漏洞）

**怎么看自己的 iOS 版本**：iPhone 设置 → 通用 → 关于本机 → iOS 版本

**刷 TrollStore 步骤**（在 Windows 上操作）：

1. 检查版本确认在 14 ~ 16.6.1 范围内
2. 数据线连 iPhone + 开 Apple Devices App
3. Windows 上下载 **TrollInstallerX**：[github.com/opa334/TrollInstallerX/releases](https://github.com/opa334/TrollInstallerX/releases) → 下载 `.ipa` + `install.bat`
4. 按 README 或 install.bat 提示操作（涉及用 AltStore/TrollStore 自举）
5. 成功后 iPhone 上出现 TrollStore 图标
6. **以后任何 .ipa 直接双击就装**！CheryConnect 也一样。

---

## ❓ 常见问题

| 问题 | 解决 |
|------|------|
| **GitHub Actions 跑了但红色失败** | 点 Build 看具体哪一步红了，截图发给我 |
| **AltStore Windows 提示找不到设备** | Apple Devices 开着 + iPhone 已信任 + 数据线换一根 |
| **AltStore 安装失败："Please refresh Xcode"** | 忽略它，Windows 上没有 Xcode，这不影响 AltStore 工作 |
| **Apple ID 登录 AltStore 报 2FA** | 生成 App 专用密码（appleid.apple.com → 安全 → App 专用密码）|
| **App 点开闪退 / 白屏** | 编译时 Swift 错误；看 GitHub Actions 日志，修代码重跑 |
| **构建的 IPA 装不上，提示"未受信任的开发者"** | iPhone 设置 → VPN与设备管理 → 信任你的 Apple ID |
| **iPhone 桌面没图标** | AltStore 里点 CheryConnect → 重新安装，或者重启 iPhone |
| **App 打开后登录取回车况拉不到** | 正常，先确认原官方 App 能否正常登录和显示车况 |
| **数据线传数据太慢** | 正常，首次传输 IPA 约 20-40MB，1-2 分钟 |

---

## 🔄 以后怎么更新？

1. GitHub Actions 改代码 → push → Actions 自动构建新 IPA
2. 下载新 IPA → AltStore 托盘 → **Install .ipa** → 选新文件
3. 覆盖安装，Keychain 里的登录态会保留

---

## 📞 出错时的关键信息

如果某一步卡住了，告诉我：
1. **你的 iOS 版本**（设置 → 通用 → 关于本机）
2. **GitHub Actions 失败截图**（如果构建阶段）
3. **AltStore 具体报错文字**（如果安装阶段）

我帮你查。