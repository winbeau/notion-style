#if os(macOS)
import AppKit
import SwiftUI

/// Notion-style window chrome for SwiftUI `WindowGroup` windows on macOS.
///
/// The default titlebar paints a system-grey strip (and, in dark mode, `#2b2b2b`)
/// above content that starts at `#ffffff` / `#f7f6f3` / `#0d1117`, so every
/// window opens with a visible seam. `.notionWindowChrome()` makes the titlebar
/// transparent, hides the title text and separator, extends content under the
/// traffic lights (`.fullSizeContentView`) and sets the window background to the
/// `bg` token so live-resize and overscroll never flash grey.
///
/// SwiftUI keeps a top safe-area inset of ``titlebarHeight``; extend surface
/// colours into it with `.ignoresSafeArea(edges: .top)` (or
/// `.notionSurface(_:)`) and keep interactive content inside the safe area so
/// the strip stays draggable.
public enum NotionWindowChrome {
    /// Height of the transparent titlebar strip that hosts the traffic lights.
    public static let titlebarHeight: CGFloat = 28

    @MainActor
    public static func apply(to window: NSWindow, title: String? = nil) {
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        if !window.styleMask.contains(.fullSizeContentView) {
            window.styleMask.insert(.fullSizeContentView)
        }
        window.titlebarSeparatorStyle = .none
        window.toolbar?.showsBaselineSeparator = false
        window.backgroundColor = NSColor(NotionTokens.Colors.bg)
        if let title, window.title != title {
            window.title = title // still used by Mission Control, the Window menu and VoiceOver
        }
    }
}

private final class NotionWindowConfiguringView: NSView {
    var title: String?

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        applyIfPossible()
    }

    func applyIfPossible() {
        guard let window else { return }
        NotionWindowChrome.apply(to: window, title: title)
    }
}

private struct NotionWindowConfigurator: NSViewRepresentable {
    var title: String?

    func makeNSView(context: Context) -> NotionWindowConfiguringView {
        let view = NotionWindowConfiguringView()
        view.title = title
        return view
    }

    func updateNSView(_ nsView: NotionWindowConfiguringView, context: Context) {
        nsView.title = title
        // SwiftUI re-asserts title visibility on some scene updates; re-apply.
        DispatchQueue.main.async { nsView.applyIfPossible() }
    }
}

public extension View {
    /// Transparent, title-less, separator-less window chrome over the `bg` token.
    /// Attach once to the root view of a `WindowGroup`.
    func notionWindowChrome(title: String? = nil) -> some View {
        self
            // SwiftUI draws its own window-toolbar material behind the titlebar
            // (plus a baseline hairline) even when NSWindow is transparent.
            .toolbarBackground(.hidden, for: .windowToolbar)
            .background(NotionWindowConfigurator(title: title).frame(width: 0, height: 0))
    }
}
#endif

import SwiftUI

public extension View {
    /// Fills behind the view with a token surface that also extends under the
    /// (transparent) titlebar / safe area, e.g. a sidebar column.
    func notionSurface(_ color: Color) -> some View {
        background(color.ignoresSafeArea())
    }
}
