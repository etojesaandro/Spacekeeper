import SpacekeeperCore
import SwiftUI

/// Library items reviewed one at a time: swipe left to keep, right to mark for deletion.
struct KeepOrKickView: View {
  private let title: String
  private let uploads: Uploads
  private let finish: ([MediaItem]) -> Bool
  @ViewState private var session: KeepOrKick
  @ViewState private var drag: CGFloat = 0
  @ViewState private var reviewing = false
  @ViewState private var leaving = false
  @Environment(\.dismiss) private var dismiss
  @Environment(\.accessibilityReduceMotion) private var still

  init(items: [MediaItem], title: String, uploads: Uploads, finish: @escaping ([MediaItem]) -> Bool) {
    _session = ViewState(initialValue: KeepOrKick(items: items))
    self.title = title
    self.uploads = uploads
    self.finish = finish
  }

  var body: some View {
    ZStack {
      Color.black.ignoresSafeArea()
      if reviewing || session.finished {
        summary
          .transition(.opacity)
      } else if let item = session.current {
        card(item)
          .id(item.id)
          .transition(.opacity.combined(with: .scale(scale: 0.96)))
      }
    }
    .safeAreaInset(edge: .top) {
      top
    }
    .safeAreaInset(edge: .bottom) {
      if !reviewing, !session.finished {
        actions
      }
    }
    .confirmationDialog(
      "Leave Keep or Kick?",
      isPresented: $leaving,
      titleVisibility: .visible
    ) {
      Button("Review choices") {
        reviewing = true
      }
      Button("Discard choices") {
        dismiss()
      }
      Button("Cancel", role: .cancel) {}
    } message: {
      Text("Nothing has been deleted yet. Review the items marked for deletion or discard these choices.")
    }
    .onAppear {
      Loudspeaker().open()
    }
    .onDisappear {
      Loudspeaker().close()
    }
  }

  private var top: some View {
    HStack(spacing: 12) {
      Button {
        close()
      } label: {
        Image(systemName: "xmark")
          .font(.body.weight(.semibold))
          .frame(width: 44, height: 44)
      }
      .accessibilityLabel("Close")
      Spacer(minLength: 0)
      VStack(spacing: 2) {
        Text(reviewing || session.finished ? String(localized: "Keep or Kick") : title)
          .font(.subheadline.weight(.semibold))
        Text("\(session.decisions.count.formatted()) of \(session.items.count.formatted())")
          .font(.caption.monospacedDigit())
          .foregroundStyle(.secondary)
      }
      .lineLimit(1)
      Spacer(minLength: 0)
      Button {
        withMotion {
          session.undo()
          reviewing = false
          drag = 0
        }
      } label: {
        Image(systemName: "arrow.uturn.backward")
          .font(.body.weight(.semibold))
          .frame(width: 44, height: 44)
      }
      .accessibilityLabel("Undo")
      .disabled(session.decisions.isEmpty)
    }
    .padding(.horizontal, 6)
    .background(.bar)
  }

  private func card(_ item: MediaItem) -> some View {
    LibraryPage(item: item, shown: true)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Color.black)
      .overlay(alignment: .topLeading) {
        DecisionMark(title: "Keep", symbol: "heart.fill", color: .green, shown: drag < -24)
          .padding(24)
      }
      .overlay(alignment: .topTrailing) {
        DecisionMark(title: "Kick", symbol: "trash.fill", color: .red, shown: drag > 24)
          .padding(24)
      }
      .offset(x: drag)
      .rotationEffect(.degrees(Double(drag / 35)))
      .gesture(swipe)
  }

  private var swipe: some Gesture {
    DragGesture(minimumDistance: 12)
      .onChanged { value in
        guard abs(value.translation.width) > abs(value.translation.height) else {
          return
        }
        drag = value.translation.width
      }
      .onEnded { value in
        let width = value.translation.width
        let predicted = value.predictedEndTranslation.width
        guard abs(width) > abs(value.translation.height) else {
          withMotion {
            drag = 0
          }
          return
        }
        if width > 90 || predicted > 180 {
          decide(.kick)
        } else if width < -90 || predicted < -180 {
          decide(.keep)
        } else {
          withMotion {
            drag = 0
          }
        }
      }
  }

  private var actions: some View {
    HStack(spacing: 20) {
      DecisionButton(title: "Keep", symbol: "heart.fill", color: .green) {
        decide(.keep)
      }
      DecisionButton(title: "Kick", symbol: "trash.fill", color: .red) {
        decide(.kick)
      }
    }
    .padding(.horizontal, 32)
    .padding(.top, 12)
    .padding(.bottom, 8)
    .frame(maxWidth: .infinity)
    .background(.bar)
  }

  private var summary: some View {
    ScrollView {
      VStack(spacing: 22) {
        Image(systemName: session.kicked.isEmpty ? "checkmark.circle.fill" : "trash.circle.fill")
          .font(.system(size: 64, weight: .light))
          .foregroundStyle(session.kicked.isEmpty ? Color.green : Color.red)
          .padding(.top, 32)
        Text(session.finished ? "All reviewed" : "Finish Keep or Kick?")
          .font(.largeTitle.weight(.bold))
          .multilineTextAlignment(.center)
        Text("\(session.decisions.count.formatted()) of \(session.items.count.formatted()) reviewed")
          .foregroundStyle(.secondary)
        if session.kicked.isEmpty {
          Text("Nothing is marked for deletion. Everything stays on this iPhone.")
            .multilineTextAlignment(.center)
            .foregroundStyle(.secondary)
        } else {
          VStack(spacing: 10) {
            Label(
              String(localized: "\(session.kicked.count) selected"),
              systemImage: "trash.fill"
            )
            .font(.title3.weight(.semibold))
            .foregroundStyle(.red)
            Text(
              String(
                localized: "About \(freed) can be freed. No copy is made; items go to Recently Deleted and iOS asks for confirmation."
              )
            )
            .multilineTextAlignment(.center)
            .foregroundStyle(.secondary)
          }
          if !deletable {
            Text("Some marked items are being prepared or uploaded. Wait for that work to finish before deleting them.")
              .font(.footnote)
              .foregroundStyle(.orange)
              .multilineTextAlignment(.center)
          }
          Button(String(localized: "Delete \(session.kicked.count) items from iPhone · free \(freed)"), role: .destructive) {
            if finish(session.kicked) {
              dismiss()
            }
          }
          .buttonStyle(.borderedProminent)
          .tint(.red)
          .controlSize(.large)
          .multilineTextAlignment(.center)
          .disabled(!deletable)
        }
        if !session.finished {
          Button("Continue reviewing") {
            reviewing = false
          }
          .buttonStyle(.bordered)
          .controlSize(.large)
        } else if session.kicked.isEmpty {
          Button("Done") {
            dismiss()
          }
          .buttonStyle(.borderedProminent)
          .controlSize(.large)
        }
      }
      .frame(maxWidth: 480)
      .padding(24)
      .frame(maxWidth: .infinity)
    }
    .background(Color(.systemBackground))
    .scrollBounceBehavior(.basedOnSize)
  }

  private var freed: String {
    session.kicked.reduce(0) { $0 + $1.onDevice() }.formatted(.byteCount(style: .file))
  }

  /// Rechecked while the summary is open, not only when the session begins.
  private var deletable: Bool {
    let queued = Set(uploads.queue.map { $0.id })
    if case .working = uploads.stage {
      return session.canDelete(uploads: queued, preparing: true)
    }
    return session.canDelete(uploads: queued, preparing: false)
  }

  private func decide(_ decision: KeepOrKick.Decision) {
    withMotion {
      session.decide(decision)
      drag = 0
    }
  }

  private func close() {
    if session.kicked.isEmpty {
      dismiss()
    } else {
      leaving = true
    }
  }

  private func withMotion(_ change: @escaping () -> Void) {
    if still {
      change()
    } else {
      withAnimation(.snappy(duration: 0.25), change)
    }
  }
}

/// The decision shown over a card while it is being dragged.
private struct DecisionMark: View {
  let title: LocalizedStringKey
  let symbol: String
  let color: Color
  let shown: Bool

  var body: some View {
    Label(title, systemImage: symbol)
      .font(.title3.weight(.bold))
      .foregroundStyle(.white)
      .padding(.horizontal, 14)
      .padding(.vertical, 10)
      .background(color, in: Capsule())
      .opacity(shown ? 1 : 0)
  }
}

/// A button alternative to a swipe, including for VoiceOver.
private struct DecisionButton: View {
  let title: LocalizedStringKey
  let symbol: String
  let color: Color
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      Label(title, systemImage: symbol)
        .font(.headline)
        .frame(maxWidth: .infinity, minHeight: 44)
    }
    .buttonStyle(.bordered)
    .tint(color)
  }
}
