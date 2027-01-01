---
title: Spacekeeper
---

# Spacekeeper

<img src="https://spacekeeper.tiotech.ma/spacekeeper-icon.png" alt="Spacekeeper app icon" width="96" height="96">

**Spacekeeper — free up space on your iPhone without losing a single photo.**

Spacekeeper is an iPhone utility that helps you move photos and videos out of
iPhone storage into storage you own: Yandex Disk, Google Drive, or your own
computer over a cable. It lists local file sizes so you can find the items
that take the most space. A moved original leaves the iPhone only after its
cloud copy has been verified by size and MD5 checksum, and iOS asks you to
confirm every deletion.

- **See what takes the room** — local file sizes, biggest first, with sorting
  and filters by photo, video, and iCloud-only items. Items kept only in iCloud
  are not downloaded just to measure them.
- **Move, Copy or Delete only** — background uploads into `YYYY/MM` folders,
  with capture dates. By default each iPhone gets its own subfolder named after
  the phone, so several iPhones on one Yandex Disk or Google account keep their
  files separate. Cable backup to a computer works without internet or cloud storage.
- **Bring them back** — browse what Spacekeeper keeps in your cloud and restore
  originals to Photos, including Live Photos.
- **Keep or Kick** — review photos one by one and delete chosen items through
  Apple's confirmation dialog and Recently Deleted.

## How Spacekeeper works, step by step

1. Open the app and allow access to Photos. Spacekeeper lists your photos and
   videos with their sizes so you can choose what to offload.
2. Connect your own Yandex Disk or Google Drive account (or connect a computer
   with a cable). Spacekeeper uploads only the items you select.
3. Spacekeeper checks that the cloud copy has the exact size and MD5 checksum of
   the original. Only after that check can you move originals off the iPhone,
   and iOS always asks you to confirm before anything is deleted. Nothing you
   upload can be shared with anyone else without you doing so yourself.


## Google APIs and content safety

Spacekeeper uses Google APIs only to connect to Google Drive and transfer the
photos and videos you select to your own Google Drive folder. Spacekeeper does
not generate or alter images or videos of people, does not create AI content,
and does not use Google APIs for AI NCII (AI-generated non-consensual intimate
imagery) or any other unlawful or non-consensual content. Misuse of the app for
such content is strictly prohibited under our [Terms of Service](https://spacekeeper.tiotech.ma/terms/).

## Google Drive connection

Google Drive is optional and works only after you connect your own Google
account. Spacekeeper requests only the non-sensitive `drive.file` permission.
It uses that permission to create Spacekeeper folders in your Drive, upload the
photos and videos you select, list the files it created so you can view them,
and download files you choose to restore. It does not read or manage the rest
of your Drive. Files go directly between your iPhone and Google; the developer
does not receive them.

[Privacy policy](https://spacekeeper.tiotech.ma/privacy/) ·
[Terms of Service](https://spacekeeper.tiotech.ma/terms/) ·
[Support](https://spacekeeper.tiotech.ma/support/) ·
[Source code](https://github.com/etojesaandro/Spacekeeper) (MIT licence)
