---
title: Privacy policy
permalink: /privacy/
---

# Spacekeeper privacy policy

*Last updated: 2 January 2027*

Spacekeeper is an iPhone utility for keeping photos and videos on the user's
own storage. The developer, etojesaandro, has no servers that receive photos,
videos, Google Drive files, or Yandex Disk files. The developer does not collect
this content: files go directly from the iPhone to the destination the user
chooses.

## Data Spacekeeper processes and why

- **Photos, videos, and library metadata.** With the user's permission,
  Spacekeeper reads the iPhone photo library through PhotoKit. It processes
  local file sizes, filenames, item types, dates, and photo-library item
  identifiers to display the library, sort it, and prepare the items the user
  selects. Local items are measured without downloading iCloud-only originals.
  When the user explicitly uploads an item that is only in iCloud, PhotoKit
  downloads it to the iPhone for that upload. MD5 checksums are calculated on
  the device to check that a cloud copy matches.
- **Cloud file metadata and previews.** When the user opens Cloud, Spacekeeper
  reads the listing of its folder in the selected cloud. Depending on the
  provider, this includes file and folder names, provider file identifiers,
  sizes, checksums, dates, and preview or thumbnail links. Spacekeeper uses
  these to display folders and previews, to check uploaded copies, and to
  restore files the user selects.
- **OAuth credentials.** Yandex access tokens and the Google refresh token are
  stored in the iOS Keychain on the device (`ThisDeviceOnly`). Tokens are sent
  only to their own provider or to Google/Yandex token endpoints as needed for
  authentication. A token is never sent to the developer.

## Google Drive data

Spacekeeper requests only the Google OAuth scope `drive.file`. It uses this
access only when the user connects Google Drive and chooses to copy or move
photos or videos to it, browse the Spacekeeper folders it created, or restore
files from them. It creates and uploads files and folders in the user's Drive,
reads metadata and previews for the files it keeps, and downloads files when
the user taps Restore. It does not ask for access to all of the user's Drive.

File content is transferred directly between the iPhone and Google. The
developer does not receive a copy, cannot read the files in the user's account,
and does not use Google user data for advertising, profiling, analytics, or
selling data. Human reviewers working for the developer do not read or inspect
Google user data. Spacekeeper does not use Google user data to train machine
learning models and does not generate AI content.

The use of information received from Google APIs will adhere to the
[Google API Services User Data Policy](https://developers.google.com/terms/api-services-user-data-policy),
including the Limited Use requirements.

## Storage, sharing, and retention on the device

- **Uploads and downloads.** Files prepared for upload are stored temporarily
  in the app's private application-support folder and deleted after the cloud
  copy is verified or the transfer is cancelled. Downloaded files used for
  restore pass through a temporary folder and are removed after use. Upload
  state is stored in a local manifest so interrupted transfers can resume.
- **Library cache.** A local cache stores item identifiers, names, sizes, and
  dates so the next library reading is faster. It stays in the app's private
  storage on the iPhone. Removing the app removes this cache and other files in
  its app container.
- **OAuth tokens.** Tokens stay in the Keychain and are not included in the
  developer's infrastructure because there is no developer server. Use
  **Sign out** to remove local credentials. For Google, signing out also asks
  Google to revoke the refresh token. Uninstalling alone may not remove
  Keychain entries, so signing out is the recommended way to remove access.
- **In the clouds.** Files uploaded to Yandex Disk or Google Drive stay in the
  user's own cloud account until the user deletes them there. Their respective
  providers' privacy policies apply to that storage.

Apart from the user-selected cloud providers and the user's own computer
during cable backup, Spacekeeper does not share user content or personal data
with third parties. It contains no advertising, analytics, or crash-reporting
SDKs and does not track users.

## Data retention and deletion requests at a glance

| Data type | Where it is stored | How long it is kept |
|---|---|---|
| Google OAuth refresh token | iOS Keychain on this iPhone only | Until you tap **Sign out** in Spacekeeper or revoke access in Google Account settings |
| Yandex access token | iOS Keychain on this iPhone only | Until you tap **Sign out** in Spacekeeper or until it expires / is revoked in Yandex ID |
| Photos and videos you upload | Your own Google Drive or Yandex Disk account | Until you delete them in that cloud service |
| Temporary staged upload files | Private folder of Spacekeeper on the iPhone | Deleted immediately after the cloud copy is verified, or when you cancel |
| Library metadata cache (names, sizes, dates) | Private cache folder of Spacekeeper on the iPhone | Until you uninstall the app or iOS purges app caches |

The developer holds no user accounts, no database of users and no server-side
copies of your files, so there is no developer-side user database to delete.
To revoke access to your Google data on Google's side at any time, visit
[Google Account connections](https://myaccount.google.com/connections) and
remove Spacekeeper. For any privacy or deletion request, write to
**ioffload1204@gmail.com**; we respond and confirm completion within 30 days.

## Deletion, verification, and control

Before Spacekeeper treats a move as safe, it compares the cloud-reported size
and MD5 checksum with the files prepared on the device. Originals are removed
from the iPhone only after every required part has been verified and only
after iOS shows its own confirmation dialog. Deleted originals remain in
**Recently Deleted**, where Apple controls their final deletion and the return
of storage space.

The user can disconnect at any time:
- in Spacekeeper, open **Clouds** (the account button at the top) and choose
  **Sign out** for the provider;
- for Google, also review or revoke access in
  [Google Account connections](https://myaccount.google.com/connections);
- for Yandex, review and revoke access in the user's Yandex ID data-access
  settings. Yandex tokens also expire according to the permissions granted.

## Backup to a computer

Cable backup works only while the Backup screen is open and only for a computer
that presents the code shown on that screen. The computer receives copies over
Apple's cable connection, and backup files are written to the folder chosen on
the computer. Nothing is exposed as a network service on other networks.

## What the developer does not do

- No developer account or registration is required.
- No analytics, advertising, tracking, or third-party crash reporting.
- No selling, renting, or sharing user content with data brokers.
- No use of photos or Google data to train AI models or generate intimate or
  other AI imagery (AI NCII).

If these practices ever change, this policy will be updated before the change
and the App Store privacy information will be updated to match.

## Children

Spacekeeper is not directed at children and the developer does not knowingly
collect personal information from anyone.

## Contact

Privacy questions and deletion or access requests can be sent to
**ioffload1204@gmail.com** (we respond within 30 days), or posted at
[github.com/etojesaandro/Spacekeeper/issues](https://github.com/etojesaandro/Spacekeeper/issues).

[Home](https://spacekeeper.tiotech.ma/) · [Terms of Service](https://spacekeeper.tiotech.ma/terms/) · [Support](https://spacekeeper.tiotech.ma/support/)
