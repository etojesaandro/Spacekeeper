import Foundation
import SpacekeeperCore
import UIKit

/// Remembers which folder below the cloud's own folder this iPhone's uploads go into.
enum UploadFolderSetting {
  static func enabled(in defaults: UserDefaults = .standard) -> Bool {
    defaults.object(forKey: "Spacekeeper.folderPerDevice") as? Bool ?? true
  }

  static func setEnabled(_ value: Bool, in defaults: UserDefaults = .standard) {
    defaults.set(value, forKey: "Spacekeeper.folderPerDevice")
  }

  /// The folder's name, made once from the iPhone's name and kept after that.
  @MainActor
  static func name(in defaults: UserDefaults = .standard) -> String {
    if let stored = defaults.string(forKey: "Spacekeeper.uploadFolderName") {
      let cleaned = UploadFolder(name: stored).name
      if !cleaned.isEmpty {
        return cleaned
      }
    }
    let fresh = UploadFolder.suggested(
      deviceName: UIDevice.current.name,
      token: UIDevice.current.identifierForVendor?.uuidString ?? ""
    )
    defaults.set(fresh, forKey: "Spacekeeper.uploadFolderName")
    return fresh
  }

  static func setName(_ raw: String, in defaults: UserDefaults = .standard) {
    let cleaned = UploadFolder(name: raw).name
    if !cleaned.isEmpty {
      defaults.set(cleaned, forKey: "Spacekeeper.uploadFolderName")
    }
  }

  /// Folder below the cloud's own folder for new uploads; "" for the top folder.
  /// Reads only what is stored, so it is safe to ask off the main thread.
  static func folder(in defaults: UserDefaults = .standard) -> String {
    guard enabled(in: defaults),
      let stored = defaults.string(forKey: "Spacekeeper.uploadFolderName")
    else {
      return ""
    }
    return UploadFolder(name: stored).name
  }
}
