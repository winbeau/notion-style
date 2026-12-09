import SwiftUI
#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

// Editorial components that previously existed on the web only:
// code block, article card and the long-form prose container.

// MARK: - Code Block

/// Framed code listing with a language tag, optional file title and a copy
/// button. SwiftUI counterpart of the web `CodeBlock`.
public struct NotionCodeBlock: View {
    public var code: String
    public var language: String?
    public var title: String?

    @State private var copied = false
    @State private var resetTask: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(_ code: String, language: String? = nil, title: String? = nil) {
        self.code = code
        self.language = language
        self.title = title
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: NotionTokens.Radius.md, style: .continuous)
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: NotionTokens.Spacing.md) {
                if let language, !language.isEmpty {
                    Text(language.uppercased())
                        .font(NotionFont.mono(10.5))
                        .tracking(0.5)
                        .foregroundStyle(NotionTokens.Colors.textMuted)
                        .padding(.horizontal, NotionTokens.Spacing.sm)
                        .padding(.vertical, NotionTokens.Spacing.xxs)
                        .background(
                            NotionTokens.Colors.bgSubtle,
                            in: RoundedRectangle(cornerRadius: NotionTokens.Radius.xs)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: NotionTokens.Radius.xs)
                                .strokeBorder(NotionTokens.Colors.border, lineWidth: 1)
                        )
                }
                if let title, !title.isEmpty {
                    Text(title)
                        .font(NotionFont.monoBody)
                        .foregroundStyle(NotionTokens.Colors.textMuted)
                        .lineLimit(1)
                }
                Spacer(minLength: NotionTokens.Spacing.md)
                copyButton
            }
            .padding(.horizontal, NotionTokens.Spacing.lg)
            .padding(.vertical, NotionTokens.Spacing.sm)
            .background(NotionTokens.Colors.bg.opacity(0.6))

            NotionDivider()

            ScrollView(.horizontal, showsIndicators: false) {
                Text(code)
                    .font(NotionFont.mono(NotionTokens.FontSize.control))
                    .lineSpacing(4)
                    .foregroundStyle(NotionTokens.Colors.text)
                    .textSelection(.enabled)
                    .fixedSize(horizontal: true, vertical: true)
                    .padding(14)
            }
        }
        .background(NotionTokens.Colors.bgSubtle, in: shape)
        .clipShape(shape)
        .overlay(shape.strokeBorder(NotionTokens.Colors.border, lineWidth: 1).allowsHitTesting(false))
        .onDisappear { resetTask?.cancel() }
    }

    private var copyButton: some View {
        Button(action: copy) {
            Label(copied ? "已复制" : "复制", systemImage: copied ? "checkmark" : "doc.on.doc")
                .labelStyle(NotionCompactLabelStyle(iconSize: 10))
                .font(NotionFont.monoCaption)
                .foregroundStyle(copied ? NotionStatus.success.foreground : NotionTokens.Colors.textMuted)
                .padding(.horizontal, NotionTokens.Spacing.md)
                .padding(.vertical, 3)
                .background(
                    copied ? NotionStatus.success.background : NotionTokens.Colors.bg,
                    in: RoundedRectangle(cornerRadius: NotionTokens.Radius.xs)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: NotionTokens.Radius.xs)
                        .strokeBorder(copied ? NotionStatus.success.border : NotionTokens.Colors.border, lineWidth: 1)
                )
                .notionHover(cornerRadius: NotionTokens.Radius.xs)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(copied ? "已复制代码" : "复制代码")
        .animation(NotionMotion.resolved(NotionMotion.fast, reduceMotion: reduceMotion), value: copied)
    }

    private func copy() {
        #if canImport(AppKit)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(code, forType: .string)
        #elseif canImport(UIKit)
        UIPasteboard.general.string = code
        #endif
        copied = true
        resetTask?.cancel()
        resetTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            if !Task.isCancelled { copied = false }
        }
    }
}

// MARK: - Article Card

/// Data for ``NotionArticleCard``; mirrors the web `ArticleCardData`.
public struct NotionArticleCardData: Identifiable, Equatable, Sendable {
    public var id: String
    public var title: String
    public var summary: String
    public var category: NotionCategory
    public var authorName: String
    public var readMinutes: Int
    public var createdAtLabel: String
    public var likes: Int
    public var comments: Int
    public var liked: Bool

    public init(
        id: String,
        title: String,
        summary: String,
        category: NotionCategory,
        authorName: String,
        readMinutes: Int,
        createdAtLabel: String,
        likes: Int = 0,
        comments: Int = 0,
        liked: Bool = false
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.category = category
        self.authorName = authorName
        self.readMinutes = readMinutes
        self.createdAtLabel = createdAtLabel
        self.likes = likes
        self.comments = comments
        self.liked = liked
    }
}

/// Editorial card: category pill, serif title, muted summary, author footer.
/// SwiftUI counterpart of the web `NotionArticleCard`. When `onOpen` is set the
/// whole card is clickable and follows PARADIGM §3.4 — hover and press only
/// composite the `interaction.*` overlay; border, fill and cursor stay.
public struct NotionArticleCard: View {
    public var item: NotionArticleCardData
    public var highlight: String?
    public var onOpen: (() -> Void)?
    public var onToggleLike: (() -> Void)?

    public init(
        _ item: NotionArticleCardData,
        highlight: String? = nil,
        onOpen: (() -> Void)? = nil,
        onToggleLike: (() -> Void)? = nil
    ) {
        self.item = item
        self.highlight = highlight
        self.onOpen = onOpen
        self.onToggleLike = onToggleLike
    }

    public var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if let onOpen {
                Button(action: onOpen) { content }
                    .buttonStyle(NotionCardButtonStyle())
            } else {
                content
                    .background(
                        NotionTokens.Colors.bg,
                        in: RoundedRectangle(cornerRadius: NotionTokens.Radius.md, style: .continuous)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: NotionTokens.Radius.md, style: .continuous)
                            .strokeBorder(NotionTokens.Colors.border, lineWidth: 1)
                            .allowsHitTesting(false)
                    )
            }
            stats
                .padding(NotionTokens.Spacing.xl)
        }
        .notionShadow(NotionTokens.Shadow.card)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: NotionTokens.Spacing.md) {
                NotionCategoryPill(item.category)
                Label("\(item.readMinutes)m", systemImage: "clock")
                    .labelStyle(NotionCompactLabelStyle(iconSize: 10))
                    .font(NotionFont.monoCaption)
                    .foregroundStyle(NotionTokens.Colors.textFaint)
            }
            .padding(.bottom, NotionTokens.Spacing.md)

            Text(Self.highlighted(item.title, query: highlight))
                .font(NotionFont.serif(16, weight: .semibold))
                .foregroundStyle(NotionTokens.Colors.text)
                .lineLimit(2)
                .padding(.bottom, NotionTokens.Spacing.sm)

            Text(Self.highlighted(item.summary, query: highlight))
                .font(NotionFont.body)
                .foregroundStyle(NotionTokens.Colors.textMuted)
                .lineLimit(3)
                .lineSpacing(3)
                .padding(.bottom, NotionTokens.Spacing.lg)

            HStack(spacing: NotionTokens.Spacing.sm) {
                Text(String(item.authorName.prefix(1)).uppercased())
                    .font(NotionFont.mono(10, weight: .medium))
                    .foregroundStyle(NotionTokens.Colors.text)
                    .frame(width: 20, height: 20)
                    .background(NotionTokens.Colors.bgSubtle, in: Circle())
                    .overlay(Circle().strokeBorder(NotionTokens.Colors.border, lineWidth: 1))
                Text(item.authorName)
                    .foregroundStyle(NotionTokens.Colors.textMuted)
                Text("·").accessibilityHidden(true)
                Text(item.createdAtLabel)
                Spacer(minLength: 0)
            }
            .font(NotionFont.callout)
            .foregroundStyle(NotionTokens.Colors.textFaint)
            // Keeps the row height the stats overlay needs.
            .frame(minHeight: 20)
        }
        .padding(NotionTokens.Spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Likes / comments sit above the card button so the like control stays a
    /// separate hit target (a click on it never opens the card).
    private var stats: some View {
        HStack(spacing: NotionTokens.Spacing.lg) {
            Button {
                onToggleLike?()
            } label: {
                Label("\(item.likes)", systemImage: item.liked ? "heart.fill" : "heart")
                    .labelStyle(NotionCompactLabelStyle(iconSize: 10))
                    .foregroundStyle(item.liked ? NotionStatus.danger.foreground : NotionTokens.Colors.textFaint)
                    .padding(.horizontal, NotionTokens.Spacing.xs)
                    .padding(.vertical, NotionTokens.Spacing.xxs)
                    .notionHover(cornerRadius: NotionTokens.Radius.xs)
            }
            .buttonStyle(.plain)
            .disabled(onToggleLike == nil)
            .accessibilityLabel(item.liked ? "取消点赞" : "点赞")
            .accessibilityValue("\(item.likes)")

            Label("\(item.comments)", systemImage: "bubble.left")
                .labelStyle(NotionCompactLabelStyle(iconSize: 10))
                .foregroundStyle(NotionTokens.Colors.textFaint)
                .accessibilityLabel("评论 \(item.comments)")
        }
        .font(NotionFont.monoCaption)
        .frame(minHeight: 20)
    }

    /// Marks case-insensitive matches of `query` with `highlight.flashBg`.
    static func highlighted(_ text: String, query: String?) -> AttributedString {
        var attributed = AttributedString(text)
        guard let query = query?.trimmingCharacters(in: .whitespacesAndNewlines), !query.isEmpty else {
            return attributed
        }
        var searchRange = attributed.startIndex..<attributed.endIndex
        while let found = attributed[searchRange].range(of: query, options: .caseInsensitive) {
            attributed[found].backgroundColor = NotionTokens.Colors.highlightFlashBg
            searchRange = found.upperBound..<attributed.endIndex
        }
        return attributed
    }
}

// MARK: - Prose

/// Long-form reading column: `layout.readingWidth` wide, 16pt body, generous
/// line spacing. SwiftUI counterpart of the web `.prose-notion` container.
public struct NotionProse<Content: View>: View {
    /// `typography.proseFontSize` (16) — the reading size, one step above UI body.
    public static var bodySize: CGFloat { 16 }

    @ViewBuilder public var content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: NotionTokens.Spacing.xl) {
            content
        }
        .font(NotionFont.sans(Self.bodySize))
        .lineSpacing(Self.bodySize * (NotionTokens.Typography.lineHeightProse - 1) * 0.6)
        .foregroundStyle(NotionTokens.Colors.text)
        .frame(maxWidth: NotionTokens.Layout.readingWidth, alignment: .leading)
    }
}

/// Serif heading inside ``NotionProse`` (`h1`–`h3`).
public struct NotionProseHeading: View {
    public var text: String
    public var level: Int

    public init(_ text: String, level: Int = 2) {
        self.text = text
        self.level = min(3, max(1, level))
    }

    private var font: Font {
        switch level {
        case 1: return NotionFont.display
        case 2: return NotionFont.title
        default: return NotionFont.serif(16, weight: .semibold)
        }
    }

    public var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(NotionTokens.Colors.text)
            .lineSpacing(2)
            .padding(.top, level == 1 ? 0 : NotionTokens.Spacing.md)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Body paragraph inside ``NotionProse``; accepts plain or attributed text.
public struct NotionProseParagraph: View {
    public var text: AttributedString

    public init(_ text: String) {
        self.text = AttributedString(text)
    }

    public init(_ text: AttributedString) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .fixedSize(horizontal: false, vertical: true)
            .textSelection(.enabled)
    }
}

/// Inline code chip: mono, `code.inlineFg` on `code.inlineBg`.
public struct NotionInlineCode: View {
    public var text: String

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .font(NotionFont.mono(NotionTokens.FontSize.body))
            .foregroundStyle(NotionTokens.Colors.codeInlineFg)
            .padding(.horizontal, NotionTokens.Spacing.xs)
            .padding(.vertical, 1)
            .background(
                NotionTokens.Colors.codeInlineBg,
                in: RoundedRectangle(cornerRadius: NotionTokens.Radius.xs)
            )
    }
}

/// Quotation with a 3pt `borderStrong` rail and muted text.
public struct NotionBlockquote<Content: View>: View {
    @ViewBuilder public var content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        HStack(alignment: .top, spacing: NotionTokens.Spacing.lg) {
            RoundedRectangle(cornerRadius: 1.5)
                .fill(NotionTokens.Colors.borderStrong)
                .frame(width: 3)
            VStack(alignment: .leading, spacing: NotionTokens.Spacing.md) {
                content
            }
            .foregroundStyle(NotionTokens.Colors.textMuted)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
