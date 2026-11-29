//
/* Project: ClarityFeedbackKit
   File: LengthLimitMessage
   Created by Paul Darcey on 29/11/2026
   © 2026 Xerodonia Pty Ltd. All rights reserved
------------------------------------------------ */
import SwiftUI

/// Says that a field in ``ReportForm`` is too long to send, with its length and the limit
/// (#986). Shown only while the field is over the limit, when Submit is disabled.
struct LengthLimitMessage: View {
    /// The field's name, such as "Title".
    let field: LocalizedStringKey

    /// The field's length now.
    let length: Int

    /// The longest the field may be.
    let limit: Int

    var body: some View {
        VStack(alignment: .leading) {
            Text(field)
                .bold()
            Text("\(length, format: .number) characters. Shorten it to \(limit, format: .number) to send it.")
        }
        .font(.caption)
        .foregroundStyle(.red)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview {
    LengthLimitMessage(field: "Description", length: 58_123, limit: ReportDraft.maximumDescriptionLength)
        .padding()
}
#endif
