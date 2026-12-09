// AUTO-GENERATED FROM core/tokens.json — DO NOT EDIT DIRECTLY
import SwiftUI
#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

public enum NotionDynamicColor {
    public static func make(
        light: (Double, Double, Double, Double),
        dark: (Double, Double, Double, Double)
    ) -> Color {
        #if canImport(AppKit)
        let nsColor = NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let c = isDark ? dark : light
            return NSColor(srgbRed: c.0, green: c.1, blue: c.2, alpha: c.3)
        }
        return Color(nsColor: nsColor)
        #elseif canImport(UIKit)
        let uiColor = UIColor { traits in
            let c = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: c.0, green: c.1, blue: c.2, alpha: c.3)
        }
        return Color(uiColor: uiColor)
        #else
        return Color(.sRGB, red: light.0, green: light.1, blue: light.2, opacity: light.3)
        #endif
    }
}

public enum NotionTokens {
    public enum Colors {
    public static let bg = NotionDynamicColor.make(light: (1.0000, 1.0000, 1.0000, 1.00), dark: (0.0510, 0.0667, 0.0902, 1.00))
    public static let bgSubtle = NotionDynamicColor.make(light: (0.9686, 0.9647, 0.9529, 1.00), dark: (0.0863, 0.1059, 0.1333, 1.00))
    public static let bgHover = NotionDynamicColor.make(light: (0.9451, 0.9451, 0.9373, 1.00), dark: (0.1098, 0.1294, 0.1569, 1.00))
    public static let bgElevated = NotionDynamicColor.make(light: (1.0000, 1.0000, 1.0000, 1.00), dark: (0.1294, 0.1490, 0.1765, 1.00))
    public static let text = NotionDynamicColor.make(light: (0.2157, 0.2078, 0.1843, 1.00), dark: (0.9020, 0.9294, 0.9529, 1.00))
    public static let textMuted = NotionDynamicColor.make(light: (0.4471, 0.4431, 0.4314, 1.00), dark: (0.5451, 0.5804, 0.6196, 1.00))
    public static let textFaint = NotionDynamicColor.make(light: (0.5608, 0.5569, 0.5451, 1.00), dark: (0.4314, 0.4627, 0.5059, 1.00))
    public static let border = NotionDynamicColor.make(light: (0.9294, 0.9255, 0.9137, 1.00), dark: (0.1882, 0.2118, 0.2392, 1.00))
    public static let borderStrong = NotionDynamicColor.make(light: (0.8627, 0.8549, 0.8314, 1.00), dark: (0.2667, 0.2980, 0.3373, 1.00))
    public static let borderControl = NotionDynamicColor.make(light: (0.5608, 0.5569, 0.5451, 1.00), dark: (0.4314, 0.4627, 0.5059, 1.00))
    public static let lineStrong = borderStrong
    public static let glowWarm = NotionDynamicColor.make(light: (0.8510, 0.4510, 0.0510, 0.06), dark: (0.8235, 0.6000, 0.1333, 0.08))
    public static let glowCool = NotionDynamicColor.make(light: (0.0431, 0.4314, 0.6000, 0.05), dark: (0.2196, 0.5451, 0.9922, 0.08))
    public static let gridLine = NotionDynamicColor.make(light: (0.2157, 0.2078, 0.1843, 0.06), dark: (0.9020, 0.9294, 0.9529, 0.05))
    public static let primary = NotionDynamicColor.make(light: (0.2157, 0.2078, 0.1843, 1.00), dark: (0.2196, 0.5451, 0.9922, 1.00))
    public static let primaryHover = NotionDynamicColor.make(light: (0.1451, 0.1373, 0.1216, 1.00), dark: (0.3451, 0.6510, 1.0000, 1.00))
    public static let primaryFg = NotionDynamicColor.make(light: (1.0000, 1.0000, 1.0000, 1.00), dark: (0.0510, 0.0667, 0.0902, 1.00))
    public static let link = NotionDynamicColor.make(light: (0.0039, 0.4471, 0.8118, 1.00), dark: (0.3451, 0.6510, 1.0000, 1.00))
    public static let focus = NotionDynamicColor.make(light: (0.1373, 0.5137, 0.8863, 1.00), dark: (0.2196, 0.5451, 0.9922, 1.00))
    public static let codeInlineBg = NotionDynamicColor.make(light: (0.5294, 0.5137, 0.4706, 0.15), dark: (0.4314, 0.4627, 0.5059, 0.22))
    public static let codeInlineFg = NotionDynamicColor.make(light: (0.7569, 0.1765, 0.2078, 1.00), dark: (1.0000, 0.4824, 0.4471, 1.00))
    public static let highlightFlashBg = NotionDynamicColor.make(light: (1.0000, 0.8353, 0.3098, 0.45), dark: (0.8235, 0.6000, 0.1333, 0.35))
    public static let interactionHover = NotionDynamicColor.make(light: (0.2157, 0.2078, 0.1843, 0.05), dark: (0.6941, 0.7294, 0.7686, 0.08))
    public static let interactionSelected = NotionDynamicColor.make(light: (0.2157, 0.2078, 0.1843, 0.08), dark: (0.6941, 0.7294, 0.7686, 0.12))
    public static let interactionPressed = NotionDynamicColor.make(light: (0.2157, 0.2078, 0.1843, 0.12), dark: (0.6941, 0.7294, 0.7686, 0.16))
    public static let focusRing = NotionDynamicColor.make(light: (0.1373, 0.5137, 0.8863, 0.28), dark: (0.2196, 0.5451, 0.9922, 0.35))
    public static let chartPrimary = NotionDynamicColor.make(light: (0.1373, 0.5137, 0.8863, 1.00), dark: (0.3216, 0.6275, 0.9725, 1.00))
    public static let chartSecondary = NotionDynamicColor.make(light: (0.1843, 0.6431, 0.5725, 1.00), dark: (0.2471, 0.7255, 0.3137, 1.00))
    public static let chartGrid = NotionDynamicColor.make(light: (0.9294, 0.9255, 0.9137, 1.00), dark: (0.1882, 0.2118, 0.2392, 1.00))
        /// Fixed series order — never cycled, never re-sorted by rank.
        public static let chartCategorical: [Color] = [
            NotionDynamicColor.make(light: (0.1373, 0.5137, 0.8863, 1.00), dark: (0.3216, 0.6275, 0.9725, 1.00)),
            NotionDynamicColor.make(light: (0.1843, 0.6431, 0.5725, 1.00), dark: (0.2471, 0.7255, 0.3137, 1.00)),
            NotionDynamicColor.make(light: (0.8784, 0.2431, 0.2431, 1.00), dark: (0.8510, 0.1922, 0.1843, 1.00)),
            NotionDynamicColor.make(light: (0.5647, 0.3961, 0.6902, 1.00), dark: (0.6902, 0.5020, 0.9490, 1.00)),
            NotionDynamicColor.make(light: (0.8510, 0.4510, 0.0510, 1.00), dark: (0.8980, 0.4941, 0.1961, 1.00)),
            NotionDynamicColor.make(light: (0.7216, 0.2510, 0.3686, 1.00), dark: (0.9098, 0.4157, 0.6745, 1.00)),
            NotionDynamicColor.make(light: (0.7451, 0.5373, 0.2784, 1.00), dark: (0.7725, 0.5725, 0.2941, 1.00)),
        ]
    }

    public enum Shadow {
        public static let card = NotionShadowStyle(
            color: NotionDynamicColor.make(light: (0.0000, 0.0000, 0.0000, 0.04), dark: (0.0000, 0.0000, 0.0000, 0.32)),
            light: NotionShadowLayer(radius: 1, x: 0, y: 1),
            dark: NotionShadowLayer(radius: 1.5, x: 0, y: 1)
        )
        public static let panel = NotionShadowStyle(
            color: NotionDynamicColor.make(light: (0.2157, 0.2078, 0.1843, 0.06), dark: (0.0000, 0.0000, 0.0000, 0.42)),
            light: NotionShadowLayer(radius: 12, x: 0, y: 8),
            dark: NotionShadowLayer(radius: 12, x: 0, y: 8)
        )
        public static let dialog = NotionShadowStyle(
            color: NotionDynamicColor.make(light: (0.2157, 0.2078, 0.1843, 0.12), dark: (0.0000, 0.0000, 0.0000, 0.56)),
            light: NotionShadowLayer(radius: 20, x: 0, y: 14),
            dark: NotionShadowLayer(radius: 24, x: 0, y: 16)
        )
    }

    public enum Typography {
        public static let sansFamily = "Inter Tight"
        public static let serifFamily = "Source Serif 4"
        public static let monoFamily = "JetBrains Mono"
        public static let lineHeightUi: CGFloat = 1.5
        public static let lineHeightProse: CGFloat = 1.75
    }

    /// Desktop-density font sizes (pt) from `typography.scale.*.desktop`.
    public enum FontSize {
        public static let display: CGFloat = 30
        public static let title: CGFloat = 19
        public static let headline: CGFloat = 14
        public static let body: CGFloat = 13
        public static let control: CGFloat = 12.5
        public static let callout: CGFloat = 12
        public static let caption: CGFloat = 11
        public static let mono: CGFloat = 12
    }

    public enum Spacing {
        public static let xxs: CGFloat = 2
        public static let xs: CGFloat = 4
        public static let sm: CGFloat = 6
        public static let md: CGFloat = 8
        public static let lg: CGFloat = 12
        public static let xl: CGFloat = 16
        public static let xxl: CGFloat = 24
        public static let xxxl: CGFloat = 32
    }

    public enum Opacity {
        public static let disabled: Double = 0.5
    }

    public enum Motion {
        public static let fastDuration: Double = 0.15
        public static let springDuration: Double = 0.22
        public static let springCurve: (Double, Double, Double, Double) = (0.2, 0.8, 0.2, 1)
    }

    public enum Radius {
        public static let xs: CGFloat = 4
        public static let sm: CGFloat = 6
        public static let md: CGFloat = 8
        public static let lg: CGFloat = 12
        public static let xl: CGFloat = 16
        public static let pill: CGFloat = 9999
    }

    public enum Layout {
        public static let readingWidth: CGFloat = 720
        public static let contentWidth: CGFloat = 1120
        public static let wideWidth: CGFloat = 1400
        public static let headerHeight: CGFloat = 56
        public static let controlHeightXs: CGFloat = 26
        public static let controlHeightSm: CGFloat = 32
        public static let controlHeightMd: CGFloat = 36
        public static let controlHeightLg: CGFloat = 40
        public static let touchTarget: CGFloat = 44
    }
}

/// Geometry of one shadow layer. `radius` is already converted to SwiftUI units.
public struct NotionShadowLayer: Sendable, Equatable {
    public let radius: CGFloat
    public let x: CGFloat
    public let y: CGFloat

    public init(radius: CGFloat, x: CGFloat, y: CGFloat) {
        self.radius = radius
        self.x = x
        self.y = y
    }
}

/// A `shadow.*` token: adaptive colour plus per-appearance geometry.
public struct NotionShadowStyle: Sendable {
    public let color: Color
    public let light: NotionShadowLayer
    public let dark: NotionShadowLayer

    public init(color: Color, light: NotionShadowLayer, dark: NotionShadowLayer) {
        self.color = color
        self.light = light
        self.dark = dark
    }

    public func layer(for colorScheme: ColorScheme) -> NotionShadowLayer {
        colorScheme == .dark ? dark : light
    }
}

private struct NotionShadowModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    let style: NotionShadowStyle
    let isEnabled: Bool

    func body(content: Content) -> some View {
        let layer = style.layer(for: colorScheme)
        content.shadow(
            color: isEnabled ? style.color : .clear,
            radius: isEnabled ? layer.radius : 0,
            x: isEnabled ? layer.x : 0,
            y: isEnabled ? layer.y : 0
        )
    }
}

public extension View {
    /// Applies a `shadow.*` token (`NotionTokens.Shadow.card` / `.panel` / `.dialog`).
    func notionShadow(_ style: NotionShadowStyle, isEnabled: Bool = true) -> some View {
        modifier(NotionShadowModifier(style: style, isEnabled: isEnabled))
    }
}

public typealias NotionColors = NotionTokens.Colors

public enum NotionCategory: String, CaseIterable, Sendable {
    case research
    case course
    case recommend
    case competition
    case kaggle
    case tools
    case life

    public var label: String {
        switch self {
        case .research: return "科研"
        case .course: return "课程"
        case .recommend: return "推免"
        case .competition: return "竞赛"
        case .kaggle: return "数据"
        case .tools: return "工具"
        case .life: return "日常"
        }
    }

    public var foreground: Color {
        switch self {
        case .research: return NotionDynamicColor.make(light: (0.8784, 0.2431, 0.2431, 1.00), dark: (0.9725, 0.3176, 0.2863, 1.00))
        case .course: return NotionDynamicColor.make(light: (0.8510, 0.4510, 0.0510, 1.00), dark: (0.9412, 0.5333, 0.2431, 1.00))
        case .recommend: return NotionDynamicColor.make(light: (0.5647, 0.3961, 0.6902, 1.00), dark: (0.7373, 0.5490, 1.0000, 1.00))
        case .competition: return NotionDynamicColor.make(light: (0.7216, 0.2510, 0.3686, 1.00), dark: (0.9686, 0.4706, 0.7294, 1.00))
        case .kaggle: return NotionDynamicColor.make(light: (0.0431, 0.4314, 0.6000, 1.00), dark: (0.3451, 0.6510, 1.0000, 1.00))
        case .tools: return NotionDynamicColor.make(light: (0.0588, 0.4824, 0.4235, 1.00), dark: (0.2471, 0.7255, 0.3137, 1.00))
        case .life: return NotionDynamicColor.make(light: (0.7098, 0.5725, 0.4157, 1.00), dark: (0.8314, 0.6549, 0.4157, 1.00))
        }
    }

    /// Label colour on `tintBackground` (≥ 4.5:1). Use `foreground` for dots, icons and rails.
    public var tintForeground: Color {
        switch self {
        case .research: return NotionDynamicColor.make(light: (0.7804, 0.1294, 0.1608, 1.00), dark: (0.9922, 0.3373, 0.3020, 1.00))
        case .course: return NotionDynamicColor.make(light: (0.6353, 0.3294, 0.0157, 1.00), dark: (0.9412, 0.5333, 0.2431, 1.00))
        case .recommend: return NotionDynamicColor.make(light: (0.5020, 0.3373, 0.6235, 1.00), dark: (0.7373, 0.5490, 1.0000, 1.00))
        case .competition: return NotionDynamicColor.make(light: (0.6980, 0.2275, 0.3490, 1.00), dark: (0.9686, 0.4706, 0.7294, 1.00))
        case .kaggle: return NotionDynamicColor.make(light: (0.0353, 0.4275, 0.5961, 1.00), dark: (0.3451, 0.6510, 1.0000, 1.00))
        case .tools: return NotionDynamicColor.make(light: (0.0118, 0.4510, 0.3961, 1.00), dark: (0.2471, 0.7255, 0.3137, 1.00))
        case .life: return NotionDynamicColor.make(light: (0.5216, 0.3922, 0.2431, 1.00), dark: (0.8314, 0.6549, 0.4157, 1.00))
        }
    }

    public var tintBackground: Color {
        switch self {
        case .research: return NotionDynamicColor.make(light: (0.8784, 0.2431, 0.2431, 0.12), dark: (0.9725, 0.3176, 0.2863, 0.16))
        case .course: return NotionDynamicColor.make(light: (0.8510, 0.4510, 0.0510, 0.12), dark: (0.9412, 0.5333, 0.2431, 0.16))
        case .recommend: return NotionDynamicColor.make(light: (0.5647, 0.3961, 0.6902, 0.12), dark: (0.7373, 0.5490, 1.0000, 0.16))
        case .competition: return NotionDynamicColor.make(light: (0.7216, 0.2510, 0.3686, 0.12), dark: (0.9686, 0.4706, 0.7294, 0.16))
        case .kaggle: return NotionDynamicColor.make(light: (0.0431, 0.4314, 0.6000, 0.12), dark: (0.3451, 0.6510, 1.0000, 0.16))
        case .tools: return NotionDynamicColor.make(light: (0.0588, 0.4824, 0.4235, 0.12), dark: (0.2471, 0.7255, 0.3137, 0.16))
        case .life: return NotionDynamicColor.make(light: (0.7098, 0.5725, 0.4157, 0.12), dark: (0.8314, 0.6549, 0.4157, 0.16))
        }
    }
}

public enum NotionStatus: String, CaseIterable, Sendable {
    case success
    case warning
    case danger
    case info
    case neutral

    public var foreground: Color {
        switch self {
        case .success: return NotionDynamicColor.make(light: (0.0588, 0.3686, 0.3294, 1.00), dark: (0.2471, 0.7255, 0.3137, 1.00))
        case .warning: return NotionDynamicColor.make(light: (0.5294, 0.4039, 0.0235, 1.00), dark: (0.8235, 0.6000, 0.1333, 1.00))
        case .danger: return NotionDynamicColor.make(light: (0.7255, 0.1098, 0.1098, 1.00), dark: (0.9882, 0.3333, 0.2980, 1.00))
        case .info: return NotionDynamicColor.make(light: (0.0353, 0.4275, 0.5961, 1.00), dark: (0.3451, 0.6510, 1.0000, 1.00))
        case .neutral: return NotionDynamicColor.make(light: (0.4235, 0.4196, 0.4078, 1.00), dark: (0.5451, 0.5804, 0.6196, 1.00))
        }
    }

    public var background: Color {
        switch self {
        case .success: return NotionDynamicColor.make(light: (0.0588, 0.4824, 0.4235, 0.12), dark: (0.2471, 0.7255, 0.3137, 0.15))
        case .warning: return NotionDynamicColor.make(light: (0.8745, 0.6706, 0.0039, 0.12), dark: (0.8235, 0.6000, 0.1333, 0.15))
        case .danger: return NotionDynamicColor.make(light: (0.8784, 0.2431, 0.2431, 0.12), dark: (0.9725, 0.3176, 0.2863, 0.15))
        case .info: return NotionDynamicColor.make(light: (0.0431, 0.4314, 0.6000, 0.12), dark: (0.3451, 0.6510, 1.0000, 0.15))
        case .neutral: return NotionDynamicColor.make(light: (0.6078, 0.6039, 0.5922, 0.10), dark: (0.4314, 0.4627, 0.5059, 0.12))
        }
    }

    public var border: Color {
        switch self {
        case .success: return NotionDynamicColor.make(light: (0.0588, 0.4824, 0.4235, 0.32), dark: (0.2471, 0.7255, 0.3137, 0.35))
        case .warning: return NotionDynamicColor.make(light: (0.8745, 0.6706, 0.0039, 0.32), dark: (0.8235, 0.6000, 0.1333, 0.35))
        case .danger: return NotionDynamicColor.make(light: (0.8784, 0.2431, 0.2431, 0.32), dark: (0.9725, 0.3176, 0.2863, 0.35))
        case .info: return NotionDynamicColor.make(light: (0.0431, 0.4314, 0.6000, 0.32), dark: (0.3451, 0.6510, 1.0000, 0.35))
        case .neutral: return NotionDynamicColor.make(light: (0.6078, 0.6039, 0.5922, 0.28), dark: (0.4314, 0.4627, 0.5059, 0.30))
        }
    }
}
