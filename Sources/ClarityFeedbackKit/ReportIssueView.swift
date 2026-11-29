//
/* Project: ClarityFeedbackKit
   File: ReportIssueView
   Created by Paul Darcey on 24/8/2026
   © 2026 Xerodonia Pty Ltd. All rights reserved
------------------------------------------------ */
import OSLog
import SwiftUI

private let logger = Logger(subsystem: "com.xerodonia.ClarityFeedbackKit", category: "ReportIssueView")

/// A ready-made "Report a Bug" form. It handles submission, in-flight state, and
/// success/error feedback itself. On iOS and iPadOS present it as a sheet; on macOS give it
/// its own `Window` scene (see the Readme), because it closes itself with `dismissWindow()`
/// there (#257). Call ``ClarityFeedback/configure(bundle:details:)`` once, earlier in app launch,
/// and only offer this when ``ClarityFeedback/isConfigured`` is `true`.
///
/// It's text-only: title + description, plus an automatic footer with the app/OS/device and
/// any details the host app passed to `configure` (#1063). The form tells reporters not to
/// include passwords or personal information, and limits each field's length (#986).
/// There's no screenshot/attachment support yet — GitHub's Issues REST API has no
/// first-party attachment endpoint, so that needs blob storage on the relay, which is a
/// deliberate fast-follow rather than a v1 requirement.
public struct ReportIssueView: View {
    @State private var draft = ReportDraft()
    @State private var submissionState: SubmissionState = .idle

    public init() {}

    public var body: some View {
        NavigationStack {
            ReportIssueContent(draft: $draft, submissionState: submissionState)
                .navigationTitle(submissionState == .succeeded ? "Feedback sent" : "Send feedback")
                .toolbar {
                    ReportIssueToolbar(
                        submissionState: submissionState,
                        isSubmitDisabled: !draft.canSubmit,
                        submit: submit
                    )
                }
        }
    }

    private func submit() {
        guard draft.canSubmit else {
            return
        }
        submissionState = .submitting
        let draft = draft
        Task {
            do {
                // The created issue's URL is for the developer, not the reporter — log it
                // for diagnostics rather than surfacing it in the UI.
                let url = try await FeedbackClient().submit(title: draft.title, body: draft.description)
                logger.info("Feedback submitted as \(url.absoluteString)")
                submissionState = .succeeded
            } catch {
                submissionState = .failed(error.localizedDescription)
            }
        }
    }
}

#if DEBUG
#Preview {
    ReportIssueView()
}
#endif
