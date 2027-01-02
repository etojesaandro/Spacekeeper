import SpacekeeperCore
import SwiftUI

/// The app's screen: the Library, Cloud and Backup tabs, and what lies above them.
struct RootView: View {
  private let survey: Survey
  private let uploads: Uploads
  private let kept: Kept
  private let cable: CableBackup
  private let clouds: Clouds
  private let yandex: YandexAccount
  private let google: GoogleAccount
  @ViewState private var asking = false
  @ViewState private var watching = false
  @AppStorage("Spacekeeper.toured") private var welcomed = false
  @Environment(\.scenePhase) private var phase
  // The ClientID names the application to Yandex; it is public, not a secret.
  private let signIn = YandexSignIn(client: "390f25e234be4c8c8ee080c0eba7a3ae")

  /// - Parameters:
  ///   - survey: The library survey.
  ///   - uploads: The move of items to the chosen cloud.
  ///   - kept: What the chosen cloud keeps.
  ///   - cable: The backup to a computer over the cable.
  ///   - clouds: Which cloud is chosen, and who is signed in.
  ///   - yandex: The Yandex Disk account.
  ///   - google: The Google Drive account.
  init(
    survey: Survey,
    uploads: Uploads,
    kept: Kept,
    cable: CableBackup,
    clouds: Clouds,
    yandex: YandexAccount,
    google: GoogleAccount
  ) {
    self.survey = survey
    self.uploads = uploads
    self.kept = kept
    self.cable = cable
    self.clouds = clouds
    self.yandex = yandex
    self.google = google
  }

  var body: some View {
    TabView {
      LibraryTab(survey: survey, uploads: uploads, clouds: clouds, account: openAccount) { deed, items in
        carry(out: deed, on: items)
      }
      .safeAreaInset(edge: .bottom) {
        TransferStrip(uploads: uploads) {
          watching = true
        }
      }
      .tabItem {
        Label("Library", systemImage: "photo.on.rectangle")
      }
      CloudTab(kept: kept, clouds: clouds, account: openAccount)
        .safeAreaInset(edge: .bottom) {
          TransferStrip(uploads: uploads) {
            watching = true
          }
        }
        .tabItem {
          Label("Cloud", systemImage: "icloud")
        }
      BackupTab(cable: cable, clouds: clouds, account: openAccount)
        .tabItem {
          Label("Backup", systemImage: "desktopcomputer")
        }
    }
    .overlay(alignment: .top) {
      if let (title, text, good) = outcome {
        ResultBanner(title: title, text: text, good: good) {
          withAnimation {
            uploads.acknowledge()
          }
        }
        .transition(.move(edge: .top).combined(with: .opacity))
      }
    }
    .animation(.snappy, value: outcome?.0)
    .sensoryFeedback(trigger: outcome?.0) { _, now in
      guard let now, let good = outcome?.2, !now.isEmpty else {
        return nil
      }
      return good ? .success : .warning
    }
    .sheet(isPresented: $asking) {
      Task {
        await uploads.wake()
      }
    } content: {
      AccountSheet(
        clouds: clouds,
        yandex: yandex,
        google: google,
        signIn: signIn,
        busy: !uploads.queue.isEmpty,
        rescan: {
          Task {
            await survey.afresh()
          }
        },
        scanning: survey.scanning
      )
    }
    .sheet(isPresented: $watching) {
      TransfersSheet(uploads: uploads)
        .presentationDetents([.medium, .large])
    }
    .fullScreenCover(isPresented: Binding(get: { !welcomed }, set: { _ in })) {
      Tour(clouds: clouds) {
        AccountSheet(clouds: clouds, yandex: yandex, google: google, signIn: signIn, busy: false)
      } finish: {
        welcomed = true
        Task {
          await survey.run()
        }
      }
    }
    .task {
      // The first launch asks for Photos only once the tour has said why.
      if welcomed {
        await survey.run()
      }
    }
    .task(id: busy) {
      // The cloud may take a while to show a file, and a lost connection comes back.
      guard busy else {
        return
      }
      while !Task.isCancelled {
        try? await Task.sleep(for: .seconds(20))
        await uploads.tick()
      }
    }
    .onChange(of: phase) { _, now in
      if now == .active {
        Task {
          await uploads.wake()
        }
      }
    }
  }

  private func openAccount() {
    asking = true
  }

  private func carry(out deed: Deed, on items: [MediaItem]) {
    Task {
      switch deed {
      case .move:
        await uploads.begin(items, aim: .move)
      case .copy:
        await uploads.begin(items, aim: .copy)
      case .delete:
        await uploads.delete(items)
      }
    }
  }

  /// Whether something is travelling while the app is in front.
  private var busy: Bool {
    phase == .active && !uploads.travelling().isEmpty
  }

  /// The banner to show: its title, its text, and whether the news is good.
  private var outcome: (String, String, Bool)? {
    switch uploads.stage {
    case .done(let title, let text):
      return (title, text, false)
    case .told(let title, let text):
      return (title, text, true)
    case .idle, .working:
      return nil
    }
  }
}
