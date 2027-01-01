import Foundation

/// The folder inside a cloud's own folder that new uploads go into.
///
/// Each iPhone gets a folder of its own, so two phones on one cloud account
/// do not mix their originals. An empty name puts uploads straight into the
/// cloud's own folder, as before.
public struct UploadFolder: Sendable, Equatable {
  /// The folder's name, without path separators; "" stands for the root itself.
  public let name: String

  public init(name: String) {
    self.name = Self.clean(name)
  }

  /// A folder name built from the iPhone's name and a short piece of its identifier.
  ///
  /// The tag keeps two phones that share a name from landing in the same folder.
  public static func suggested(deviceName: String, token: String) -> String {
    let base = clean(deviceName)
    let baseName = base.isEmpty ? "iPhone" : base
    let tag = String(
      token.uppercased().unicodeScalars.filter {
        $0.isASCII && (CharacterSet.alphanumerics.contains($0))
      }.prefix(4)
    )
    guard !tag.isEmpty else {
      return baseName
    }
    let room = max(1, 60 - tag.count - 1)
    let trimmed = String(baseName.prefix(room))
      .trimmingCharacters(in: CharacterSet(charactersIn: " .-_"))
    return "\(trimmed.isEmpty ? "iPhone" : trimmed)-\(tag)"
  }

  /// Puts a relative cloud path of a file below this folder.
  public func path(_ relative: String) -> String {
    name.isEmpty ? relative : "\(name)/\(relative)"
  }

  /// The paths a folder's files take below this folder.
  public func paths(_ relative: [String]) -> [String] {
    relative.map { path($0) }
  }

  /// A single folder name the cloud accepts, never "." or "..", at most 60 characters.
  public static func clean(_ raw: String) -> String {
    let bad = CharacterSet(charactersIn: "/\\:*?\"<>|")
      .union(.controlCharacters)
      .union(.newlines)
    let words = raw.components(separatedBy: bad).flatMap {
      $0.components(separatedBy: .whitespacesAndNewlines)
    }.filter { !$0.isEmpty }
    let edges = CharacterSet(charactersIn: ". ")
    let joined = words.joined(separator: " ").trimmingCharacters(in: edges)
    let short = String(joined.prefix(60)).trimmingCharacters(in: edges)
    return short == "." || short == ".." ? "" : short
  }
}
