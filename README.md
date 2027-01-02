# SpaceViper

(Repository and code name: `Spacekeeper`)

Free up space on your iPhone without losing a single photo.

SpaceViper lists every photo and video with its size, biggest first, and moves
the ones you choose to a place that keeps them: Yandex Disk, Google Drive, or
a computer over the cable. An original leaves the iPhone only after its copy
has been checked byte for byte, and iOS still asks before anything is deleted.

Project page, privacy policy and support:
[spacekeeper.tiotech.ma](https://spacekeeper.tiotech.ma/)

## What it does

- **Library** — a grid like Photos, with local file sizes on it; biggest first,
  or by date; by year and month. Items kept only in iCloud are not downloaded
  just to measure them and show an unknown size until their data is on the phone.
- **Keep or Kick** — review a year, month or the whole library full screen: swipe
  left to keep and right to mark for deletion, then confirm the whole choice once.
- **Move, Copy or Delete only** — uploads run in the background and survive
  leaving the app. By default each iPhone uploads into its own folder (named
  after the phone) with `YYYY/MM` folders inside, so several phones sharing one
  Yandex Disk or Google account do not mix their files. The subfolder can be
  renamed or turned off in the Clouds screen; files keep their capture dates.
- **Cloud** — browse what Yandex Disk or Google Drive keeps and restore
  originals, Live Photos included, back to Photos.
- **Backup to a computer** — over the cable to Windows, macOS or Linux, in the
  same year and month folders; running it again fetches only what is new.
- **Ten languages** — English, Russian, Ukrainian, German, Spanish, French,
  Italian, Portuguese (Brazil), Chinese (Simplified) and Japanese.

Nothing is sent anywhere but to the cloud or computer you choose. Google
access is limited to the files the app creates.

## Layout

| Path | What it is |
|---|---|
| `Sources/Spacekeeper` | The iOS app (SwiftUI, PhotoKit) |
| `Core` | Everything that does not need iOS: clouds, upload queue, backup, cable protocol; tested on Linux |
| `Core/Sources/SpacekeeperBackup` | `spacekeeper-backup`, the computer side of the cable backup |
| `Localization` | Translations and `strings.py`, which builds and checks them |

## Building

The app is developed without a Mac, with [xtool](https://github.com/xtool-org/xtool)
on Linux; it builds with Xcode as well.

```sh
cd Core && swift test          # the shared code's tests, on Linux or macOS
xtool dev run                  # build, sign and install on a plugged-in iPhone
```

The computer tool:

```sh
cd Core && swift build -c release --product spacekeeper-backup
Core/Scripts/pc-tool-builds.sh # Linux and both Mac builds; Windows builds on GitHub Actions
```

On the iPhone open the Backup tab, then on the computer run `spacekeeper-backup`
(optionally followed by a folder) and type the code the phone shows. It needs
Apple's cable service: built into macOS, part of Apple Devices or iTunes on
Windows, the `usbmuxd` package on Linux.

App Store builds are made with Xcode on a Mac: see [RELEASING.md](RELEASING.md).

## Translations

English text is the key. After changing a text in the code, add it to every
file in `Localization/translations/` and run:

```sh
python3 -I Localization/strings.py build
```

It refuses to write anything while a language lacks a text or a translation's
placeholders differ from the code's.

## Licence

[MIT](LICENSE). The name and icon of the published app are not covered by the
licence; please give a fork of your own a name of its own.
