import SwiftUI
import AppKit

private enum HelperSettingsKeys {
    static let silentLaunchEnabled = "helper.silentLaunchEnabled"
    static let hasShownStartupSettings = "helper.hasShownStartupSettings"
}

private enum StartupSection: CaseIterable, Identifiable {
    case silentLaunch
    case appIntro
    case permissionGuide

    var id: String { titleKey }

    var titleKey: String {
        switch self {
        case .silentLaunch:
            return "静默启动"
        case .appIntro:
            return "应用说明"
        case .permissionGuide:
            return "权限引导"
        }
    }
}

private func L(_ key: String) -> String {
    NSLocalizedString(key, comment: "")
}

@main
struct ClipNovaHelperApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var pasteService: PasteService?
    private var settingsWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenuBar()
        pasteService = PasteService()

        PermissionManager.shared.checkPermissions()
        showStartupSettingsIfNeeded()
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: L("ClipNova Helper"))
        }

        let menu = NSMenu()

        let statusMenuItem = NSMenuItem(title: L("ClipNova Helper"), action: nil, keyEquivalent: "")
        statusMenuItem.isEnabled = false
        menu.addItem(statusMenuItem)

        menu.addItem(NSMenuItem.separator())

        let startupSettingsItem = NSMenuItem(title: L("启动设置"), action: #selector(openStartupSettings), keyEquivalent: "s")
        startupSettingsItem.target = self
        menu.addItem(startupSettingsItem)

        let permissionItem = NSMenuItem(title: L("检查权限状态"), action: #selector(checkPermission), keyEquivalent: "")
        permissionItem.target = self
        menu.addItem(permissionItem)

        let openSettingsItem = NSMenuItem(title: L("打开辅助功能设置"), action: #selector(openAccessibilitySettings), keyEquivalent: ",")
        openSettingsItem.target = self
        menu.addItem(openSettingsItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: L("退出"), action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem?.menu = menu
    }

    private func showStartupSettingsIfNeeded() {
        let defaults = UserDefaults.standard
        let hasShownStartupSettings = defaults.bool(forKey: HelperSettingsKeys.hasShownStartupSettings)
        let silentLaunchEnabled = readSilentLaunchEnabled(from: defaults)

        if !hasShownStartupSettings || !silentLaunchEnabled {
            showStartupSettingsWindow()
            defaults.set(true, forKey: HelperSettingsKeys.hasShownStartupSettings)
        }
    }

    private func readSilentLaunchEnabled(from defaults: UserDefaults) -> Bool {
        if let value = defaults.object(forKey: HelperSettingsKeys.silentLaunchEnabled) as? Bool {
            return value
        }

        defaults.set(true, forKey: HelperSettingsKeys.silentLaunchEnabled)
        return true
    }

    private func showStartupSettingsWindow() {
        if settingsWindow == nil {
            let rootView = HelperStartupSettingsView(onClose: { [weak self] in
                self?.settingsWindow?.orderOut(nil)
            })
            let hostingView = NSHostingView(rootView: rootView)

            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 620, height: 500),
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = L("ClipNova Helper 启动设置")
            window.contentView = hostingView
            window.isReleasedWhenClosed = false
            window.center()
            settingsWindow = window
        }

        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    @objc private func openStartupSettings() {
        showStartupSettingsWindow()
    }

    @objc private func checkPermission() {
        PermissionManager.shared.checkPermissions()
        let granted = PermissionManager.shared.isAccessibilityGranted

        let alert = NSAlert()
        alert.messageText = L("权限状态")
        alert.informativeText = granted
            ? L("✅ 辅助功能权限已授权")
            : L("❌ 辅助功能权限未授权\n\n请前往系统设置授权")
        alert.alertStyle = granted ? .informational : .warning
        alert.addButton(withTitle: L("确定"))
        if !granted {
            alert.addButton(withTitle: L("打开设置"))
        }

        let response = alert.runModal()
        if response == .alertSecondButtonReturn {
            PermissionManager.shared.openAccessibilitySettings()
        }
    }

    @objc private func openAccessibilitySettings() {
        PermissionManager.shared.openAccessibilitySettings()
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}

struct HelperStartupSettingsView: View {
    @AppStorage(HelperSettingsKeys.silentLaunchEnabled) private var silentLaunchEnabled = true
    @State private var selectedSection: StartupSection = .silentLaunch
    @State private var isAccessibilityGranted = false

    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text(L("ClipNova Helper 启动设置"))
                    .font(.system(size: 24, weight: .bold))
                Text(L("管理 Helper 的启动行为、应用说明和权限配置。"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Picker("", selection: $selectedSection) {
                ForEach(StartupSection.allCases) { section in
                    Text(L(section.titleKey)).tag(section)
                }
            }
            .pickerStyle(.segmented)

            Group {
                switch selectedSection {
                case .silentLaunch:
                    silentLaunchSection
                case .appIntro:
                    appIntroSection
                case .permissionGuide:
                    permissionGuideSection
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            Divider()

            HStack {
                Spacer()
                Button(L("完成")) {
                    onClose()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 620, height: 500)
        .onAppear {
            refreshPermissionStatus()
        }
    }

    private var silentLaunchSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(L("静默启动"))
                .font(.headline)

            Toggle(isOn: $silentLaunchEnabled) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L("启动时静默运行"))
                    Text(L("开启后，Helper 启动时不会自动弹出启动设置窗口，可在菜单栏中手动打开。"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Text(L("建议：首次完成权限配置后开启静默启动，以减少打扰。"))
                .font(.caption)
                .foregroundStyle(.secondary)

            Spacer()
        }
    }

    private var appIntroSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(L("APP 应用程序说明"))
                .font(.headline)

            appIntroRow(
                icon: "bolt.horizontal.circle",
                titleKey: "辅助粘贴执行",
                descriptionKey: "ClipNova Helper 负责在后台执行系统级粘贴动作，保证主应用在沙盒环境下也能完成自动粘贴。"
            )
            appIntroRow(
                icon: "menubar.rectangle",
                titleKey: "常驻菜单栏",
                descriptionKey: "你可以通过菜单栏图标快速查看权限状态、打开权限设置以及重新打开启动设置页面。"
            )
            appIntroRow(
                icon: "shield",
                titleKey: "最小权限原则",
                descriptionKey: "Helper 仅在执行自动粘贴时需要辅助功能权限，不会上传或共享你的剪贴板内容。"
            )

            Spacer()
        }
    }

    private var permissionGuideSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(L("权限设置引导页"))
                .font(.headline)

            HStack(spacing: 10) {
                Circle()
                    .fill(isAccessibilityGranted ? Color.green : Color.orange)
                    .frame(width: 10, height: 10)
                Text(isAccessibilityGranted ? L("辅助功能权限已授权") : L("辅助功能权限未授权"))
                    .font(.subheadline)
                    .foregroundStyle(isAccessibilityGranted ? .green : .orange)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill((isAccessibilityGranted ? Color.green : Color.orange).opacity(0.1))
            )

            permissionStep(
                index: 1,
                titleKey: "请求权限",
                descriptionKey: "点击下方“请求权限”，系统会弹出授权提示。"
            )
            permissionStep(
                index: 2,
                titleKey: "开启辅助功能",
                descriptionKey: "在系统设置 > 隐私与安全性 > 辅助功能 中勾选 ClipNova Helper。"
            )
            permissionStep(
                index: 3,
                titleKey: "刷新状态",
                descriptionKey: "返回本页面点击“刷新状态”，确认权限状态变为已授权。"
            )

            HStack(spacing: 12) {
                Button(L("请求权限")) {
                    PermissionManager.shared.requestPermission()
                    refreshPermissionStatus()
                }
                .buttonStyle(.borderedProminent)

                Button(L("打开系统设置")) {
                    PermissionManager.shared.openAccessibilitySettings()
                }
                .buttonStyle(.bordered)

                Button(L("刷新状态")) {
                    refreshPermissionStatus()
                }
                .buttonStyle(.bordered)
            }

            Spacer()
        }
    }

    private func appIntroRow(icon: String, titleKey: String, descriptionKey: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(Color.accentColor)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 3) {
                Text(L(titleKey))
                    .font(.subheadline.weight(.medium))
                Text(L(descriptionKey))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func permissionStep(index: Int, titleKey: String, descriptionKey: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(index)")
                .font(.caption.bold())
                .foregroundStyle(.white)
                .frame(width: 18, height: 18)
                .background(Color.accentColor)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(L(titleKey))
                    .font(.subheadline.weight(.medium))
                Text(L(descriptionKey))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func refreshPermissionStatus() {
        isAccessibilityGranted = PermissionManager.shared.checkPermissions()
    }
}
