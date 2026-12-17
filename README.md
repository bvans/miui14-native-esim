# MIUI 14 Native eSIM (Removable eUICC)

[![Build Module](https://github.com/bvans/miui14-native-esim/actions/workflows/build.yml/badge.svg)](https://github.com/bvans/miui14-native-esim/actions/workflows/build.yml)

将可插拔 eUICC 实体卡（如插在卡槽 2 的 **eSTKme G1**）在 **小米 12 (`cupid`) MIUI 14 / Android 13 (SDK 33)** 上无缝接入 **MIUI 原生 eSIM 管理与安装体系** —— 无需 Xposed/LSPosed Hook，无需修改硬件 GPIO 属性，第三方 eSIM App 也可按 Android 原生标准检测并直接拉起原生安装。

Turns a removable eUICC card (such as an eSTKme G1 in SIM slot 2) on Xiaomi 12 (`cupid`, MIUI 14 / Android 13 SDK 33) into a native MIUI eSIM experience without Xposed/LSPosed hooks or hardware GPIO property overrides.

---

## 核心特性 / Features

- **零 Hook、零固件入侵**：不依赖 LSPosed/Zygisk，不修改 `ro.vendor.miui.support_esim`（避免无焊载 eSIM 机型误触发 `MiuiEsimManager` 硬件 GPIO / SIM 上下电切卡流程）。
- **原生 MIUI 14 LPA (`com.miui.euicc` v1.5.7)**：使用官方未修改签名的 `MIUIEsimLPA.apk` 直接与 SIM2 eUICC 芯片进行 OMAPI/APDU 通信，完全不经第三方桥接读写 Profile。
- **第三方 eSIM App / 通用链接直通桥接 (`MiuiEsimBridge`)**：
  - 处理 Android 13+ 通用链接 `https://esimsetup.android.com/esim_qrcode_provisioning?carddata=...`（自动验证 App Links，直接跳过浏览器与弹窗）及 `https://esimsetup.apple.com/esim_qrcode_provisioning`
  - 处理 `lpa:` / `LPA:` URI Scheme
  - 补齐 `MIUIEsimLPA` v1.5.7 缺失的 `android.service.euicc.action.START_EUICC_ACTIVATION` 标准系统动作（供 `TeleService` 的 `EuiccPublicActionUiDispatcherActivity` 分发）
  - 透明无 UI 转发至 MIUI 原生 `ActiveStatusActivity`（直装）或 `CaptureActivity`（扫码）
- **国行 MIUI 14 中文菜单补全 (`MiuiTeleServiceEsimZhOverlay`)**：通过静态 RRO 覆层补全 MIUI 14 国行 `TeleService` 缺失的 5 条分支 B 中文词条（如「管理eSIM卡」「去激活」「未激活eSIM卡」）。
- **干净可逆**：卸载模块后自动恢复 `is_enable_esim_for_user` 开关与 GMS `EsimSetupProvisioningActivity` 原始组件状态。

---

## 架构说明 / Architecture

1. **System Feature & Official MIUI LPA**
   - 注入 `/product/etc/permissions/android.hardware.telephony.euicc.xml` 与 `privapp-permissions-euicc.xml`。
   - 挂载官方未修改 `MIUIEsimLPA.apk`（`sha256: 54956c901fef64932341dbd8251eec07d71b8228f716dcfb4559c4aa2e596d3d`）至 `/product/priv-app/MIUIEsimLPA/`。
   - **严禁开启 `ro.vendor.miui.support_esim`**，使 `TeleService` 走安全的 `miui.telephony.EsimManager` 分支（设置 → 双卡与移动网络 → SIM 卡 2 → 管理eSIM卡）。
2. **Boot-Time Runtime Setup (`module/service.sh`)**
   - 设置 `settings --user 0 put secure is_enable_esim_for_user 1`（防止 `EsimUnavailableActivity` 拦截，并规避 `XmLPAService.onGetDownloadableSubscriptionMetadata()` 返回 `null` 触发的 `EuiccController` NPE）。
   - 自动授予 `com.miui.euicc` 运行时权限（`READ_PHONE_STATE`、`CAMERA`、`POST_NOTIFICATIONS`）及 `appops READ_DEVICE_IDENTIFIERS allow`（解决 `getImeiForSlot` 权限不足导致的下载报错 `对象代码 -1 / 原因代码 -1`）。
   - 通过 `module/link-route.sh` 配置并维护 App Links 路由。
3. **Zero-UI Companion Bridge (`bridge/`, `io.github.bvans.miuiesimbridge`)**
   - 作为 `/product/priv-app/MiuiEsimBridge/` 特权应用运行，持有 `WRITE_EMBEDDED_SUBSCRIPTIONS` 权限。
4. **Chinese Localization Static RRO (`overlay/`, `io.github.bvans.miuiesim.teleservice.overlay`)**
   - 挂载于 `/product/overlay/`，目标包名 `com.android.phone`，`isStatic="true"`。

---

## 环境要求与安装 / Requirements & Installation

- **设备与系统**：已实测 Xiaomi 12 (`cupid`)，MIUI 14 / Android 13 (SDK 33)，无硬件焊载 eSIM（`ro.vendor.miui.support_esim` 未设置或为 `false`）。
- **Root 方案**：KernelSU（配合 `meta-overlayfs` 等 `/product` 挂载方案）或 Magisk。
- **卡槽位置**：可插拔 eUICC 实体卡（如 eSTKme G1）请插入 **SIM 卡槽 2 (`slotId=1`)**（`MIUIEsimLPA` 的 APDU 通道默认对接卡槽 2）。

### 安装步骤
1. 从 [Releases](https://github.com/bvans/miui14-native-esim/releases) 或 Actions Artifact 下载最新的 `miui14-native-esim-*.zip`。
2. 在 KernelSU / Magisk 管理器中刷入压缩包（脚本会自动停用已知冲突的 `miui14_esim_enhanced` / `miui_native_lpa_lab` 模块）。
3. **完整冷重启**（不要使用软重启，确保 overlayfs 挂载生效）。
4. 打开 **设置 → 双卡与移动网络 → SIM 卡 2 → 管理eSIM卡** 即可使用。
5. 可在 KernelSU 模块列表点击本模块的 **Action（操作）** 按钮，自动生成完整诊断报告到 `/sdcard/Download/miui14_native_esim_diag.txt`。

---

## 扫码与安装路径说明 / QR & Provisioning Guide

| 来源 / 二维码格式 | 推荐操作方式 |
| :--- | :--- |
| 传统裸 **`LPA:1$...`** 二维码 | 进入 **设置 → 双卡与移动网络 → SIM 卡 2 → 管理eSIM卡 → 添加 eSIM 套餐**，直接扫码或从相册选择二维码截图 |
| Android 13+ 通用链接 **`https://esimsetup.android.com/esim_qrcode_provisioning?carddata=...`** | 可直接用 **Google 智能镜头（Google Lens）/ 浏览器 / 微信** 扫码或点击，自动拉起原生安装 |
| 第三方 eSIM 运营商 App 内「一键安装」 | App 通过标准 `EuiccManager` / 通用链接自动唤起 MIUI 原生安装流程 |

> **提示**：Google 智能镜头（Google Lens）在所有 Android 设备（含原生 Pixel）上均不支持解析裸 `LPA:1$...` 二维码，会将其识别为纯文本；扫裸 `LPA:` 二维码请使用原生 eSIM 管理页内的「添加 eSIM 套餐」。

---

## 本地构建 / Building Locally

依赖：JDK 11+、Android SDK（包含 `build-tools` 与 API ≥ 33 的 `platforms/android-*/android.jar`）、`zip`。

```bash
chmod +x build.sh bridge/build.sh overlay/build.sh
./build.sh
```

脚本会自动检测 `ANDROID_SDK_ROOT` / `ANDROID_HOME`、校验 `prebuilt/MIUIEsimLPA/MIUIEsimLPA.apk` 的 SHA-256、编译并签名 `MiuiEsimBridge.apk` 和 `MiuiTeleServiceEsimZhOverlay.apk`，最终输出到：

```text
dist/miui14-native-esim-<version>.zip
dist/miui14-native-esim-<version>.zip.sha256
```

### 自定义签名密钥（可选）
默认在未提供密钥时会自动生成临时签名密钥。如需固定签名证书（覆盖升级时保持签名一致），可设置环境变量或在 GitHub Actions Secrets 中配置：

- `KEYSTORE_PATH` / CI Secret: `SIGNING_KEYSTORE_BASE64`
- `KEYSTORE_PASSWORD` / CI Secret: `SIGNING_KEYSTORE_PASSWORD`
- `KEY_ALIAS` / CI Secret: `SIGNING_KEY_ALIAS`
- `KEY_PASSWORD` / CI Secret: `SIGNING_KEY_PASSWORD`

---

## 注意事项 / Caveats

- `MIUIEsimLPA` 默认启用内置 GSMA RSP2 Root CI1 证书信任（`gsma-ci-prod.pem`），标准 GSMA CI1 签发的 SM-DP+ 服务器均可正常下载；若遇到使用新 CI2 或非标准证书链的 SM-DP+ 服务器可能出现 TLS 校验失败。
- 本项目仅供学习与技术研究，请自行确保操作符合当地法规及运营商服务条款。

## License

[MIT](LICENSE)
