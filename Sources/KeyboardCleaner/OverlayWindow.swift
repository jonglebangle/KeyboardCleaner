import AppKit
import SwiftUI

class OverlayWindowManager {
    private var windows: [NSWindow] = []
    private let viewModel: CleaningViewModel
    private let onAction: (OverlayAction) -> Void

    init(viewModel: CleaningViewModel, onAction: @escaping (OverlayAction) -> Void) {
        self.viewModel = viewModel
        self.onAction = onAction
    }

    func show() {
        for screen in NSScreen.screens {
            let window = NSWindow(
                contentRect: screen.frame,
                styleMask: .borderless,
                backing: .buffered,
                defer: false
            )
            window.level = .screenSaver
            window.isOpaque = false
            window.backgroundColor = .clear
            window.ignoresMouseEvents = false
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
            window.hasShadow = false

            let overlayView = OverlayContentView(viewModel: viewModel, onAction: onAction)
            let hostingView = NSHostingView(rootView: overlayView)
            hostingView.frame = NSRect(origin: .zero, size: screen.frame.size)
            hostingView.autoresizingMask = [.width, .height]
            window.contentView = hostingView

            window.orderFrontRegardless()
            windows.append(window)
        }
    }

    func hide() {
        for window in windows {
            window.orderOut(nil)
        }
        windows.removeAll()
    }
}

struct OverlayContentView: View {
    @ObservedObject var viewModel: CleaningViewModel
    let onAction: (OverlayAction) -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()

            cardView
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private var cardView: some View {
        Group {
            if viewModel.state == .menu {
                menuCard
            } else {
                defaultCard
            }
        }
        .frame(width: 360, height: 280)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.3), radius: 20)
    }

    private var defaultCard: some View {
        VStack(spacing: 16) {
            Spacer()

            Text("let's clean!")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            Text("Your keyboard is locked.\nWipe it down!")
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)

            if viewModel.isHoldingEsc {
                escProgressView
            } else {
                Text("Auto-unlock in \(viewModel.secondsRemaining)s")
                    .font(.system(size: 14, weight: .medium, design: .monospaced))
                    .foregroundColor(.white.opacity(0.6))
            }

            Spacer()

            VStack(spacing: 4) {
                Text("Click this card for options")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
                Text("Hold ESC for 5s to unlock")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
            }

            Spacer().frame(height: 8)
        }
        .padding(24)
        .onTapGesture {
            viewModel.state = .menu
        }
    }

    private var escProgressView: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.2), lineWidth: 4)
                Circle()
                    .trim(from: 0, to: viewModel.escHoldProgress)
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.1), value: viewModel.escHoldProgress)

                let remaining = Int(ceil(5.0 * (1.0 - viewModel.escHoldProgress)))
                Text("\(remaining)")
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }
            .frame(width: 44, height: 44)

            Text("Unlocking...")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
        }
    }

    private var menuCard: some View {
        VStack(spacing: 16) {
            Spacer()

            Text("Cleaning Menu")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            Spacer()

            VStack(spacing: 12) {
                menuButton("Continue Cleaning", icon: "arrow.counterclockwise") {
                    viewModel.state = .cleaning
                }
                menuButton("Unlock Keyboard", icon: "lock.open") {
                    onAction(.unlock)
                }
                menuButton("Quit App", icon: "xmark.circle") {
                    onAction(.quit)
                }
            }

            Spacer()
        }
        .padding(24)
    }

    private func menuButton(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .frame(width: 20)
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .foregroundColor(.white)
        }
        .buttonStyle(.plain)
    }
}
