import Foundation
import SpacekeeperCore
import Photos

/// The photo library of this device, read through PhotoKit.
struct DevicePhotos: Sendable {
  /// Asks the user for access; true when the library can be read.
  func opened() async -> Bool {
    let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
    return status == .authorized || status == .limited
  }

  /// Reads every photo and video together with its local size.
  ///
  /// Items already known and unchanged since the last reading keep their
  /// measurements. Resources that are only in iCloud are not downloaded here.
  func items(
    known: [String: MediaItem],
    progress: @escaping @Sendable (Int, Int) -> Void
  ) async -> [MediaItem] {
    await Task.detached(priority: .userInitiated) {
      let assets = PHAsset.fetchAssets(with: PHFetchOptions())
      var items: [MediaItem] = []
      items.reserveCapacity(assets.count)
      for index in 0..<assets.count {
        items.append(await item(of: assets.object(at: index), known: known))
        if index % 100 == 0 {
          progress(index, assets.count)
        }
      }
      return items
    }.value
  }

  private func item(of asset: PHAsset, known: [String: MediaItem]) async -> MediaItem {
    if let before = known[asset.localIdentifier],
      before.sizeKnown(),
      before.unchanged(since: asset.modificationDate ?? .distantPast)
    {
      return before
    }
    let resources = PHAssetResource.assetResources(for: asset)
    var local: Int64 = 0
    var sizeKnown = true
    for resource in resources {
      if let bytes = await ResourceSize.bytes(of: resource, network: false) {
        local += bytes
      } else {
        sizeKnown = false
      }
    }
    return MediaItem(
      id: asset.localIdentifier,
      name: resources.first?.originalFilename ?? asset.localIdentifier,
      video: asset.mediaType == .video,
      seconds: asset.duration,
      created: asset.creationDate ?? .distantPast,
      modified: asset.modificationDate ?? .distantPast,
      size: sizeKnown ? local : 0,
      local: local,
      sizeKnown: sizeKnown
    )
  }
}

/// Measures resource bytes through PhotoKit's public streaming interface.
enum ResourceSize {
  static func bytes(of resource: PHAssetResource, network: Bool) async -> Int64? {
    let options = PHAssetResourceRequestOptions()
    options.isNetworkAccessAllowed = network
    let counter = ResourceDataCounter()
    return await withCheckedContinuation { continuation in
      PHAssetResourceManager.default().requestData(
        for: resource,
        options: options,
        dataReceivedHandler: { data in counter.add(data.count) },
        completionHandler: { error in
          continuation.resume(returning: error == nil ? counter.value() : nil)
        }
      )
    }
  }
}

private final class ResourceDataCounter: @unchecked Sendable {
  private let lock = NSLock()
  private var total = 0

  func add(_ bytes: Int) {
    lock.lock()
    total += bytes
    lock.unlock()
  }

  func value() -> Int64 {
    lock.lock()
    defer { lock.unlock() }
    return Int64(total)
  }
}
