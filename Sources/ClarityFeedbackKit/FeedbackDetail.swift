//
/* Project: ClarityFeedbackKit
   File: FeedbackDetail
   Created by Paul Darcey on 29/11/2026
   © 2026 Xerodonia Pty Ltd. All rights reserved
------------------------------------------------ */
import Foundation

/// One extra detail a host app adds to every report, such as the version of the data it uses
/// (#1063, 2.1.0). Pass them to ``ClarityFeedback/configure(bundle:details:)``.
///
/// Details are shown to the reporter in the form's "Included automatically" section, and added
/// to the end of the report's text, so the relay doesn't need to know about them. Never put
/// anything secret or personal in one: it ends up in the developer's GitHub issue.
public struct FeedbackDetail: Sendable, Hashable {
    /// What the value is, such as `"Region data"`.
    public let label: String

    /// The value, such as `"2026.11.2"`.
    public let value: String

    /// Creates a detail.
    /// - Parameters:
    ///   - label: What the value is, such as `"Region data"`.
    ///   - value: The value, such as `"2026.11.2"`.
    public init(label: String, value: String) {
        self.label = label
        self.value = value
    }
}
