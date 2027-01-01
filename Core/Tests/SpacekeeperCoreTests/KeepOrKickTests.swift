import Foundation
import SpacekeeperCore
import Testing

@Suite("Keep or Kick")
struct KeepOrKickTests {
  private func item(_ id: String) -> MediaItem {
    MediaItem(
      id: id,
      name: "\(id).JPG",
      video: false,
      seconds: 0,
      created: .distantPast,
      modified: .distantPast,
      size: 10,
      local: 10
    )
  }

  @Test("shows items in order and collects only kicks")
  func decides() {
    var session = KeepOrKick(items: [item("a"), item("b"), item("c")])
    #expect(session.current?.id == "a")
    #expect(!session.finished)

    session.decide(.keep)
    #expect(session.current?.id == "b")
    session.decide(.kick)
    #expect(session.current?.id == "c")
    session.decide(.kick)

    #expect(session.current == nil)
    #expect(session.finished)
    #expect(session.kicked.map { $0.id } == ["b", "c"])
  }

  @Test("undo shows the last item again and takes back its decision")
  func undoes() {
    var session = KeepOrKick(items: [item("a"), item("b")])
    session.decide(.kick)
    session.decide(.keep)

    session.undo()
    #expect(session.current?.id == "b")
    #expect(session.decisions == [.kick])
    #expect(!session.finished)

    session.decide(.kick)
    #expect(session.kicked.map { $0.id } == ["a", "b"])
  }

  @Test("refuses deletion during staging or while a kicked item is queued")
  func uploadSafety() {
    var session = KeepOrKick(items: [item("kept"), item("kicked")])
    session.decide(.keep)
    session.decide(.kick)

    #expect(session.canDelete(uploads: [], preparing: false))
    #expect(!session.canDelete(uploads: [], preparing: true))
    #expect(!session.canDelete(uploads: ["kicked"], preparing: false))
    #expect(session.canDelete(uploads: ["kept"], preparing: false))
  }

  @Test("does nothing after the end or when there is nothing to undo")
  func bounds() {
    var empty = KeepOrKick(items: [])
    #expect(empty.finished)
    empty.decide(.kick)
    empty.undo()
    #expect(empty.decisions.isEmpty)

    var session = KeepOrKick(items: [item("a")])
    session.decide(.keep)
    session.decide(.kick)
    #expect(session.decisions == [.keep])
  }
}
