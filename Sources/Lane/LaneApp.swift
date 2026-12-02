import AppKit
import SwiftUI
import UserNotifications

/// Both app surfaces use the same SwiftUI state and AppKit process lifetime.
struct LaneApp: App {
    @NSApplicationDelegateAdaptor(LaneDelegate.self) private var delegate

    /// AppKit uses the Template suffix to tint the bundled image for the menu bar.
    private static let menuBarIcon = NSImage(named: "LaneMenuBarTemplate").map(Image.init(nsImage:))
        ?? Image(systemName: "arrow.left.arrow.right")

    private var preferences: LanePreferences { delegate.model.preferences }

    private var preferredScheme: ColorScheme? {
        switch preferences.appearance {
        case .light: .light
        case .dark: .dark
        case .system: nil
        }
    }

    var body: some Scene {
        Window("Lane", id: "main") {
            MainWindow(model: delegate.model)
                .preferredColorScheme(preferredScheme)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 960, height: 620)
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button(L10n.text("New Tunnel", "新建隧道")) {
                    delegate.model.showMainWindow()
                    delegate.model.newTunnel()
                }
                .keyboardShortcut("n")
                Button(L10n.text("Import SSH Configuration…", "导入 SSH 配置…")) {
                    delegate.model.showMainWindow()
                    delegate.model.previewSSHConfig()
                }
            }
        }

        MenuBarExtra {
            LaneMenuPanel(model: delegate.model)
        } label: {
            Self.menuBarIcon
                .accessibilityLabel("Lane")
        }
        .menuBarExtraStyle(.window)

        Settings {
            LaneSettings(model: delegate.model)
                .preferredColorScheme(preferredScheme)
        }
    }
}

/// Closing the main window leaves the menu bar and its owned sessions alive.
@MainActor
final class LaneDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    let model = LaneModel(demo: CommandLine.arguments.contains {
        ["--demo", "--menu-layout-check"].contains($0)
    })

    func applicationWillFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        DistributedNotificationCenter.default().addObserver(
            self, selector: #selector(activateExistingInstance(_:)), name: LaneInstance.activation,
            object: LaneInstance.user, suspensionBehavior: .deliverImmediately
        )
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        #if DEBUG
        if CommandLine.arguments.contains("--menu-layout-check") {
            DebugPreviews.showMenuHarness(model: model)
            return
        }
        #endif
        if !model.demo, TunnelNotifications.available {
            UNUserNotificationCenter.current().delegate = self
        }
        model.agents.start()
        model.manager.startServices()
        model.manager.connectOnLaunch()
        model.refreshDiscovery()
        NSApp.activate()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        guard model.openMainWindow != nil else { return true }
        model.showMainWindow()
        return false
    }

    /// Both Finder and a rejected second process can restore the existing SwiftUI scene.
    @objc private func activateExistingInstance(_ notification: Notification) {
        model.showMainWindow()
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                             willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list]
    }

    func applicationWillTerminate(_ notification: Notification) {
        DistributedNotificationCenter.default().removeObserver(self)
        model.agents.shutdown()
        model.manager.shutdown()
    }
}
