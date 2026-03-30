import AppKit
import SwiftUI
import Combine

enum CleaningState {
    case idle
    case cleaning
    case menu
}

class CleaningViewModel: ObservableObject {
    @Published var state: CleaningState = .idle
    @Published var secondsRemaining: Int = 60
    @Published var escHoldProgress: Double = 0  // 0.0 ~ 1.0
    @Published var isHoldingEsc: Bool = false
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private let viewModel = CleaningViewModel()
    private var timer: Timer?
    private var overlayManager: OverlayWindowManager?
    private var keyInterceptor: KeyInterceptor?

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: "Keyboard Cleaner")
        }
        updateMenu()
    }

    private func updateMenu() {
        let menu = NSMenu()
        if viewModel.state == .idle {
            menu.addItem(NSMenuItem(title: "Start Cleaning", action: #selector(startCleaning), keyEquivalent: ""))
        } else {
            menu.addItem(NSMenuItem(title: "Stop Cleaning", action: #selector(stopCleaning), keyEquivalent: ""))
        }
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: ""))
        statusItem.menu = menu
    }

    @objc private func startCleaning() {
        guard checkAccessibility() else { return }

        viewModel.state = .cleaning
        viewModel.secondsRemaining = 60
        viewModel.escHoldProgress = 0
        viewModel.isHoldingEsc = false
        updateMenu()

        keyInterceptor = KeyInterceptor(
            onEscHoldUpdate: { [weak self] progress in
                DispatchQueue.main.async {
                    self?.viewModel.escHoldProgress = progress
                    self?.viewModel.isHoldingEsc = progress > 0
                }
            },
            onEscHoldComplete: { [weak self] in
                DispatchQueue.main.async {
                    self?.stopCleaning()
                }
            }
        )
        keyInterceptor?.start()

        overlayManager = OverlayWindowManager(viewModel: viewModel, onAction: { [weak self] action in
            self?.handleOverlayAction(action)
        })
        overlayManager?.show()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.viewModel.secondsRemaining -= 1
            if self.viewModel.secondsRemaining <= 0 {
                self.stopCleaning()
            }
        }
    }

    @objc func stopCleaning() {
        timer?.invalidate()
        timer = nil
        keyInterceptor?.stop()
        keyInterceptor = nil
        overlayManager?.hide()
        overlayManager = nil
        viewModel.state = .idle
        viewModel.escHoldProgress = 0
        viewModel.isHoldingEsc = false
        updateMenu()
    }

    private func handleOverlayAction(_ action: OverlayAction) {
        switch action {
        case .continueCleaning:
            viewModel.state = .cleaning
        case .unlock:
            stopCleaning()
        case .quit:
            stopCleaning()
            NSApp.terminate(nil)
        }
    }

    private func checkAccessibility() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
        if AXIsProcessTrustedWithOptions(options) {
            return true
        }

        let alert = NSAlert()
        alert.messageText = "Accessibility Permission Required"
        alert.informativeText = "KeyboardCleaner needs Accessibility permission to block keyboard input during cleaning.\n\nPlease grant access in System Settings > Privacy & Security > Accessibility."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Open System Settings")
        alert.addButton(withTitle: "Cancel")

        if alert.runModal() == .alertFirstButtonReturn {
            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                NSWorkspace.shared.open(url)
            }
        }
        return false
    }

    @objc private func quitApp() {
        stopCleaning()
        NSApp.terminate(nil)
    }
}

enum OverlayAction {
    case continueCleaning
    case unlock
    case quit
}
