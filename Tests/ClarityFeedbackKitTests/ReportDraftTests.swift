//
/* Project: ClarityFeedbackKit
   File: ReportDraftTests
   Created by Paul Darcey on 29/11/2026
   © 2026 Xerodonia Pty Ltd. All rights reserved
------------------------------------------------ */
import ClarityTesting
import Foundation
import Testing
@testable import ClarityFeedbackKit

/// Tests for when the form lets a report be sent.
@Suite("ReportDraft")
struct ReportDraftTests {
    @Test("A report needs a title and a description that aren't just whitespace")
    func needsBothFields() {
        #expect(!ReportDraft().canSubmit)
        #expect(!ReportDraft(title: "Bug", description: " \n").canSubmit)
        #expect(!ReportDraft(title: "\t", description: "It broke").canSubmit)
        #expect(ReportDraft(title: "Bug", description: "It broke").canSubmit)
    }

    @Test(
        "A title over 256 characters can't be sent",
        .clarity(986, "No length limit on title or description")
    )
    func titleLimit() {
        let atLimit = ReportDraft(title: String(repeating: "t", count: 256), description: "It broke")
        #expect(atLimit.canSubmit)
        #expect(!atLimit.isTitleTooLong)

        let over = ReportDraft(title: String(repeating: "t", count: 257), description: "It broke")
        #expect(over.isTitleTooLong)
        #expect(!over.canSubmit)
    }

    @Test(
        "A description over 58,000 characters can't be sent",
        .clarity(986, "No length limit on title or description")
    )
    func descriptionLimit() {
        let atLimit = ReportDraft(title: "Bug", description: String(repeating: "d", count: 58_000))
        #expect(atLimit.canSubmit)

        let over = ReportDraft(title: "Bug", description: String(repeating: "d", count: 58_001))
        #expect(over.isDescriptionTooLong)
        #expect(!over.canSubmit)
    }

    @Test(
        "Lengths are counted in UTF-16, as the relay counts them",
        .clarity(986, "No length limit on title or description")
    )
    func countsUTF16() {
        // 129 emoji are 129 characters but 258 UTF-16 code units: over the relay's 256.
        let draft = ReportDraft(title: String(repeating: "🐞", count: 129), description: "It broke")
        #expect(draft.titleLength == 258)
        #expect(!draft.canSubmit)
    }

    @Test("The longest description plus the most details still fits the relay's 60,000")
    func longestBodyFitsTheRelay() {
        let label = String(repeating: "l", count: ReportBody.maximumLabelLength + 10)
        let value = String(repeating: "v", count: ReportBody.maximumValueLength + 10)
        let details = (1...ReportBody.maximumDetails).map { _ in FeedbackDetail(label: label, value: value) }
        let body = ReportBody.text(
            description: String(repeating: "d", count: ReportDraft.maximumDescriptionLength),
            details: details
        )
        #expect(body.utf16.count <= 60_000)
    }
}
