//
/* Project: ClarityFeedbackKit
   File: NoRedirectSession
   Created by Paul Darcey on 12/11/2026
   © 2026 Xerodonia Pty Ltd. All rights reserved
------------------------------------------------ */
import Foundation

/// `FeedbackClient`'s real network path: a session of the kit's own, with every redirect
/// refused by ``NoRedirectDelegate`` (#679).
///
/// The session is ephemeral and keeps nothing (#899): no cookies, no credential store, no
/// cache. It's never `URLSession.shared`, so a `URLProtocol` that the host app or a
/// third-party SDK registers with `URLProtocol.registerClass` never sees the ingest token
/// or the user's report.
struct NoRedirectSession: URLRequestPerforming {
    /// The session the requests go through.
    let session: URLSession

    /// Creates the network path over `session` (the kit's own ephemeral session by default).
    init(session: URLSession = NoRedirectSession.privateSession) {
        self.session = session
    }

    /// Performs the request, refusing redirects.
    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try await session.data(for: request, delegate: NoRedirectDelegate())
    }

    /// The kit's one session, made once and reused for every report.
    static let privateSession = URLSession(configuration: privateConfiguration)

    /// An ephemeral configuration that stores nothing and doesn't share the host app's
    /// cookies, credentials or cache.
    static var privateConfiguration: URLSessionConfiguration {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpCookieStorage = nil
        configuration.httpShouldSetCookies = false
        configuration.urlCredentialStorage = nil
        configuration.urlCache = nil
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        configuration.timeoutIntervalForRequest = 30
        return configuration
    }
}
