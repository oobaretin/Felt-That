import Foundation

/// Public legal links for App Store (Guideline 3.1.2 / 5.1).
/// Replace `privacyPolicy` with a dedicated domain when you have one.
enum LegalURLs {
    static let privacyPolicy = URL(string: "https://github.com/oobaretin/Felt-That/blob/main/docs/privacy-policy.md")!
    static let termsOfUse = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
}

enum LegalCopy {
    static let subscriptionDisclosure = """
    Subscriptions renew automatically unless canceled at least 24 hours before the end of the current period. \
    Payment is charged to your Apple ID. Manage or cancel in Settings → Apple ID → Subscriptions.
    """
}