import AppCore
import SwiftUI

/// A sample to replace with the app's first feature. Keep the way to `AboutScreen`: the App Store
/// asks for the privacy policy and a way to contact the developer inside the app.
struct MainScreen: View {
  @State private var counter = SampleCounter(limit: 10)
  @State private var showsAbout = false

  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(spacing: 24) {
          Text(counter.count, format: .number)
            .font(.largeTitle.bold())
            .monospacedDigit()
            .accessibilityLabel("回数")
            .accessibilityValue(Text(counter.count, format: .number))
          Button("数える") { counter.add() }
            .buttonStyle(.borderedProminent)
            .disabled(!counter.canAdd)
          Button("最初に戻す", role: .destructive) { counter.reset() }
            .disabled(counter.count == 0)
        }
        .frame(maxWidth: .infinity)
        .padding()
      }
      .navigationTitle("ホーム")
      .toolbar {
        Button("このアプリについて", systemImage: "info.circle") { showsAbout = true }
      }
      .sheet(isPresented: $showsAbout) { AboutScreen() }
    }
  }
}

#Preview {
  MainScreen()
}
