# ClipNova Helper

> Background helper app for ClipNova (macOS clipboard manager)

---

## 中文

### 应用简介
ClipNova Helper 是 ClipNova 的后台辅助进程，负责接收主应用发出的粘贴请求，并在获得系统辅助功能权限后执行系统级 `⌘V` 自动粘贴。它常驻菜单栏，提供启动设置、权限检查与权限引导，确保自动粘贴功能稳定可用。

### 核心功能
- **自动粘贴执行**：监听主应用通知 `com.clipnova.pasteRequest`，触发系统粘贴动作。
- **权限管理**：检查/请求辅助功能权限，并可一键跳转系统设置。
- **启动设置页**：包含静默启动、应用说明、权限设置引导。
- **菜单栏常驻**：可快速查看权限状态、打开启动设置或退出 Helper。

### 运行要求
- macOS 14+
- 已为 `ClipNovaHelper` 授予 **辅助功能** 权限（System Settings > Privacy & Security > Accessibility）

### 本地构建
```bash
xcodebuild -project "ClipNovaHelper.xcodeproj" -scheme "ClipNovaHelper" -configuration Debug -sdk macosx build
```

### 打包 DMG（拖拽安装）
项目根目录提供一键脚本：

```bash
./package_helper_dmg.sh
```

常用参数：

```bash
# 指定签名证书（可选）
./package_helper_dmg.sh --sign "Developer ID Application: Your Name (TEAMID)"

# 指定输出路径
./package_helper_dmg.sh --output ./dist/ClipNovaHelper-custom.dmg
```

### 故障排查
1. **系统里已授权但 Helper 显示无权限**
   - 退出所有运行中的 Helper 后重新启动。
   - 确认运行实例的 Bundle ID 为 `com.houkele.ClipNovaHelper`。
   - 确认签名为开发者证书（非 adhoc 签名）。
2. **自动粘贴无效**
   - 检查当前前台应用是否允许接收键盘事件。
   - 在 Helper 中点击“刷新状态”确认权限状态。

---

## English

### App Overview
ClipNova Helper is the background companion process for ClipNova. It receives paste requests from the main app and performs system-level `⌘V` auto-paste after Accessibility permission is granted. The helper lives in the menu bar and provides startup settings, permission checks, and guided permission onboarding.

### Key Features
- **Auto-paste execution**: listens for `com.clipnova.pasteRequest` and triggers paste events.
- **Permission management**: check/request Accessibility permission and jump to System Settings.
- **Startup settings page**: includes silent launch, app intro, and permission guide.
- **Menu bar utility**: quick access to status, settings, and quit action.

### Requirements
- macOS 14+
- Accessibility permission granted for `ClipNovaHelper` (System Settings > Privacy & Security > Accessibility)

### Build Locally
```bash
xcodebuild -project "ClipNovaHelper.xcodeproj" -scheme "ClipNovaHelper" -configuration Debug -sdk macosx build
```

### Package DMG (Drag-to-Install)
Use the one-click script at repository root:

```bash
./package_helper_dmg.sh
```

Common options:

```bash
# Optional: specify signing identity
./package_helper_dmg.sh --sign "Developer ID Application: Your Name (TEAMID)"

# Optional: custom output path
./package_helper_dmg.sh --output ./dist/ClipNovaHelper-custom.dmg
```

### Troubleshooting
1. **Permission is enabled in macOS but Helper still shows denied**
   - Quit all running Helper instances and relaunch.
   - Ensure the running app bundle identifier is `com.houkele.ClipNovaHelper`.
   - Ensure the app is developer-signed (not adhoc).
2. **Auto-paste does not work**
   - Verify the foreground app accepts keyboard events.
   - Click “Refresh Status” in Helper to confirm permission state.
