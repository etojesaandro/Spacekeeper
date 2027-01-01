import Foundation
import SpacekeeperCore
import Testing

@Suite("Upload folder of one iPhone")
struct UploadFolderTests {
  private let moscow = TimeZone(identifier: "Europe/Moscow")!

  @Test("suggests a folder from the device name and a short identifier tag")
  func suggested() {
    #expect(
      UploadFolder.suggested(deviceName: "iPhone Sasha", token: "3f9a8b12-1111")
        == "iPhone Sasha-3F9A"
    )
    #expect(
      UploadFolder.suggested(deviceName: "Айфон Мамы", token: "ab12cd34") == "Айфон Мамы-AB12"
    )
  }

  @Test("gives two phones with the same name different folders")
  func distinctPhones() {
    let first = UploadFolder.suggested(deviceName: "iPhone", token: "aaaa1111")
    let second = UploadFolder.suggested(deviceName: "iPhone", token: "bbbb2222")

    #expect(first != second)
  }

  @Test("falls back to a plain iPhone folder when the device name has nothing usable")
  func fallback() {
    #expect(UploadFolder.suggested(deviceName: "///...", token: "12ab") == "iPhone-12AB")
    #expect(UploadFolder.suggested(deviceName: "iPhone", token: "") == "iPhone")
  }

  @Test("cleans characters that clouds refuse and cannot be a path or a dot folder")
  func clean() {
    #expect(UploadFolder(name: "  My Phone: 2/A*B?  ").name == "My Phone 2 A B")
    #expect(UploadFolder(name: "../other\\phone").name == "other phone")
    #expect(UploadFolder(name: "..").name.isEmpty)
    #expect(UploadFolder(name: " . ").name.isEmpty)
    #expect(UploadFolder(name: "Line\nBreak").name == "Line Break")
    #expect(UploadFolder(name: String(repeating: "А", count: 80)).name.count == 60)
  }

  @Test("keeps a suggested name within 60 characters")
  func suggestedLength() {
    let name = UploadFolder.suggested(deviceName: String(repeating: "Б", count: 90), token: "abcd")

    #expect(name.count == 60)
    #expect(name.hasSuffix("-ABCD"))
  }

  @Test("prefixes placement paths for one phone and leaves root mode unchanged")
  func paths() throws {
    let taken = Date(timeIntervalSince1970: 1_741_600_072)
    let placement = Placement(taken: taken, id: "B504FF1B", zone: moscow)
    let relative = placement.paths(for: ["IMG_1.HEIC", "IMG_1.MOV"])

    let first = UploadFolder(name: "Phone One").paths(relative)
    let second = UploadFolder(name: "Phone Two").paths(relative)
    let root = UploadFolder(name: " ").paths(relative)

    #expect(
      first == [
        "Phone One/2025/03/2025-03-10_12-47-52_B504FF1B_IMG_1.HEIC",
        "Phone One/2025/03/2025-03-10_12-47-52_B504FF1B_IMG_1.MOV",
      ]
    )
    #expect(Set(first).isDisjoint(with: second))
    #expect(root == relative)
    #expect(UploadFolder(name: "").path("undated/a.jpg") == "undated/a.jpg")
  }
}
