//
/* Project: ClarityFeedbackKit
   File: FeedbackMetadataFooter
   Created by Paul Darcey on 24/8/2026
   © 2026 Xerodonia Pty Ltd. All rights reserved
------------------------------------------------ */
import SwiftUI

/// Read-only display of what gets attached to every report — app version, OS version,
/// device model, and any ``FeedbackDetail``s the host app passed to `configure` (#1063) — so
/// the reporter can see it's included without needing to type it themselves.
///
/// The details are read once, when the footer appears, and sent as they are then read again
/// at submission.
struct FeedbackMetadataFooter: View {
    @State private var details: [FeedbackDetail] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let appVersion = DeviceInfo.appVersion {
                LabeledContent("App version", value: appVersion)
            }
            LabeledContent("OS version", value: DeviceInfo.osVersion)
            LabeledContent("Device", value: DeviceInfo.deviceModel)
            ForEach(details.prefix(ReportBody.maximumDetails).enumerated(), id: \.offset) { _, detail in
                LabeledContent(detail.label, value: detail.value)
            }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .onAppear {
            details = ClarityFeedback.currentDetails
        }
    }
}

#if DEBUG
#Preview {
    FeedbackMetadataFooter()
        .padding()
}
#endif
