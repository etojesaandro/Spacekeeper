import SwiftUI

/// The tour of the first launch, page by page as in the iPhone's own setup: a greeting,
/// what the app does, a cloud to connect, previews of sorting, filtering, Keep or Kick
/// and moving, and why Photos is asked for next.
struct Tour: View {
  private let clouds: Clouds
  private let accounts: () -> AccountSheet
  private let finish: () -> Void
  @ViewState private var step = Step.hello
  @ViewState private var ahead = true
  @ViewState private var connecting = false
  @ViewState private var linked: Set<String>

  /// - Parameters:
  ///   - clouds: The clouds there are to connect.
  ///   - accounts: The sheet that signs in to them.
  ///   - finish: Called once the tour is over and the library may be read.
  init(clouds: Clouds, accounts: @escaping () -> AccountSheet, finish: @escaping () -> Void) {
    self.clouds = clouds
    self.accounts = accounts
    self.finish = finish
    _linked = ViewState(
      initialValue: Set(clouds.all().filter { $0.signedIn() }.map { $0.key() })
    )
  }

  var body: some View {
    VStack(spacing: 0) {
      top
      ZStack {
        page
          .id(step)
          .transition(
            .asymmetric(
              insertion: .move(edge: ahead ? .trailing : .leading).combined(with: .opacity),
              removal: .move(edge: ahead ? .leading : .trailing).combined(with: .opacity)
            )
          )
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .clipped()
      buttons
    }
    .frame(maxWidth: 560)
    .sheet(isPresented: $connecting) {
      linked = Set(clouds.all().filter { $0.signedIn() }.map { $0.key() })
      clouds.noticed()
    } content: {
      accounts()
    }
  }

  /// Back, the page dots, and the way past the previews.
  private var top: some View {
    HStack {
      Button {
        go(to: step.previous(), ahead: false)
      } label: {
        Image(systemName: "chevron.backward")
          .font(.body.weight(.semibold))
          .frame(width: 44, height: 44)
      }
      .accessibilityLabel("Back")
      .opacity(step == .hello ? 0 : 1)
      .disabled(step == .hello)
      Spacer()
      HStack(spacing: 7) {
        ForEach(Step.allCases, id: \.self) { each in
          Circle()
            .fill(each == step ? Color.primary : Color.secondary.opacity(0.35))
            .frame(width: 7, height: 7)
        }
      }
      .opacity(step == .hello ? 0 : 1)
      .accessibilityHidden(true)
      Spacer()
      Button("Skip") {
        go(to: .photos, ahead: true)
      }
      .font(.body)
      .frame(minWidth: 44, minHeight: 44)
      .opacity(step.preview() ? 1 : 0)
      .disabled(!step.preview())
    }
    .padding(.horizontal, 8)
  }

  @ViewBuilder private var page: some View {
    switch step {
    case .hello:
      Hello()
    case .promise:
      TourPage(
        title: "Free up space,\nkeep every photo",
        text: "Spacekeeper shows what takes the most room and keeps the originals safe elsewhere."
      ) {
        VStack(alignment: .leading, spacing: 22) {
          Point(symbol: "arrow.down.circle", title: "Biggest first",
                text: "Sizes of files on this iPhone, largest at the top.")
          Point(symbol: "checkmark.icloud", title: "Checked before deleting",
                text: "A copy on Yandex Disk or Google Drive is compared with the original first.")
          Point(symbol: "desktopcomputer", title: "Or back up to a computer",
                text: "Over the cable, to Windows, macOS or Linux, in folders by year and month.")
        }
        .padding(.horizontal, 8)
      }
    case .cloud:
      TourPage(
        title: "Connect a Cloud",
        text: "Originals go to your own Yandex Disk or Google Drive. Nothing passes through anyone else."
      ) {
        VStack(spacing: 12) {
          ForEach(clouds.all().indices, id: \.self) { index in
            let account = clouds.all()[index]
            CloudCard(name: account.name(), linked: linked.contains(account.key())) {
              clouds.choose(account)
              connecting = true
            }
          }
          Text("You can do it later with the account button at the top of each tab.")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .padding(.top, 4)
        }
      }
    case .sorting:
      TourPage(
        title: "Biggest first",
        text: "Sort by size or by date with the button at the top right of the Library."
      ) {
        SortingPreview()
      }
    case .filtering:
      TourPage(
        title: "Only what you need",
        text: "Show only photos, only videos, or what is only in iCloud. Years and Months at the bottom group the library by time."
      ) {
        FilteringPreview()
      }
    case .keepOrKick:
      TourPage(
        title: "Keep or Kick",
        text: "Review a year, a month, or the whole library one item at a time. Swipe left to keep it, right to mark it for deletion. You review the whole choice before iOS deletes anything."
      ) {
        KeepOrKickPreview()
      }
    case .moving:
      TourPage(
        title: "Move to the cloud",
        text: "Tap Select, slide across pictures and tap Move. Each copy is checked before iOS asks to delete the original."
      ) {
        MovingPreview()
      }
    case .photos:
      TourPage(
        title: "Your photos stay yours",
        text: "Spacekeeper asks to see your photos next. It reads them on this iPhone only."
      ) {
        Image(systemName: "lock.shield")
          .font(.system(size: 88, weight: .light))
          .foregroundStyle(.tint)
          .symbolRenderingMode(.hierarchical)
          .padding(.vertical, 24)
      }
    }
  }

  @ViewBuilder private var buttons: some View {
    VStack(spacing: 10) {
      Button {
        if step == .photos {
          finish()
        } else {
          go(to: step.next(), ahead: true)
        }
      } label: {
        Text(primary)
          .font(.headline)
          .frame(maxWidth: .infinity, minHeight: 34)
      }
      .buttonStyle(.borderedProminent)
    }
    .controlSize(.large)
    .padding(.horizontal, 24)
    .padding(.top, 12)
    .padding(.bottom, 16)
  }

  private var primary: LocalizedStringKey {
    switch step {
    case .hello:
      return "Get Started"
    case .cloud:
      return linked.isEmpty ? "Set Up Later" : "Continue"
    default:
      return "Continue"
    }
  }

  private func go(to next: Step, ahead: Bool) {
    self.ahead = ahead
    withAnimation(.snappy(duration: 0.4)) {
      step = next
    }
  }
}

/// The pages of the tour, in order.
private enum Step: Int, CaseIterable, Hashable {
  case hello
  case promise
  case cloud
  case sorting
  case filtering
  case keepOrKick
  case moving
  case photos

  func next() -> Step {
    Step(rawValue: rawValue + 1) ?? .photos
  }

  func previous() -> Step {
    Step(rawValue: rawValue - 1) ?? .hello
  }

  /// Whether the page only shows how the app is used, and may be skipped.
  func preview() -> Bool {
    self == .sorting || self == .filtering || self == .keepOrKick || self == .moving
  }
}

/// One page of the tour: a picture or a preview, a large title, and a line about it.
///
/// It scrolls when the text is large or long, so that nothing is ever cut.
private struct TourPage<Picture: View>: View {
  let title: LocalizedStringKey
  let text: LocalizedStringKey
  @ViewBuilder let picture: Picture

  var body: some View {
    ScrollView {
      VStack(spacing: 24) {
        VStack(spacing: 10) {
          Text(title)
            .font(.largeTitle.weight(.bold))
            .multilineTextAlignment(.center)
          Text(text)
            .font(.body)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
        }
        .fixedSize(horizontal: false, vertical: true)
        picture
      }
      .padding(.horizontal, 24)
      .padding(.top, 12)
      .padding(.bottom, 24)
      .frame(maxWidth: .infinity)
    }
    .scrollBounceBehavior(.basedOnSize)
  }
}

/// The greeting, said in one language after another as on a new iPhone.
private struct Hello: View {
  @ViewState private var said = 0
  @Environment(\.accessibilityReduceMotion) private var still

  var body: some View {
    VStack(spacing: 36) {
      Spacer()
      Emblem()
      ZStack {
        Text(verbatim: words[said])
          .font(.system(size: 60, weight: .semibold, design: .rounded))
          .minimumScaleFactor(0.5)
          .lineLimit(1)
          .foregroundStyle(
            LinearGradient(
              colors: [.blue, .teal],
              startPoint: .leading,
              endPoint: .trailing
            )
          )
          .id(said)
          .transition(.opacity.combined(with: .scale(scale: 0.94)))
      }
      .frame(height: 80)
      .accessibilityLabel(Text(verbatim: words[0]))
      Text("Spacekeeper")
        .font(.title3.weight(.semibold))
        .foregroundStyle(.secondary)
      Spacer()
    }
    .padding(.horizontal, 24)
    .task {
      guard !still else {
        return
      }
      while !Task.isCancelled {
        try? await Task.sleep(for: .seconds(1.8))
        withAnimation(.easeInOut(duration: 0.7)) {
          said = (said + 1) % words.count
        }
      }
    }
  }

  /// The user's own language first, then the others the app speaks.
  private var words: [String] {
    let own = String(localized: "Hello")
    let others = ["Hello", "Привет", "Привіт", "Hallo", "Hola", "Bonjour", "Ciao", "Olá", "你好", "こんにちは"]
    return [own] + others.filter { $0 != own }
  }
}

/// The app's mark as on its icon: a shield holding a photo.
private struct Emblem: View {
  var body: some View {
    ZStack {
      RoundedRectangle(cornerRadius: 26, style: .continuous)
        .fill(LinearGradient(colors: [.blue, .teal], startPoint: .topLeading, endPoint: .bottomTrailing))
        .frame(width: 112, height: 112)
        .shadow(color: .blue.opacity(0.3), radius: 16, y: 8)
      Image(systemName: "shield.fill")
        .font(.system(size: 60))
        .foregroundStyle(.white)
      Image(systemName: "photo.fill")
        .font(.system(size: 24))
        .foregroundStyle(.teal)
        .offset(y: -2)
    }
    .accessibilityHidden(true)
  }
}

/// One point of the promise: a symbol, a short title, a line.
private struct Point: View {
  let symbol: String
  let title: LocalizedStringKey
  let text: LocalizedStringKey

  var body: some View {
    HStack(alignment: .top, spacing: 16) {
      Image(systemName: symbol)
        .font(.title2)
        .foregroundStyle(.tint)
        .frame(width: 34)
      VStack(alignment: .leading, spacing: 2) {
        Text(title)
          .font(.headline)
        Text(text)
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }
      .fixedSize(horizontal: false, vertical: true)
      Spacer(minLength: 0)
    }
    .accessibilityElement(children: .combine)
  }
}

/// A cloud to connect, and whether it is.
private struct CloudCard: View {
  let name: String
  let linked: Bool
  let tap: () -> Void

  var body: some View {
    Button(action: tap) {
      HStack(spacing: 14) {
        Image(systemName: linked ? "checkmark.icloud.fill" : "icloud")
          .font(.title2)
          .foregroundStyle(linked ? Color.green : Color.accentColor)
          .frame(width: 34)
        Text(name)
          .font(.headline)
          .foregroundStyle(.primary)
        Spacer(minLength: 8)
        Text(linked ? String(localized: "Signed in") : String(localized: "Connect"))
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(linked ? Color.green : Color.accentColor)
      }
      .padding(16)
      .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
  }
}

/// A made-up picture of the previews: how big it is, whether it is a video, what it shows.
private struct Sample: Identifiable, Hashable {
  let id: Int
  let megabytes: Int
  let video: Bool
  let symbol: String
  let hue: Double

  /// The size as the library shows it.
  func size() -> String {
    Measurement(value: Double(megabytes), unit: UnitInformationStorage.megabytes)
      .formatted(.byteCount(style: .file))
  }
}

/// The pictures every preview shows.
private struct Samples {
  /// Nine samples, newest first.
  func nine() -> [Sample] {
    [
      Sample(id: 0, megabytes: 3, video: false, symbol: "sun.max.fill", hue: 0.11),
      Sample(id: 1, megabytes: 412, video: true, symbol: "figure.run", hue: 0.58),
      Sample(id: 2, megabytes: 5, video: false, symbol: "leaf.fill", hue: 0.33),
      Sample(id: 3, megabytes: 2, video: false, symbol: "pawprint.fill", hue: 0.07),
      Sample(id: 4, megabytes: 1_250, video: true, symbol: "beach.umbrella.fill", hue: 0.52),
      Sample(id: 5, megabytes: 4, video: false, symbol: "fork.knife", hue: 0.02),
      Sample(id: 6, megabytes: 236, video: true, symbol: "birthday.cake.fill", hue: 0.9),
      Sample(id: 7, megabytes: 6, video: false, symbol: "mountain.2.fill", hue: 0.62),
      Sample(id: 8, megabytes: 3, video: false, symbol: "building.2.fill", hue: 0.75),
    ]
  }
}

/// A square of a preview grid, labelled the way the library labels pictures.
private struct SampleTile: View {
  let sample: Sample
  let marked: Bool

  var body: some View {
    LinearGradient(
      colors: [
        Color(hue: sample.hue, saturation: 0.45, brightness: 0.95),
        Color(hue: sample.hue, saturation: 0.7, brightness: 0.7),
      ],
      startPoint: .topLeading,
      endPoint: .bottomTrailing
    )
    .aspectRatio(1, contentMode: .fit)
    .overlay {
      Image(systemName: sample.symbol)
        .font(.title2)
        .foregroundStyle(.white.opacity(0.85))
    }
    .overlay(alignment: .bottomLeading) {
      Text(verbatim: sample.size())
        .font(.caption2.weight(.semibold).monospacedDigit())
        .foregroundStyle(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .padding(4)
    }
    .overlay(alignment: .bottomTrailing) {
      if sample.video {
        Image(systemName: "video.fill")
          .font(.caption2)
          .foregroundStyle(.white)
          .padding(4)
      }
    }
    .overlay(alignment: .topTrailing) {
      if marked {
        Image(systemName: "checkmark.circle.fill")
          .font(.title3)
          .symbolRenderingMode(.palette)
          .foregroundStyle(.white, Color.accentColor)
          .padding(4)
          .transition(.scale.combined(with: .opacity))
      }
    }
    .overlay {
      if marked {
        Color.white.opacity(0.2)
      }
    }
  }
}

/// A grid of samples, three across, as a small library.
private struct SampleGrid: View {
  let samples: [Sample]
  let marked: Set<Int>

  var body: some View {
    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 3), count: 3), spacing: 3) {
      ForEach(samples) { sample in
        SampleTile(sample: sample, marked: marked.contains(sample.id))
          .transition(.scale(scale: 0.6).combined(with: .opacity))
      }
    }
    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    .frame(maxWidth: 300)
    .accessibilityHidden(true)
  }
}

/// Plays a preview step after step while it is on screen, unless motion is to be reduced.
private struct Rhythm: ViewModifier {
  let beat: Duration
  let tick: () -> Void
  @Environment(\.accessibilityReduceMotion) private var still

  func body(content: Content) -> some View {
    content.task {
      guard !still else {
        return
      }
      while !Task.isCancelled {
        try? await Task.sleep(for: beat)
        if Task.isCancelled {
          return
        }
        withAnimation(.snappy(duration: 0.6)) {
          tick()
        }
      }
    }
  }
}

/// The samples falling into order by size, then back by date.
private struct SortingPreview: View {
  @ViewState private var biggest = false

  var body: some View {
    VStack(spacing: 12) {
      Label(
        biggest ? String(localized: "Biggest first") : String(localized: "Newest first"),
        systemImage: biggest ? "arrow.down.circle" : "calendar"
      )
      .font(.subheadline.weight(.semibold))
      .padding(.horizontal, 14)
      .padding(.vertical, 8)
      .background(.regularMaterial, in: Capsule())
      .contentTransition(.opacity)
      SampleGrid(
        samples: biggest ? Samples().nine().sorted { $0.megabytes > $1.megabytes } : Samples().nine(),
        marked: []
      )
    }
    .modifier(Rhythm(beat: .seconds(2.2)) {
      biggest.toggle()
    })
  }
}

/// The samples narrowed to one kind, then another; the picker may be used too.
private struct FilteringPreview: View {
  @ViewState private var kind = Kind.all
  @ViewState private var touched = false

  var body: some View {
    VStack(spacing: 12) {
      Picker("Show", selection: Binding(get: { kind }, set: { now in
        touched = true
        withAnimation(.snappy) {
          kind = now
        }
      })) {
        ForEach([Kind.all, .photos, .videos], id: \.self) { each in
          Text(each.title).tag(each)
        }
      }
      .pickerStyle(.segmented)
      .frame(maxWidth: 300)
      SampleGrid(samples: Samples().nine().filter(matches), marked: [])
        .frame(minHeight: 300, alignment: .top)
    }
    .modifier(Rhythm(beat: .seconds(2)) {
      guard !touched else {
        return
      }
      kind = kind == .all ? .videos : kind == .videos ? .photos : .all
    })
  }

  private func matches(_ sample: Sample) -> Bool {
    switch kind {
    case .photos:
      return !sample.video
    case .videos:
      return sample.video
    default:
      return true
    }
  }
}

/// The biggest samples picked, sent to the cloud, and the space they took given back.
private struct MovingPreview: View {
  /// How far the move has got.
  private enum Moment: CaseIterable {
    case calm
    case picked
    case moved
  }

  @ViewState private var moment = Moment.calm
  private let biggest: Set<Int> = [1, 4, 6]

  var body: some View {
    VStack(spacing: 12) {
      HStack(spacing: 8) {
        Image(systemName: moment == .moved ? "checkmark.icloud.fill" : "icloud")
          .font(.title2)
          .foregroundStyle(moment == .moved ? Color.green : Color.accentColor)
          .symbolEffect(.bounce, value: moment == .moved)
        Text(caption)
          .font(.subheadline.weight(.semibold).monospacedDigit())
          .contentTransition(.opacity)
      }
      .frame(minHeight: 30)
      SampleGrid(
        samples: moment == .moved ? Samples().nine().filter { !biggest.contains($0.id) } : Samples().nine(),
        marked: moment == .picked ? biggest : []
      )
      .frame(minHeight: 300, alignment: .top)
      ActionBar {
        ActionButton("Delete", symbol: "trash", tint: .red) {}
        ActionButton("Copy", symbol: "doc.on.doc", tint: .primary) {}
        ActionButton("Move", symbol: "icloud.and.arrow.up.fill") {}
          .scaleEffect(moment == .picked ? 1.15 : 1)
      }
      .frame(maxWidth: 300)
      .padding(.vertical, 6)
      .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
      .opacity(moment == .picked ? 1 : 0.5)
      .allowsHitTesting(false)
      .accessibilityHidden(true)
    }
    .modifier(Rhythm(beat: .seconds(1.8)) {
      let all = Moment.allCases
      moment = all[(all.firstIndex(of: moment)! + 1) % all.count]
    })
  }

  private var caption: String {
    let freed = Samples().nine().filter { biggest.contains($0.id) }.reduce(0) { $0 + $1.megabytes }
    let size = Measurement(value: Double(freed), unit: UnitInformationStorage.megabytes)
      .formatted(.byteCount(style: .file))
    switch moment {
    case .calm:
      return String(localized: "On this iPhone")
    case .picked:
      return String(localized: "\(size) selected")
    case .moved:
      return String(localized: "\(size) freed")
    }
  }
}


/// A sample card swiped left to keep and right to kick, with both directions labelled.
private struct KeepOrKickPreview: View {
  @ViewState private var phase = 0
  private let sample = Samples().nine()[1]

  var body: some View {
    VStack(spacing: 20) {
      ZStack {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
          .fill(
            LinearGradient(
              colors: [
                Color(hue: sample.hue, saturation: 0.45, brightness: 0.95),
                Color(hue: sample.hue, saturation: 0.7, brightness: 0.7),
              ],
              startPoint: .topLeading,
              endPoint: .bottomTrailing
            )
          )
          .frame(width: 210, height: 270)
          .overlay {
            Image(systemName: sample.symbol)
              .font(.system(size: 54))
              .foregroundStyle(.white.opacity(0.9))
          }
          .overlay(alignment: .topLeading) {
            previewMark(title: "Keep", symbol: "heart.fill", color: .green, shown: phase == 1)
          }
          .overlay(alignment: .topTrailing) {
            previewMark(title: "Kick", symbol: "trash.fill", color: .red, shown: phase == 3)
          }
          .offset(x: phase == 1 ? -65 : phase == 3 ? 65 : 0)
          .rotationEffect(.degrees(phase == 1 ? -5 : phase == 3 ? 5 : 0))
      }
      .frame(width: 310, height: 290)
      HStack(spacing: 28) {
        Label("Keep", systemImage: "arrow.left")
          .foregroundStyle(.green)
        Label("Kick", systemImage: "arrow.right")
          .foregroundStyle(.red)
      }
      .font(.subheadline.weight(.semibold))
    }
    .accessibilityHidden(true)
    .modifier(Rhythm(beat: .seconds(1.3)) {
      phase = (phase + 1) % 4
    })
  }

  private func previewMark(title: LocalizedStringKey, symbol: String, color: Color, shown: Bool) -> some View {
    Label(title, systemImage: symbol)
      .font(.subheadline.weight(.bold))
      .foregroundStyle(.white)
      .padding(.horizontal, 10)
      .padding(.vertical, 7)
      .background(color, in: Capsule())
      .padding(10)
      .opacity(shown ? 1 : 0)
  }
}
