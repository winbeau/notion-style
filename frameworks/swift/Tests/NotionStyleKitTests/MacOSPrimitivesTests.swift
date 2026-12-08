import SwiftUI
import XCTest
@testable import NotionStyleKit
#if canImport(AppKit)
import AppKit
#endif

/// Covers the macOS workspace primitives: interaction overlay tokens, control
/// sizing, table layout math and the reusable controls' public initialisers.
final class MacOSPrimitivesTests: XCTestCase {

    // MARK: - Interaction Tokens

    #if canImport(AppKit)
    private func rgba(_ color: Color, _ name: NSAppearance.Name) -> [CGFloat] {
        var resolved: NSColor = .clear
        NSAppearance(named: name)!.performAsCurrentDrawingAppearance {
            resolved = NSColor(color).usingColorSpace(.sRGB) ?? NSColor(color)
        }
        return [resolved.redComponent, resolved.greenComponent, resolved.blueComponent, resolved.alphaComponent]
    }

    private func assertColor(
        _ color: Color,
        _ name: NSAppearance.Name,
        rgb: (Int, Int, Int),
        alpha: CGFloat,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let c = rgba(color, name)
        XCTAssertEqual(c[0], CGFloat(rgb.0) / 255, accuracy: 0.01, file: file, line: line)
        XCTAssertEqual(c[1], CGFloat(rgb.1) / 255, accuracy: 0.01, file: file, line: line)
        XCTAssertEqual(c[2], CGFloat(rgb.2) / 255, accuracy: 0.01, file: file, line: line)
        XCTAssertEqual(c[3], alpha, accuracy: 0.01, file: file, line: line)
    }

    func testInteractionOverlayTokensResolveLightAndDark() {
        let lightInk = (55, 53, 47)
        let darkInk = (177, 186, 196)
        assertColor(NotionTokens.Colors.interactionHover, .aqua, rgb: lightInk, alpha: 0.05)
        assertColor(NotionTokens.Colors.interactionSelected, .aqua, rgb: lightInk, alpha: 0.08)
        assertColor(NotionTokens.Colors.interactionPressed, .aqua, rgb: lightInk, alpha: 0.12)
        assertColor(NotionTokens.Colors.interactionHover, .darkAqua, rgb: darkInk, alpha: 0.08)
        assertColor(NotionTokens.Colors.interactionSelected, .darkAqua, rgb: darkInk, alpha: 0.12)
        assertColor(NotionTokens.Colors.interactionPressed, .darkAqua, rgb: darkInk, alpha: 0.16)
        assertColor(NotionTokens.Colors.focusRing, .aqua, rgb: (35, 131, 226), alpha: 0.28)
        assertColor(NotionTokens.Colors.focusRing, .darkAqua, rgb: (56, 139, 253), alpha: 0.35)
    }

    /// The overlays exist because opaque `bgHover` is invisible on `bgSubtle`.
    /// Guard that each state stays distinguishable from the previous one.
    func testInteractionOverlaysAreStrictlyOrdered() {
        for name in [NSAppearance.Name.aqua, .darkAqua] {
            let hover = rgba(NotionTokens.Colors.interactionHover, name)[3]
            let selected = rgba(NotionTokens.Colors.interactionSelected, name)[3]
            let pressed = rgba(NotionTokens.Colors.interactionPressed, name)[3]
            XCTAssertLessThan(hover, selected)
            XCTAssertLessThan(selected, pressed)
        }
    }
    #endif

    func testInteractionStatePrecedence() {
        XCTAssertEqual(NotionInteractionState(isPressed: true, isSelected: true, isHovered: true), .pressed)
        XCTAssertEqual(NotionInteractionState(isPressed: false, isSelected: true, isHovered: true), .selected)
        XCTAssertEqual(NotionInteractionState(isPressed: false, isSelected: false, isHovered: true), .hovered)
        XCTAssertEqual(NotionInteractionState(isPressed: false, isSelected: false, isHovered: false), .idle)
        XCTAssertEqual(NotionInteractionState.idle.overlay, .clear)
        XCTAssertEqual(NotionInteractionState.hovered.overlay, NotionTokens.Colors.interactionHover)
    }

    func testMotionRespectsReduceMotion() {
        XCTAssertNil(NotionMotion.resolved(NotionMotion.hover, reduceMotion: true))
        XCTAssertNotNil(NotionMotion.resolved(NotionMotion.spring, reduceMotion: false))
    }

    // MARK: - Sizing

    func testControlSizesFollowLayoutTokens() {
        XCTAssertEqual(NotionControlSize.small.height, 26)
        XCTAssertEqual(NotionControlSize.regular.height, NotionTokens.Layout.controlHeightSm)
        XCTAssertEqual(NotionControlSize.large.height, NotionTokens.Layout.controlHeightMd)
        XCTAssertLessThan(NotionControlSize.small.fontSize, NotionControlSize.regular.fontSize)
        XCTAssertLessThan(NotionControlSize.regular.fontSize, NotionControlSize.large.fontSize)
        XCTAssertLessThan(NotionControlSize.small.horizontalPadding, NotionControlSize.large.horizontalPadding)
    }

    func testTableColumnWidthResolution() {
        let columns = [
            NotionTableColumn("Name", width: .flexible(min: 220)),
            NotionTableColumn("Tier", width: .fixed(52), alignment: .center),
            NotionTableColumn("Status", width: .fixed(96)),
        ]
        // 800 - 2 gaps * 12 - (52 + 96) = 628 for the single flexible column.
        XCTAssertEqual(NotionTableColumn.resolveWidths(columns, totalWidth: 800, spacing: 12), [628, 52, 96])
        // Flexible columns never shrink below their minimum.
        XCTAssertEqual(NotionTableColumn.resolveWidths(columns, totalWidth: 300, spacing: 12), [220, 52, 96])
        // Two flexible columns split the remainder evenly.
        let split = NotionTableColumn.resolveWidths(
            [NotionTableColumn("A"), NotionTableColumn("B"), NotionTableColumn("C", width: .fixed(40))],
            totalWidth: 400,
            spacing: 10
        )
        XCTAssertEqual(split, [170, 170, 40])
        XCTAssertEqual(NotionTableColumn.resolveWidths([], totalWidth: 400, spacing: 10), [])
        XCTAssertEqual(NotionTableColumn("Due", systemImage: "calendar").id, "Due")
    }

    func testProgressBarClampsInput() {
        XCTAssertEqual(NotionProgressBar(-0.5).clamped, 0)
        XCTAssertEqual(NotionProgressBar(0.4).clamped, 0.4, accuracy: 0.0001)
        XCTAssertEqual(NotionProgressBar(3).clamped, 1)
        XCTAssertEqual(NotionProgressBar(.nan).clamped, 0)
    }

    // MARK: - Component Initialisation

    func testDisplayPrimitivesInitialization() {
        let badge = NotionBadge("S", tone: .category(.recommend), monospaced: true, showsDot: true)
        XCTAssertEqual(badge.text, "S")
        XCTAssertEqual(badge.tone, .category(.recommend))
        XCTAssertTrue(badge.monospaced)
        XCTAssertTrue(badge.showsDot)
        XCTAssertNotEqual(NotionBadge.Tone.status(.success), .status(.danger))

        let stat = NotionStat("Active", value: "11", detail: "of 16")
        XCTAssertEqual(stat.id, "Active")
        XCTAssertEqual(stat.value, "11")
        XCTAssertEqual(NotionStatStrip([stat, NotionStat("Due", value: "3")]).stats.count, 2)

        let header = NotionSectionHeader("Deadlines", count: "6") { EmptyView() }
        XCTAssertEqual(header.title, "Deadlines")
        XCTAssertEqual(header.count, "6")

        XCTAssertEqual(NotionToast("Saved").status, .success)
        XCTAssertEqual(NotionDivider().axis, .horizontal)
        XCTAssertTrue(NotionFormField("Name", isRequired: true) { EmptyView() }.isRequired)
    }

    func testControlsInitialization() {
        var text = ""
        let textBinding = Binding(get: { text }, set: { text = $0 })
        let field = NotionTextField("Search", text: textBinding, systemImage: "magnifyingglass", size: .small, isClearable: true)
        XCTAssertEqual(field.placeholder, "Search")
        XCTAssertEqual(field.systemImage, "magnifyingglass")
        XCTAssertEqual(field.size, .small)
        XCTAssertTrue(field.isClearable)

        let editor = NotionTextEditor("Notes", text: textBinding, minHeight: 80)
        XCTAssertEqual(editor.minHeight, 80)

        enum Tier: String, CaseIterable { case s, a, b }
        var tier = Tier.a
        let tierBinding = Binding(get: { tier }, set: { tier = $0 })
        let picker = NotionMenuPicker(selection: tierBinding, options: Tier.allCases, style: .chip(isActive: true), title: { $0.rawValue })
        XCTAssertEqual(picker.options, Tier.allCases)
        XCTAssertEqual(picker.style, .chip(isActive: true))
        XCTAssertEqual(picker.title(.s), "s")

        let tabs = NotionTabBar(selection: tierBinding, items: [.init(.s, title: "S", count: 5), .init(.a, title: "A")])
        XCTAssertEqual(tabs.items.map(\.id), [.s, .a])
        XCTAssertEqual(tabs.items.first?.count, 5)

        XCTAssertTrue(NotionCheckboxGlyph(isChecked: true).isChecked)
        XCTAssertEqual(NotionCheckboxGlyph(isChecked: false, size: 14).size, 14)
    }
}
