//
/* Project: ClarityFeedbackKit
   File: ReportForm
   Created by Paul Darcey on 24/8/2026
   © 2026 Xerodonia Pty Ltd. All rights reserved
------------------------------------------------ */
import SwiftUI

/// ``ReportIssueView``'s editable form: title, description, a note not to include anything
/// private, the automatic metadata footer, and an inline error message after a failed
/// submission attempt. A field that's over its length limit says so (#986).
struct ReportForm: View {
    @Binding var draft: ReportDraft
    let submissionState: SubmissionState

    var body: some View {
        Form {
            Section {
                TextField("Title", text: $draft.title)
                if draft.isTitleTooLong {
                    LengthLimitMessage(
                        field: "Title", length: draft.titleLength, limit: ReportDraft.maximumTitleLength
                    )
                }
                // A bare TextEditor has no border or background of its own, so its edges
                // are effectively invisible inside a Form — especially in dark mode on
                // macOS. Give it a visible container so it reads as an editable field.
                TextEditor(text: $draft.description)
                    .frame(minHeight: 120)
                    .scrollContentBackground(.hidden)
                    .padding(6)
                    .background(.thinMaterial, in: .rect(cornerRadius: 8))
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.secondary.opacity(0.3))
                    }
                    .accessibilityLabel("Description")
                if draft.isDescriptionTooLong {
                    LengthLimitMessage(
                        field: "Description",
                        length: draft.descriptionLength,
                        limit: ReportDraft.maximumDescriptionLength
                    )
                }
            } header: {
                Text("Describe the issue")
            } footer: {
                // macOS's form style shows a footer at body size; make it read as a note there too.
                Text("Don't include passwords or personal information. Your report is sent to the developer.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Section("Included automatically") {
                FeedbackMetadataFooter()
            }
            if case .failed(let message) = submissionState {
                Section {
                    Text(message)
                        .foregroundStyle(.red)
                }
            }
        }
        .disabled(submissionState == .submitting)
        .padding()
    }
}

#if DEBUG
#Preview("Over the limit") {
    @Previewable @State var draft = ReportDraft(
        title: String(repeating: "Long title ", count: 30),
        description: "It broke when I tapped Save."
    )
    ReportForm(draft: $draft, submissionState: .idle)
}
#endif
