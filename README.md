# MIUI 14 原生 eSIM 模块（可插拔 eUICC 实体卡专用）

[![Latest Release](https://img.shields.io/github/v/release/bvans/miui14-native-esim?label=%E6%9C%80%E6%96%B0%E7%89%88%E6%9C%AC)](https://github.com/bvans/miui14-native-esim/releases/latest)
[![Build Module](https://github.com/bvans/miui14-native-esim/actions/workflows/build.yml/badge.svg)](https://github.com/bvans/miui14-native-esim/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

让 **MIUI 14（Android 13 / SDK 33）** 搭配可插拔 eUICC 实体卡（如插在 **SIM 卡槽 2** 的 **eSTKme G1** 等）直接启用 **小米系统原生 eSIM 管理与安装界面**。

刷入后手机在系统层面看起来就像**原生内置 eSIM 芯片的机型**一样：
- 系统设置里直接进入 **「管理eSIM卡」** 开关、切换、删除、重命名 eSIM 配置文件；
- 第三方 eSIM 运营商 App（Airalo、Roamless、Nomad、Saily、Eskimo 等）可正常检测到设备支持 eSIM，并支持 App 内一键拉起系统原生安装；
- **零 Xposed / LSPosed Hook**，**不修改 `ro.vendor.miui.support_esim` 硬件 GPIO 属性**，卸载后完全无残留恢复。

---

## 📥 快速下载

> 打开本页直接点下面链接即可下载最新可刷入的 KernelSU / Magisk 模块包：

- **📦 最新版直链下载（`v1.0.3`）**：
  👉 [miui14-native-esim-v1.0.3.zip](https://github.com/bvans/miui14-native-esim/releases/download/v1.0.3/miui14-native-esim-v1.0.3.zip)
- **🔍 校验文件（SHA-256）**：
  [miui14-native-esim-v1.0.3.zip.sha256](https://github.com/bvans/miui14-native-esim/releases/download/v1.0.3/miui14-native-esim-v1.0.3.zip.sha256)
- **🏷️ 所有历史版本 / 始终获取最新版**：
  [GitHub Releases 最新版页面](https://github.com/bvans/miui14-native-esim/releases/latest)

---

## ✅ 安装依赖与前置条件

在安装本模块前，请务必先完成以下准备工作：

1. **已解锁 Bootloader 并获取 Root 权限（必需）**：
   - 推荐使用 **KernelSU**（或 **Magisk**）；
   - **不需要**安装 LSPosed / Zygisk（本方案零 Xposed Hook）。
2. **KernelSU 用户必须先安装 `meta-overlayfs` 元模块（关键依赖）**：
   - 新版 KernelSU 默认不内置 systemless 文件挂载能力，必须安装官方 **`meta-overlayfs`**（Metamodule）才能将本模块内的 `/product/priv-app`、`/product/overlay` 与权限 XML 挂载进系统；
   - 下载地址：[KernelSU Releases](https://github.com/tiann/KernelSU/releases)（下载对应的 `meta-overlayfs.zip`）；
   - 如果你使用的是 **Magisk**，自带挂载机制，**无需**额外安装 `meta-overlayfs`。
3. **系统与机型要求**：
   - **MIUI 14 / Android 13（`SDK 33`）**，已在 **小米 12（`cupid`，MIUI `V14.0.10.0.TLCCNXM`）** 完整实测通过；
   - 本身**无焊载硬件 eSIM** 的国行/非 eSIM 机型（`ro.vendor.miui.support_esim` 未设置或为 `false`；如原厂自带硬件 eSIM，安装脚本会自动中止以防冲突）。
4. **硬件与卡槽位置（重要）**：
   - 准备一张可插拔 eUICC 实体卡（如 **eSTKme G1**、9eSIM 等），并务必插在 **SIM 卡槽 2（`slotId=1`）**（MIUI 原生 LPA 默认只访问卡槽 2 的 OMAPI / APDU 通道；卡槽 1 可插普通实体卡，也可空置单卡使用）。

---

## 🚀 安装方式

### 第 1 步：完成 Root 并装好挂载模块
- 确保手机已完成 **Root**（KernelSU 或 Magisk 管理器已正常工作）。
- **KernelSU 用户**：先在 KernelSU 管理器 → **模块** → **安装**，刷入 **`meta-overlayfs.zip`** 并重启一次，确认 `meta-overlayfs` 在模块列表中处于**已启用**状态。
- **Magisk 用户**：跳过此步。

### 第 2 步：插卡到 SIM 卡槽 2
- 将可插拔 eUICC 实体卡（如 eSTKme G1）插入 **SIM 卡槽 2**（支持单卡只插卡槽 2，也支持双卡）。

### 第 3 步：下载并刷入本模块
1. 点击上方直链下载最新版 `miui14-native-esim-v1.0.3.zip` 到手机；
2. 打开 **KernelSU 管理器**（或 Magisk）→ **模块** → **安装**，选择刚下载的 zip 包刷入；
   - 若此前装过 `miui14_esim_enhanced` 或 `miui_native_lpa_lab`，安装脚本会自动帮你停用，避免多 LPA 冲突。

### 第 4 步：完整冷重启（必做）
- 刷完后请执行一次 **完整关机/重启**（**不要**使用“软重启 / 快速重启”，否则 `meta-overlayfs` 不会重新挂载 `/product` 分区）。

### 第 5 步：打开原生 eSIM 管理
重启完成后，可通过以下任意入口直接进入 MIUI 原生 eSIM 管理界面：
- **入口 1（推荐，单卡/双卡均常驻）**：**设置 → 双卡与移动网络 → 管理eSIM卡**
- **入口 2（一键直达）**：**下拉控制中心 → 点击编辑 → 添加「管理 eSIM」快捷开关**
- **入口 3（双卡时自动保留）**：**设置 → 双卡与移动网络 → SIM 卡 2 → 管理eSIM卡**

---

## 📱 日常使用与扫码安装指南

不同运营商提供的安装方式略有差异，对应入口如下：

| 运营商提供的安装方式 | 正确操作方法 |
| :--- | :--- |
| **裸 `LPA:1$...` 二维码**（最常见，如邮件发的二维码图片） | 进入 **设置 → 双卡与移动网络 → 管理eSIM卡 → 添加 eSIM 套餐**，直接扫二维码或点右上角从相册选图 |
| **Android 通用安装链接**（`https://esimsetup.android.com/...`） | 用 **Google 智能镜头 / 浏览器 / 微信** 扫码或点击链接，会自动跳过浏览器直达 MIUI 原生安装页 |
| **第三方 eSIM App 内“一键安装 / Direct Install”** | 直接在运营商 App 内点击安装，系统会自动通过原生 `EuiccManager` 或桥接组件拉起 MIUI 原生激活流程 |

> **小提示**：Google 智能镜头（Google Lens）在**所有 Android 手机（包括原厂 Google Pixel）**上都无法直接识别裸 `LPA:1$...` 二维码，只会显示一段纯文本。扫裸 `LPA:` 码请使用上面的 **原生「添加 eSIM 套餐」** 扫码器。

---

## 🩺 一键诊断与问题排查

如果在 KernelSU 中使用，可以直接点击本模块卡片上的 **「操作（Action）」** 按钮：
- 模块会自动采集系统属性、`com.miui.euicc` 权限与 AppOps 状态、`EuiccController` 绑定状态及 App Links 路由状态；
- 诊断报告会自动保存到手机 `/sdcard/Download/miui14_native_esim_diag.txt`，方便核对或反馈问题。

### 常见问题

- **Q：刷完重启后，设置里还是看不到「管理eSIM卡」？**
  - 请确认执行的是**完整冷重启**而非软重启；
  - KernelSU 用户请确认已安装并启用 `meta-overlayfs`（否则 `/product` 下的文件不会挂载）；
  - 确认可插拔 eUICC 实体卡插在 **SIM 卡槽 2**。
- **Q：下载 eSIM 时提示报错（如对象代码 -1 / 原因代码 -1）？**
  - 这是 `com.miui.euicc` 缺少读取设备标识符权限导致的。本模块开机脚本 `service.sh` 会自动授予 `READ_PHONE_STATE` 与 `appops READ_DEVICE_IDENTIFIERS allow`，若刚开机还没跑完可稍等 10 秒重试。
- **Q：原来卡里的 Profile 在原生界面显示方框乱码（如 `□ESTK□□□`）？**
  - 这是 eSTKme 早期写入昵称时在末尾附加的 `\x00ESTK...` 排序元字节。MIUI 原生界面会把控制字符渲染为方框，直接在原生界面重命名（或清掉隐藏字节）即可，**不影响套餐上网与 eSTKme 正常使用**。
- **Q：如何彻底卸载？**
  - 在 KernelSU / Magisk 中卸载本模块并重启即可。`uninstall.sh` 会自动将 `is_enable_esim_for_user` 恢复为 `0`，并还原 GMS `EsimSetupProvisioningActivity` 的原始组件状态。

---

## 🔧 技术架构一览

1. **官方未修改 MIUI LPA (`com.miui.euicc` v4.0.2.1)**
   - 挂载 `/product/etc/permissions/android.hardware.telephony.euicc.xml` 与 `privapp-permissions-euicc.xml`；
   - 挂载官方原版小米签名 `MIUIEsimLPA.apk` v4.0.2.1（`sha256: 11a8c7f15a3b88b88d184d7a45aed2c7d88f265f1c3620a0b824e20af4d8d622`，内置 OkHttp 3.9.0，解决旧版 v1.5.7 的 HTTP/2 `2300 / 1010` 报错与 SM-DP+ 证书/SVN 兼容问题），读写 Profile 全程走官方原生 OMAPI/APDU 链路，无中间代理；
   - 绝不触碰 `ro.vendor.miui.support_esim`，让 `TeleService` 停留在安全的 `miui.telephony.EsimManager` 分支。
2. **零界面轻量桥接器与快捷开关 (`MiuiEsimBridge.apk`)**
   - 作为 `/product/priv-app/MiuiEsimBridge/` 特权组件，补齐 `MIUIEsimLPA` 缺失的 `START_EUICC_ACTIVATION` 标准动作，并承接 `esimsetup.android.com` / `esimsetup.apple.com` / `lpa:` 链接，透明转发至 MIUI 原生 `ActiveStatusActivity` 或 `CaptureActivity`；
   - 提供下拉控制中心 **「管理 eSIM」** 快捷开关（`ManageEsimTileService`）。
3. **TeleService 静态 RRO 覆层 (`MiuiTeleServiceEsimZhOverlay.apk`)**
   - 静态 RRO 挂载于 `/product/overlay/`，补全 MIUI 14 国行 `TeleService` 缺失的 5 条中文词条（如「管理eSIM卡」「去激活」「未激活eSIM卡」）；
   - 通过覆写 `res/xml/sim_service.xml`，在 **设置 → 双卡与移动网络** 一级页面提供常驻的原生 **「管理eSIM卡」** 入口，彻底绕过 MIUI `EsimManager.isEsimActive()` 在卡槽 1 为空时误隐藏入口的系统 Bug。
4. **开机自配置 (`service.sh` + `link-route.sh`)**
   - 自动开启软件门控 `is_enable_esim_for_user=1`、授予必要运行时权限与 AppOps，并配置已验证的 App Links 路由。

---

## 🛠️ 开发者本地构建

依赖：JDK 11+、Android SDK（包含 `build-tools` 与 API ≥ 33 的 `android.jar`）、`zip`。

```bash
git clone https://github.com/bvans/miui14-native-esim.git
cd miui14-native-esim
./build.sh
```

编译产物会生成在 `dist/miui14-native-esim-<version>.zip` 及对应的 `.sha256` 文件。

### 自动化发版流水线
- 推送代码到 `main`：自动执行 ShellCheck 静态检查、源码编译、APK 签名与结构校验，并上传 Actions Artifact。
- 推送 `v*` 标签（如 `git tag v1.0.2 && git push origin v1.0.2`）：自动构建并发布对应版本的 GitHub Release 与校验文件。

---

## ⚠️ 已知问题与可选增强 Hook

本仓库本身保持 **100% 零 Xposed/LSPosed Hook**，在 eSTKme G1 等标准卡 + 双卡环境下可开箱即用。但受限于 MIUI 14 原厂系统与部分第三方白牌卡的固件实现，存在以下已知问题：

1. **拔掉卡槽 1、仅在卡槽 2 插 eUICC（单卡模式）时**：
   - MIUI 14 系统框架 `miui.telephony.EsimManager.isEsimActive()` 存在传参 Bug（把 `portIdx=0` 误传为 `phoneId=0`），导致原厂 **「SIM 卡 2 → 管理eSIM卡」** 子菜单被隐藏；
   - 本模块 `v1.0.2+` 已在 **「设置 → 双卡与移动网络」** 一级页面提供常驻入口及控制中心快捷开关，可完全绕过使用。
2. **部分低价白牌可插拔 eUICC 卡导致第三方 App 识别失败 / 卡 2 少了 `e` 图标**：
   - 这类卡片的 `SELECT ISD-R` 返回 FCI 不完全符合 Android 13 原生 `EuiccSpecVersion`（`0xE0 → 0x82`）解析要求，导致系统 `mDefaultEuiccCardId` 卡在 `-2`（`UNINITIALIZED_CARD_ID`）；
   - 虽然小米原生 **「管理eSIM」**（走 OMAPI）仍能正常读写套餐，但 **Red Bull MOBILE 等第三方 eSIM App 会提示设备不兼容**，且双卡设置界面 SIM 卡 2 右上角不显示小 `e` 图标。
3. **热拔插卡托后偶发 EID 未加载**：
   - 热拔插后 AOSP 不会自动重试读取 EID，建议拔插卡托后执行一次完整冷重启。
4. **部分运营商 App 仅支持直装、不直接提供二维码**：
   - 默认会直接进入安装流程。

### 🔗 可选配套 Hook 仓库（解决上述白牌卡、单卡菜单与二维码提取问题）

如果你遇到了上述问题，或希望在第三方 App 一键直装时**先弹窗提取 `LPA:1$...` 激活码和二维码（可选「继续安装」或「仅复制不安装」）**，可以搭配使用我们单独维护的极简可选 Xposed / LSPosed / Vector 模块（作用域仅 `com.android.phone`）：

- **配套仓库地址**：👉 [https://github.com/bvans/miui14-esim-hook](https://github.com/bvans/miui14-esim-hook)
- **最新版 APK 直链（`v1.1.0`）**：[MiuiEsimCompatHook-v1.1.0.apk](https://github.com/bvans/miui14-esim-hook/releases/download/v1.1.0/MiuiEsimCompatHook-v1.1.0.apk)

---

## ⚠️ 注意事项

- 本项目仅供学习与技术研究，请自行确保操作符合当地法规及运营商服务条款。

## License

[MIT](LICENSE)
