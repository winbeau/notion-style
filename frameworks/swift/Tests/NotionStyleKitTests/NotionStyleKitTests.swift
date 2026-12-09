import SwiftUI
import XCTest
@testable import NotionStyleKit
#if canImport(AppKit)
import AppKit
#endif

final class NotionStyleKitTests: XCTestCase {

    // MARK: - Token Parity & Dynamic Appearance Resolution

    #if canImport(AppKit)
    private func resolveSRGB(
        _ color: Color,
        appearanceName: NSAppearance.Name
    ) -> (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat) {
        let appearance = NSAppearance(named: appearanceName)!
        var resolved: NSColor = .clear
        appearance.performAsCurrentDrawingAppearance {
            resolved = NSColor(color).usingColorSpace(.sRGB) ?? NSColor(color)
        }
        return (
            r: resolved.redComponent,
            g: resolved.greenComponent,
            b: resolved.blueComponent,
            a: resolved.alphaComponent
        )
    }

    func testDynamicSurfaceAndBorderTokensResolveLightAndDark() {
        let bgLight = resolveSRGB(NotionTokens.Colors.bg, appearanceName: .aqua)
        let bgDark = resolveSRGB(NotionTokens.Colors.bg, appearanceName: .darkAqua)
        XCTAssertEqual(bgLight.r, 1.0, accuracy: 0.01)
        XCTAssertEqual(bgLight.g, 1.0, accuracy: 0.01)
        XCTAssertEqual(bgLight.b, 1.0, accuracy: 0.01)
        XCTAssertEqual(bgDark.r, 0x0d / 255.0, accuracy: 0.01)
        XCTAssertEqual(bgDark.g, 0x11 / 255.0, accuracy: 0.01)
        XCTAssertEqual(bgDark.b, 0x17 / 255.0, accuracy: 0.01)

        // lineStrong must match borderStrong in both appearances
        let borderStrongLight = resolveSRGB(NotionTokens.Colors.borderStrong, appearanceName: .aqua)
        let lineStrongLight = resolveSRGB(NotionColors.lineStrong, appearanceName: .aqua)
        XCTAssertEqual(lineStrongLight.r, borderStrongLight.r, accuracy: 0.001)
        XCTAssertEqual(lineStrongLight.g, borderStrongLight.g, accuracy: 0.001)
        XCTAssertEqual(lineStrongLight.b, borderStrongLight.b, accuracy: 0.001)

        let borderStrongDark = resolveSRGB(NotionTokens.Colors.borderStrong, appearanceName: .darkAqua)
        let lineStrongDark = resolveSRGB(NotionColors.lineStrong, appearanceName: .darkAqua)
        XCTAssertEqual(lineStrongDark.r, borderStrongDark.r, accuracy: 0.001)
        XCTAssertEqual(lineStrongDark.g, borderStrongDark.g, accuracy: 0.001)
        XCTAssertEqual(lineStrongDark.b, borderStrongDark.b, accuracy: 0.001)
    }

    func testHighlightAndChartTokensResolveLightAndDark() {
        let flashLight = resolveSRGB(NotionColors.highlightFlashBg, appearanceName: .aqua)
        let flashDark = resolveSRGB(NotionColors.highlightFlashBg, appearanceName: .darkAqua)
        XCTAssertEqual(flashLight.a, 0.45, accuracy: 0.02)
        XCTAssertEqual(flashDark.a, 0.35, accuracy: 0.02)

        let chartPrimaryLight = resolveSRGB(NotionColors.chartPrimary, appearanceName: .aqua)
        let chartPrimaryDark = resolveSRGB(NotionColors.chartPrimary, appearanceName: .darkAqua)
        XCTAssertEqual(chartPrimaryLight.r, 0x23 / 255.0, accuracy: 0.01)
        XCTAssertEqual(chartPrimaryLight.g, 0x83 / 255.0, accuracy: 0.01)
        XCTAssertEqual(chartPrimaryLight.b, 0xe2 / 255.0, accuracy: 0.01)
        XCTAssertEqual(chartPrimaryDark.r, 0x52 / 255.0, accuracy: 0.01)
        XCTAssertEqual(chartPrimaryDark.g, 0xa0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(chartPrimaryDark.b, 0xf8 / 255.0, accuracy: 0.01)

        let chartSecondaryLight = resolveSRGB(NotionColors.chartSecondary, appearanceName: .aqua)
        let chartSecondaryDark = resolveSRGB(NotionColors.chartSecondary, appearanceName: .darkAqua)
        XCTAssertEqual(chartSecondaryLight.r, 0x2f / 255.0, accuracy: 0.01)
        XCTAssertEqual(chartSecondaryLight.g, 0xa4 / 255.0, accuracy: 0.01)
        XCTAssertEqual(chartSecondaryLight.b, 0x92 / 255.0, accuracy: 0.01)
        XCTAssertEqual(chartSecondaryDark.r, 0x3f / 255.0, accuracy: 0.01)
        XCTAssertEqual(chartSecondaryDark.g, 0xb9 / 255.0, accuracy: 0.01)
        XCTAssertEqual(chartSecondaryDark.b, 0x50 / 255.0, accuracy: 0.01)

        let chartGridLight = resolveSRGB(NotionColors.chartGrid, appearanceName: .aqua)
        let chartGridDark = resolveSRGB(NotionColors.chartGrid, appearanceName: .darkAqua)
        XCTAssertEqual(chartGridLight.r, 0xed / 255.0, accuracy: 0.01)
        XCTAssertEqual(chartGridDark.r, 0x30 / 255.0, accuracy: 0.01)
    }
    #endif

    func testRadiusAndLayoutTokensMatchSpec() {
        XCTAssertEqual(NotionTokens.Radius.xs, 4)
        XCTAssertEqual(NotionTokens.Radius.sm, 6)
        XCTAssertEqual(NotionTokens.Radius.md, 8)
        XCTAssertEqual(NotionTokens.Radius.lg, 12)
        XCTAssertEqual(NotionTokens.Radius.xl, 16)
        XCTAssertEqual(NotionTokens.Radius.pill, 9999)

        XCTAssertEqual(NotionTokens.Layout.readingWidth, 720)
        XCTAssertEqual(NotionTokens.Layout.contentWidth, 1120)
        XCTAssertEqual(NotionTokens.Layout.headerHeight, 56)
        XCTAssertEqual(NotionTokens.Layout.controlHeightSm, 32)
        XCTAssertEqual(NotionTokens.Layout.controlHeightMd, 36)
    }

    // MARK: - Semantic Enums

    func testCategoriesStatusesAndCalloutTones() {
        XCTAssertEqual(NotionCategory.allCases.count, 7)
        for category in NotionCategory.allCases {
            XCTAssertFalse(category.label.isEmpty)
            _ = category.foreground
            _ = category.tintForeground
            _ = category.tintBackground
        }

        XCTAssertEqual(NotionStatus.allCases, [.success, .warning, .danger, .info, .neutral])
        for status in NotionStatus.allCases {
            _ = status.foreground
            _ = status.background
            _ = status.border
        }

        XCTAssertEqual(NotionCalloutTone.allCases, [.neutral, .info, .success, .warning, .danger])
        for tone in NotionCalloutTone.allCases {
            XCTAssertFalse(tone.defaultSystemImage.isEmpty)
            _ = tone.foreground
            _ = tone.background
            _ = tone.border
        }

        XCTAssertEqual(NotionSkeletonPreset.allCases, [.list, .card, .paragraph])
    }

    // MARK: - Component Initialization

    func testThreeStateTriadInitialization() {
        let skeleton = NotionLoadingSkeleton(preset: .card, count: 0, accessibilityLabel: "Loading tasks")
        XCTAssertEqual(skeleton.preset, .card)
        XCTAssertEqual(skeleton.count, 1) // Clamped to at least 1
        XCTAssertEqual(skeleton.accessibilityLabelText, "Loading tasks")

        let empty = NotionEmptyState(
            systemImage: "doc.text",
            title: "No pages yet",
            message: "Create a page to begin tracking.",
            actionTitle: "New Page",
            action: {}
        )
        XCTAssertEqual(empty.systemImage, "doc.text")
        XCTAssertEqual(empty.title, "No pages yet")
        XCTAssertEqual(empty.message, "Create a page to begin tracking.")
        XCTAssertEqual(empty.actionTitle, "New Page")
        XCTAssertNotNil(empty.action)

        let error = NotionErrorState(
            title: "Sync failed",
            message: "Unable to reach workspace server.",
            retryTitle: "Try Again",
            onRetry: {}
        )
        XCTAssertEqual(error.systemImage, "exclamationmark.circle")
        XCTAssertEqual(error.title, "Sync failed")
        XCTAssertEqual(error.message, "Unable to reach workspace server.")
        XCTAssertEqual(error.retryTitle, "Try Again")
        XCTAssertNotNil(error.onRetry)
    }

    func testWorkspacePrimitivesInitialization() {
        let card = NotionCard(subtle: true, padding: 20) {
            Text("Card content")
        }
        XCTAssertTrue(card.subtle)
        XCTAssertEqual(card.padding, 20)

        let textCallout = NotionCallout("Deadline approaches tomorrow.", tone: .warning, title: "Reminder")
        XCTAssertEqual(textCallout.tone, .warning)
        XCTAssertEqual(textCallout.title, "Reminder")
        XCTAssertEqual(textCallout.systemImage, NotionCalloutTone.warning.defaultSystemImage)

        let customCallout = NotionCallout(tone: .info, systemImage: "sparkles") {
            Text("Custom content")
        }
        XCTAssertEqual(customCallout.tone, .info)
        XCTAssertEqual(customCallout.systemImage, "sparkles")

        let propRow = NotionPropertyRow("Status", value: "In Progress", systemImage: "circle.dashed", labelWidth: 110)
        XCTAssertEqual(propRow.label, "Status")
        XCTAssertEqual(propRow.systemImage, "circle.dashed")
        XCTAssertEqual(propRow.labelWidth, 110)

        var checked = false
        let binding = Binding(get: { checked }, set: { checked = $0 })
        let todoRow = NotionCheckboxRow(isChecked: binding, title: "Review PR", subtitle: "Today") {
            NotionStatusPill(.warning, label: "P1")
        }
        XCTAssertEqual(todoRow.title, "Review PR")
        XCTAssertEqual(todoRow.subtitle, "Today")
        XCTAssertFalse(todoRow.isChecked)

        let simpleTodoRow = NotionCheckboxRow(isChecked: binding, title: "Ship release")
        XCTAssertEqual(simpleTodoRow.title, "Ship release")

        let sidebarRow = NotionSidebarRow("Tasks", systemImage: "checklist", badge: "12", isSelected: true, action: {})
        XCTAssertEqual(sidebarRow.title, "Tasks")
        XCTAssertTrue(sidebarRow.isSelected)
        XCTAssertNotNil(sidebarRow.action)

        let plainSidebarRow = NotionSidebarRow("Overview", systemImage: "house")
        XCTAssertEqual(plainSidebarRow.title, "Overview")
        XCTAssertFalse(plainSidebarRow.isSelected)
        XCTAssertNil(plainSidebarRow.action)
    }

    // MARK: - API Wire Contract Types

    func testCursorPageAndAPIError() throws {
        struct SampleItem: Decodable, Sendable, Equatable {
            let id: String
            let title: String
        }

        let json = Data("""
        {"items":[{"id":"1","title":"Plan"}],"nextCursor":"cursor_2"}
        """.utf8)
        let page = try JSONDecoder().decode(NotionCursorPage<SampleItem>.self, from: json)
        XCTAssertEqual(page.items, [SampleItem(id: "1", title: "Plan")])
        XCTAssertEqual(page.nextCursor, "cursor_2")

        let error = NotionAPIError(status: 422, detail: "Invalid deadline format", path: "/tasks")
        XCTAssertEqual(error.errorDescription, "Invalid deadline format")
    }

    // MARK: - Design-audit additions

    func testTokenFamiliesAddedByTheDesignAudit() {
        XCTAssertEqual(NotionTokens.Layout.controlHeightXs, 26)
        XCTAssertEqual(NotionTokens.Layout.controlHeightLg, 40)
        XCTAssertEqual(NotionControlSize.small.height, NotionTokens.Layout.controlHeightXs)
        XCTAssertEqual(NotionTokens.FontSize.body, 13)
        XCTAssertEqual(NotionTokens.Spacing.md, 8)
        XCTAssertEqual(NotionTokens.Opacity.disabled, 0.5)
        XCTAssertEqual(NotionTokens.Motion.fastDuration, 0.15)
        XCTAssertEqual(NotionTokens.Colors.chartCategorical.count, 7)
        XCTAssertEqual(NotionChartPalette.categorical.count, 7)
        XCTAssertEqual(NotionTokens.Shadow.panel.light, NotionShadowLayer(radius: 12, x: 0, y: 8))
        XCTAssertEqual(NotionTokens.Shadow.dialog.layer(for: .dark).y, 16)
        _ = NotionTokens.Colors.borderControl
        _ = NotionStatus.info.border
    }

    func testEditorialComponents() {
        let item = NotionArticleCardData(
            id: "a1",
            title: "Token 编译器",
            summary: "一份 tokens.json 输出七个目标。",
            category: .tools,
            authorName: "wen",
            readMinutes: 4,
            createdAtLabel: "12-09"
        )
        XCTAssertFalse(item.liked)
        _ = NotionArticleCard(item, highlight: "token", onOpen: {})
        _ = NotionCodeBlock("let a = 1", language: "swift", title: "A.swift")
        _ = NotionProse { NotionProseHeading("标题", level: 9) }
        XCTAssertEqual(NotionProseHeading("标题", level: 9).level, 3)

        let marked = NotionArticleCard.highlighted("Token 与 token", query: "TOKEN")
        XCTAssertEqual(marked.runs.filter { $0.backgroundColor != nil }.count, 2)
        XCTAssertEqual(NotionArticleCard.highlighted("abc", query: "  ").runs.filter { $0.backgroundColor != nil }.count, 0)
    }
}
