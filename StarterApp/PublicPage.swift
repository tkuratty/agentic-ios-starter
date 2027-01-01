import Foundation

/// The two published pages, opened in the browser when the user taps a link. `.invalid` leads
/// nowhere: the publish-pages skill puts the real addresses here, and check-release.sh asks for them.
enum PublicPage {
  case privacyPolicy
  case support

  var url: URL {
    switch self {
    case .privacyPolicy: URL(string: "https://example.invalid/privacy/")!
    case .support: URL(string: "https://example.invalid/support/")!
    }
  }
}
