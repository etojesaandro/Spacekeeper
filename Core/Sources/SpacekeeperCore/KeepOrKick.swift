import Foundation

/// A pass through library items, keeping each one or marking it for deletion.
public struct KeepOrKick: Sendable, Equatable {
  /// What the user decided to do with one item.
  public enum Decision: Sendable, Equatable {
    case keep
    case kick
  }

  /// The items to decide about, in the order they are shown.
  public let items: [MediaItem]
  /// Decisions made so far, in the same order as the items.
  public private(set) var decisions: [Decision] = []

  public init(items: [MediaItem]) {
    self.items = items
  }

  /// The item awaiting a decision, or nothing once every item has one.
  public var current: MediaItem? {
    decisions.count < items.count ? items[decisions.count] : nil
  }

  /// Whether every item has a decision.
  public var finished: Bool {
    decisions.count == items.count
  }

  /// The items marked for deletion, in their original order.
  public var kicked: [MediaItem] {
    zip(items, decisions).compactMap { item, decision in
      decision == .kick ? item : nil
    }
  }

  /// Whether none of the kicked items is being prepared for upload or already queued.
  public func canDelete(uploads: Set<String>, preparing: Bool) -> Bool {
    !preparing && !kicked.contains { uploads.contains($0.id) }
  }

  /// Records a decision and advances; nothing changes after the last item.
  public mutating func decide(_ decision: Decision) {
    guard !finished else {
      return
    }
    decisions.append(decision)
  }

  /// Takes back the last decision and shows its item again.
  public mutating func undo() {
    if !decisions.isEmpty {
      decisions.removeLast()
    }
  }
}
