//
/* Project: ClarityFeedbackKit
   File: ReportBodyTests
   Created by Paul Darcey on 29/11/2026
   © 2026 Xerodonia Pty Ltd. All rights reserved
------------------------------------------------ */
import Foundation
import Testing
@testable import ClarityFeedbackKit

/// Tests for the body text sent with a report: the description, then the host's details.
@Suite("ReportBody")
struct ReportBodyTests {
    @Test("With no details, the body is just the description")
    func noDetails() {
        #expect(ReportBody.text(description: "It broke", details: []) == "It broke")
    }

    @Test("Details follow the description under a --- line, one per line")
    func details() {
        let text = ReportBody.text(
            description: "It broke",
            details: [
                FeedbackDetail(label: "Region data", value: "2026.11.2"),
                FeedbackDetail(label: "Theme", value: "Dark")
            ]
        )
        #expect(text == "It broke\n\n---\n**Region data:** `2026.11.2`\n**Theme:** `Dark`")
    }

    @Test("Blank details are skipped, and only blank ones means no --- line")
    func blankDetails() {
        let blanks = [FeedbackDetail(label: " ", value: "x"), FeedbackDetail(label: "Label", value: "\n")]
        #expect(ReportBody.text(description: "It broke", details: blanks) == "It broke")
    }

    @Test("A detail can't add lines, end its code span, or break the bold label")
    func detailsAreOneSafeLine() {
        let text = ReportBody.text(
            description: "It broke",
            details: [FeedbackDetail(label: "Re*gion\ndata", value: "1.0`\n---\n**Fake:** x")]
        )
        #expect(text == "It broke\n\n---\n**Re∗gion data:** `1.0' --- **Fake:** x`")
    }

    @Test("At most 10 details are sent, with labels cut to 50 and values to 100 UTF-16 code units")
    func detailsAreCapped() {
        let long = String(repeating: "é", count: 150)
        let many = (1...12).map { FeedbackDetail(label: "Detail \($0)", value: long) }
        let text = ReportBody.text(description: "It broke", details: many)
        let lines = text.split(separator: "\n").filter { $0.hasPrefix("**") }
        #expect(lines.count == ReportBody.maximumDetails)
        #expect(!text.contains("Detail 11"))
        #expect(lines[0] == "**Detail 1:** `\(String(repeating: "é", count: 100))`")

        let longLabel = ReportBody.text(description: "x", details: [FeedbackDetail(label: long, value: "v")])
        #expect(longLabel.hasSuffix("**\(String(repeating: "é", count: 50)):** `v`"))
    }

    @Test("An emoji isn't cut in half at the limit")
    func truncationKeepsWholeCharacters() {
        // 99 ASCII characters, then an emoji that takes 2 UTF-16 code units: 101 in all.
        let value = String(repeating: "a", count: 99) + "🐞"
        let text = ReportBody.text(description: "x", details: [FeedbackDetail(label: "L", value: value)])
        #expect(text.hasSuffix("`\(String(repeating: "a", count: 99))`"))
    }
}
