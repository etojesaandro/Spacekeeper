import Foundation

/// One photo or video of the library, as the ranking shows it.
public struct MediaItem: Sized, Identifiable, Sendable, Codable, Equatable {
  /// The library's identifier of the item; lists require a readable `id`.
  public let id: String
  public let name: String
  public let video: Bool
  public let seconds: Double
  public let created: Date
  private let modified: Date
  private let size: Int64
  private let local: Int64
  private let knownSize: Bool

  /// - Parameters:
  ///   - id: The library's identifier of the item.
  ///   - name: Its original filename.
  ///   - video: Whether it is a video rather than a photo.
  ///   - seconds: Its playing time, zero for a photo.
  ///   - created: When it was taken.
  ///   - modified: When the library last changed it.
  ///   - size: Bytes of everything stored for it, or zero when its full size is unknown.
  ///   - local: How many of those bytes sit on the device.
  ///   - sizeKnown: Whether the full size is known.
  public init(
    id: String,
    name: String,
    video: Bool,
    seconds: Double,
    created: Date,
    modified: Date,
    size: Int64,
    local: Int64,
    sizeKnown: Bool = true
  ) {
    self.id = id
    self.name = name
    self.video = video
    self.seconds = seconds
    self.created = created
    self.modified = modified
    self.size = size
    self.local = local
    self.knownSize = sizeKnown
  }

  public func bytes() -> Int64 {
    size
  }

  public func onDevice() -> Int64 {
    local
  }

  public func sizeKnown() -> Bool {
    knownSize
  }

  /// Whether what is known here still describes an item last changed at the given time.
  public func unchanged(since changed: Date) -> Bool {
    modified == changed
  }

  private enum CodingKeys: String, CodingKey {
    case id, name, video, seconds, created, modified, size, local, sizeKnown
  }

  public init(from decoder: any Decoder) throws {
    let values = try decoder.container(keyedBy: CodingKeys.self)
    id = try values.decode(String.self, forKey: .id)
    name = try values.decode(String.self, forKey: .name)
    video = try values.decode(Bool.self, forKey: .video)
    seconds = try values.decode(Double.self, forKey: .seconds)
    created = try values.decode(Date.self, forKey: .created)
    modified = try values.decode(Date.self, forKey: .modified)
    size = try values.decode(Int64.self, forKey: .size)
    local = try values.decode(Int64.self, forKey: .local)
    knownSize = try values.decodeIfPresent(Bool.self, forKey: .sizeKnown) ?? true
  }

  public func encode(to encoder: any Encoder) throws {
    var values = encoder.container(keyedBy: CodingKeys.self)
    try values.encode(id, forKey: .id)
    try values.encode(name, forKey: .name)
    try values.encode(video, forKey: .video)
    try values.encode(seconds, forKey: .seconds)
    try values.encode(created, forKey: .created)
    try values.encode(modified, forKey: .modified)
    try values.encode(size, forKey: .size)
    try values.encode(local, forKey: .local)
    try values.encode(knownSize, forKey: .sizeKnown)
  }
}
