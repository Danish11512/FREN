import Foundation

struct DeepLinkRouter {
    /// Returns the URL that opens the platform's native app to the given contact.
    /// Returns nil if the platform is .other (no scheme defined).
    static func url(for platform: Platform, contactId: String) -> URL? {
        platform.deepLinkURL(for: contactId)
    }
}
