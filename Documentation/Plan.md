# ClarityFeedbackKit: Plan

Written on 17 Nov 2026, when the docs moved into `Documentation/` (#901). The package was built and
hardened before it had a plan of its own; that work is summarised under "Done". Revised on 29 Nov
2026: #256, #434 and #435 closed; #986, #1054, #1055 and the kit's part of Borderstamp #1062 (#1063)
added, aiming at a 2.1.0 release. Agreed with Paul on 29 Nov 2026; Stages 1–3 done; 2.1.0 tagged locally, waiting for Paul's OK to push.

## Goal

A tiny Swift package that lets an app's users send a bug report or idea, as a GitHub issue that
Clarity imports. It never holds a GitHub credential: it posts to the Clarity Feedback Relay with a
per-app ingest token, and shows users only fixed, harmless messages.

## Decisions

| Decision | Choice | Date |
|---|---|---|
| No "View on GitHub" link after sending (#434) | The repo is internal plumbing and may be private; the issue's URL is logged instead | 2026-09-30 |
| How a host supplies the token (#255) | `configure()` with no values: the relay URL from an obfuscated `Secrets.swift`, the token from the host's Info.plist via an uncommitted `.xcconfig` (Paul's design). It removed the old API, so 2.0.0 | 2026-11-12 |
| Errors shown to users (#680) | Three fixed messages; the relay's text goes to the log | 2026-11-12 |
| Redirects (#679) | Refused, so the token only ever goes to the relay | 2026-11-12 |
| Platforms | macOS 26 and iOS 26, matching Clarity's floor, not the usual 27 (`CLAUDE.md`) | 2026-11-12 |
| ClarityTesting | Linked into the test target, by URL | 2026-11-17 |
| Docs | In `Documentation/`, like every other repo (#901) | 2026-11-17 |
| #256, #434, #435 | Closed by Paul: the HTTPS check shipped in 2.0.0, the link is gone, and the global-config tests are in one `.serialized` suite | 2026-11-29 |
| Host details in reports (Borderstamp #1062) | `configure` takes optional label/value details, read when a report is sent, shown in the footer and appended to the body text, so the relay doesn't change. Kit side is #1063, released as 2.1.0 with Paul's OK | 2026-11-29 |
| #875 (obfuscate) | Fixed in obfuscate in this session, then `Secrets.swift` regenerated | 2026-11-29 |
| #986 wording and limits | "Don't include passwords or personal information. Your report is sent to the developer." Title ~256, description ~60,000 | 2026-11-29 |
| #1063 API | `configure(details: { [FeedbackDetail(label:value:)] })`, `FeedbackDetail` public; details appended to the body under a `---` line | 2026-11-29 |
| Releases | One 2.1.0 for everything; no 2.0.1 | 2026-11-29 |
| #1054 outcome | Option 1: close it as done by the relay; don't strip images, links or HTML (camo proxies images, and Paul reads every report) | 2026-11-29 |
| Detail and description caps | Labels ≤ 50, values ≤ 100, at most 10 details; description ≤ 58,000 (UTF-16), so the body always fits the relay's 60,000 | 2026-11-29 |

## Done

- 1.0.0: the form, the client and the relay contract (Aug–Oct 2026).
- 2.0.0 (tagged and pushed 12 Nov 2026): #679, #680, #255 and #257.
- #256, #434, #435 closed (29 Nov 2026).

## Stages

### Stage 1: The 15 Nov audit's security findings ✅ 2026-11-29

- [x] #899: an ephemeral session of its own, not `URLSession.shared` (no cookies, credential store or
      cache), with a test that the default session isn't `.shared`
- [x] #900: log the relay's error text and redirect `Location` as `.private`; the status code stays public
- [x] #875: keep the `Playgrounds` import and `#Playground` block out of release builds. The fix is in
      obfuscate (`CLI/obfuscate`, its own repo and release), then regenerate `Secrets.swift` here (obfuscate #1064)

### Stage 2: The form and the report (2.1.0) ✅ 2026-11-29

- [x] #1063: host details. `FeedbackDetail(label:value:)` and an optional `details` closure on
      `configure(bundle:details:)`, shown in `FeedbackMetadataFooter` and appended to the body by
      `ReportBody`. Tests
- [x] #986: the privacy line under the form's first section, and length limits in `ReportDraft`: title
      256, description 58,000 (UTF-16, as the relay counts, so the description plus the capped details
      fits the relay's 60,000). Over a limit, Submit is disabled and the count is shown. Tests
- [x] #1054: already done by the relay (relay #259, live 13 Nov 2026): @mentions and `owner/repo#N`
      references are neutralised in the title and body. Closed on Paul's decision; images, links and
      HTML are left alone. Stage 3's Readme records it

### Stage 3: The Readme for integrators ✅ 2026-11-29

- [x] #873: an "Upgrading from 1.x" section, including revoking any token that was ever in source
- [x] #874: say that 2.x only works with Xerodonia's relay, and tokens come from Xerodonia
- [x] #1055: warn that only the literal `$(CLARITY_FEEDBACK_APP_TOKEN)` goes in the Info tab or Build
      Settings, and suggest a `git grep` check before committing
- [x] Document 2.1.0: details (#1063), the privacy line and limits (#986), the logging privacy (#900);
      update the public-API line here and in `CLAUDE.md`

### Stage 4: Release 2.1.0

- [x] Readme front matter to 2.1.0, changelog with `--version 2.1.0`, commit, annotated tag `2.1.0`
- [ ] Push `main` and the tag (with Paul's OK): that's what releases it to hosts

### Stage 5: Host apps move to 2.x

- [ ] Each host app adds the `.xcconfig` and the `ClarityFeedbackAppToken` key, then calls
      `configure()`. The first real submission also proves the relay end to end (relay #451).
      The base configuration is a committed `<App>.xcconfig` that does `#include? "Secrets.xcconfig"`,
      never `Secrets.xcconfig` itself, or a clone without the secret can't build (Readme, 18 Nov 2026).
      - [x] RomanX (18 Nov 2026, RomanX #941 and #945)
      - [ ] Borderstamp: Borderstamp #1062 steps 1 and 3 (move to 2.1.0, pass "Region data: <dataVersion>")
      - [ ] Blueprint (still on the 1.x `configure(ingestURL:appToken:)`)

## Later

- Attachments and write-back to GitHub: deliberate cuts from v1 (Readme, "What it deliberately
  doesn't do").
- #871: regenerate the relay's GitHub token by 10 Feb 2027.
