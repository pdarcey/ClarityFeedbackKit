//
/* Project: ClarityFeedbackKit
   File: DetailSource
   Created by Paul Darcey on 29/11/2026
   © 2026 Xerodonia Pty Ltd. All rights reserved
------------------------------------------------ */
import Foundation

/// A main-actor value that a test's `details` closure reads, standing in for a host app's
/// state (such as its data version), so a test can change it between submissions.
@MainActor
final class DetailSource {
    /// The value the details closure returns.
    var value: String

    /// Creates a source with a starting value.
    nonisolated init(value: String) {
        self.value = value
    }
}
