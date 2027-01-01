import Foundation

/// A stretch of time library items are picked by.
public enum Period: Hashable, Sendable {
  /// All of time.
  case always

  /// One calendar year.
  case year(Int)

  /// One month of a year, counted from one.
  case month(Int, Int)

  /// Whether the moment falls into the period, as the calendar counts.
  public func holds(_ moment: Date, in calendar: Calendar) -> Bool {
    switch self {
    case .always:
      return true
    case .year(let year):
      return calendar.component(.year, from: moment) == year
    case .month(let year, let month):
      let parts = calendar.dateComponents([.year, .month], from: moment)
      return parts.year == year && parts.month == month
    }
  }
}

/// The order library items are listed in.
public enum Order: Hashable, Sendable, CaseIterable {
  case biggest
  case smallest
  case newest
  case oldest

  /// The items in this order; equal ones keep their places.
  public func sorted(_ items: [MediaItem]) -> [MediaItem] {
    switch self {
    case .biggest:
      return items.sorted { lhs, rhs in
        (lhs.sizeKnown(), rhs.sizeKnown()) == (true, false) || (
          (lhs.sizeKnown() == rhs.sizeKnown()) && lhs.bytes() > rhs.bytes()
        )
      }
    case .smallest:
      return items.sorted { lhs, rhs in
        (lhs.sizeKnown(), rhs.sizeKnown()) == (true, false) || (
          (lhs.sizeKnown() == rhs.sizeKnown()) && lhs.bytes() < rhs.bytes()
        )
      }
    case .newest:
      return items.sorted { $0.created > $1.created }
    case .oldest:
      return items.sorted { $0.created < $1.created }
    }
  }
}

/// The years and months library items come from, with how much each holds.
public struct Almanac: Sendable {
  private let items: [MediaItem]
  private let calendar: Calendar

  /// - Parameters:
  ///   - items: The library items.
  ///   - calendar: The calendar that says which year and month a moment belongs to.
  public init(_ items: [MediaItem], calendar: Calendar) {
    self.items = items
    self.calendar = calendar
  }

  /// Every year that has items, latest first, each followed by its months, latest first.
  public func spans() -> [Span] {
    var months: [Period: (count: Int, bytes: Int64, sizeKnown: Bool)] = [:]
    for item in items {
      let parts = calendar.dateComponents([.year, .month], from: item.created)
      let month = Period.month(parts.year ?? 0, parts.month ?? 0)
      let before = months[month] ?? (0, 0, true)
      months[month] = (
        before.count + 1,
        before.bytes + item.bytes(),
        before.sizeKnown && item.sizeKnown()
      )
    }
    var years: [Int: [Span]] = [:]
    for (period, sum) in months {
      if case .month(let year, _) = period {
        years[year, default: []].append(
          Span(period: period, count: sum.count, bytes: sum.bytes, sizeKnown: sum.sizeKnown)
        )
      }
    }
    return years.keys.sorted(by: >).flatMap { year -> [Span] in
      let within = (years[year] ?? []).sorted { $0.rank() > $1.rank() }
      return [
        Span(
          period: .year(year),
          count: within.reduce(0) { $0 + $1.count },
          bytes: within.reduce(0) { $0 + $1.bytes },
          sizeKnown: within.allSatisfy { $0.sizeKnown }
        )
      ] + within
    }
  }

  /// The items of a period, in an order.
  public func items(of period: Period, by order: Order) -> [MediaItem] {
    order.sorted(items.filter { period.holds($0.created, in: calendar) })
  }
}

/// A year or a month together with how many items it has and how much they weigh.
public struct Span: Sendable, Equatable, Identifiable {
  public let period: Period
  public let count: Int
  public let bytes: Int64
  /// Whether every item's full size is known.
  public let sizeKnown: Bool

  /// - Parameters:
  ///   - period: The year or month.
  ///   - count: How many items it has.
  ///   - bytes: How much they weigh together.
  ///   - sizeKnown: Whether every item's full size is known.
  public init(period: Period, count: Int, bytes: Int64, sizeKnown: Bool = true) {
    self.period = period
    self.count = count
    self.bytes = bytes
    self.sizeKnown = sizeKnown
  }

  /// Menus require a readable `id`.
  public var id: Period {
    period
  }

  /// Where the span comes within its year: later months first.
  func rank() -> Int {
    if case .month(_, let month) = period {
      return month
    }
    return 0
  }
}
