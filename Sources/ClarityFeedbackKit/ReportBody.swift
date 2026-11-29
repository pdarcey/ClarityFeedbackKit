//
/* Project: ClarityFeedbackKit
   File: ReportBody
   Created by Paul Darcey on 29/11/2026
   © 2026 Xerodonia Pty Ltd. All rights reserved
------------------------------------------------ */
import Foundation

/// Builds the text that's sent as a report's `body`: the reporter's description, then the host
/// app's ``FeedbackDetail``s under a `---` line (#1063).
///
/// The relay adds its own `---` and the app, OS and device lines after this, and limits the
/// whole body to 60,000 characters. The caps here keep the details' share small, so a
/// description within ``ReportDraft/maximumDescriptionLength`` always fits.
enum ReportBody {
    /// The most details sent with one report; any more are left out.
    static let maximumDetails = 10

    /// The longest label sent, in UTF-16 code units (as the relay counts).
    static let maximumLabelLength = 50

    /// The longest value sent, in UTF-16 code units: the relay's limit for its own metadata.
    static let maximumValueLength = 100

    /// The report's body text.
    /// - Parameters:
    ///   - description: What the reporter typed.
    ///   - details: The host app's details. Blank ones are skipped.
    /// - Returns: The description alone when there are no usable details; otherwise the
    ///   description, a blank line, `---`, and one `**Label:** `value`` line per detail.
    static func text(description: String, details: [FeedbackDetail]) -> String {
        let lines = details
            .compactMap(line(for:))
            .prefix(maximumDetails)
        guard !lines.isEmpty else {
            return description
        }
        return ([description, "", "---"] + lines).joined(separator: "\n")
    }

    /// One detail as a Markdown line, matching the relay's own metadata lines, or `nil` when
    /// the label or the value is blank.
    private static func line(for detail: FeedbackDetail) -> String? {
        let label = cleaned(detail.label, maximumLength: maximumLabelLength)
        let value = cleaned(detail.value, maximumLength: maximumValueLength)
        guard !label.isEmpty, !value.isEmpty else {
            return nil
        }
        // A backtick would end the code span early, and `*` in the label would break the
        // bold text, so swap them for look-alikes. (GitHub ignores `_` inside a word.)
        let safeLabel = label.replacing("*", with: "∗")
        let safeValue = value.replacing("`", with: "'")
        return "**\(safeLabel):** `\(safeValue)`"
    }

    /// One line, trimmed and shortened: control characters (including newlines) become spaces.
    private static func cleaned(_ text: String, maximumLength: Int) -> String {
        let singleLine = String(
            text.unicodeScalars.map { CharacterSet.controlCharacters.contains($0) ? " " : Character($0) }
        )
        .trimmingCharacters(in: .whitespaces)
        return truncated(singleLine, toUTF16Length: maximumLength)
    }

    /// `text`, cut at a character boundary so it's at most `length` UTF-16 code units long.
    private static func truncated(_ text: String, toUTF16Length length: Int) -> String {
        guard text.utf16.count > length else {
            return text
        }
        var result = ""
        for character in text {
            guard result.utf16.count + character.utf16.count <= length else {
                break
            }
            result.append(character)
        }
        return result
    }
}
