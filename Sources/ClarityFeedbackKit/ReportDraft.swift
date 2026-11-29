//
/* Project: ClarityFeedbackKit
   File: ReportDraft
   Created by Paul Darcey on 29/11/2026
   © 2026 Xerodonia Pty Ltd. All rights reserved
------------------------------------------------ */
import Foundation

/// What the reporter has typed into ``ReportIssueView``, and whether it can be sent (#986).
///
/// Lengths are counted in UTF-16 code units, as the relay counts them, so an emoji-heavy
/// report that looks short enough can't be refused by the relay after the form allowed it.
struct ReportDraft: Equatable, Sendable {
    /// The longest title, matching the relay's and GitHub's limit.
    static let maximumTitleLength = 256

    /// The longest description. The relay allows 60,000 for the whole body; this leaves room
    /// for the host app's details (``ReportBody``).
    static let maximumDescriptionLength = 58_000

    /// The report's title.
    var title = ""

    /// The report's description.
    var description = ""

    /// The title's length, as the relay counts it.
    var titleLength: Int {
        title.utf16.count
    }

    /// The description's length, as the relay counts it.
    var descriptionLength: Int {
        description.utf16.count
    }

    /// `true` when the title is over ``maximumTitleLength``.
    var isTitleTooLong: Bool {
        titleLength > Self.maximumTitleLength
    }

    /// `true` when the description is over ``maximumDescriptionLength``.
    var isDescriptionTooLong: Bool {
        descriptionLength > Self.maximumDescriptionLength
    }

    /// `true` when both fields have something other than whitespace, and neither is too long.
    var canSubmit: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !isTitleTooLong
            && !isDescriptionTooLong
    }
}
