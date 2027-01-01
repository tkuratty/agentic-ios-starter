import SwiftUI

struct AboutScreen: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    NavigationStack {
      List {
        Section {
          Link("プライバシーポリシー", destination: PublicPage.privacyPolicy.url)
          Link("サポート", destination: PublicPage.support.url)
        }
        Section {
          LabeledContent("バージョン") { Text(verbatim: Bundle.main.versionAndBuild) }
        }
      }
      .navigationTitle("このアプリについて")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button("閉じる") { dismiss() }
        }
      }
    }
  }
}

extension Bundle {
  /// For example "1.0 (18)". The build number tells apart two builds of one version.
  fileprivate var versionAndBuild: String {
    let version = object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    let build = object(forInfoDictionaryKey: kCFBundleVersionKey as String) as? String ?? "?"
    return "\(version) (\(build))"
  }
}

#Preview {
  AboutScreen()
}
