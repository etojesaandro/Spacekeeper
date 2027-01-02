# Releasing SpaceViper

The app's public name is **SpaceViper** and its Bundle ID is
`ma.tiotech.spaceviper`. The repository, Xcode project and Swift package keep
the code name `Spacekeeper` (the generated app target is `Spacekeeper-App`;
all of these internal names are invisible to users and Apple). On Google
Drive the app uses a folder named `SpaceViper` and automatically renames an
earlier `Spacekeeper` folder on first Drive access (browsing or upload).

SpaceViper is developed on Linux with xtool. Release builds are cut from a
release branch created off `main` (currently `release/1.0.0` for version
`1.0.0`). There are two ways to make a signed App Store build:

- **GitHub Actions (no Mac needed)**: a `macos-26` runner with Xcode 26 builds
  on every push to `main` and `release/**` (`iOS build check`, unsigned), and
  uploads to TestFlight on demand (`TestFlight upload`, see section 8).
- **A Mac with Xcode 26+**: steps 1–10 below.

**Use the owner's Apple Developer account.** The bundle ID
`ma.tiotech.spaceviper` belongs to whichever team registers it first, and the
App Store shows that team as the seller. Signing with someone else's team
claims the ID for them. To try the build before the owner's account is ready,
change `bundleID` in `xtool.yml` to something temporary such as
`ma.tiotech.spaceviper.test` and do not upload it.

## 1. Prepare the Mac (once)

1. Update macOS to the latest version.
2. Install **Xcode 26 or later** from the Mac App Store. Open it once, accept the
   licence, and install the **iOS 26** platform when asked. App Store uploads
   currently require Xcode 26+ and an iOS 26 SDK.
3. Open **Terminal** and check that Xcode is ready:

   ```sh
   xcrun -sdk iphoneos -show-sdk-path
   ```

   It should print a path ending in `iPhoneOS<version>.sdk`.
4. Install [Homebrew](https://brew.sh) if it is not there, then xtool:

   ```sh
   brew install xtool-org/tap/xtool
   ```

5. In Xcode, open **Settings › Accounts**, press **+**, choose **Apple ID** and
   sign in with the **owner's** Apple ID, the one with the paid membership.

## 2. Get the code

```sh
git clone https://github.com/etojesaandro/Spacekeeper.git
cd Spacekeeper
git checkout release/1.0.0
```

For a later release, fetch and check out the release branch instead:
`git fetch origin && git checkout release/1.0.0`.

## 3. Make and prepare the Xcode project

```sh
brew install xtool-org/tap/xtool
xtool dev generate-xcode-project
python3 Scripts/prepare-xcode-project.py
open xtool/Spacekeeper.xcworkspace
```

The project is generated and not stored in the repository, so after every
`generate-xcode-project` run `python3 Scripts/prepare-xcode-project.py` again.
The script applies the settings xtool's generator does not preserve:

- Restores `CFBundleDisplayName` from the root `Info.plist` (`SpaceViper`) —
  xtool otherwise overwrites it with the package name `Spacekeeper`.
- Adds `AppResources/Assets.xcassets` to a Resources build phase and sets
  `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon`, so Xcode compiles `Assets.car`
  and writes proper asset-catalog icon keys instead of the legacy loose PNG.
Xcode's built-in scheme for the `Spacekeeper-App` target works for CLI builds,
Xcode Run and Product › Archive without extra files.

Optional flags: `--version X.Y.Z` and `--build-number N` set
`CFBundleShortVersionString` and `CFBundleVersion` (defaults are `1.0.0` and
`1` from xtool; raise the build number for every upload because App Store
Connect refuses a build number it has already seen).

## 4. Set up signing (Mac GUI flow)

The generator already sets Bundle ID `ma.tiotech.spaceviper`, iPhone-only
(`TARGETED_DEVICE_FAMILY = 1`) and deployment target iOS 17.0. In Xcode select
the **Spacekeeper** project in the left sidebar, then the **Spacekeeper-App**
target, open **Signing & Capabilities**:

- Tick **Automatically manage signing**.
- **Team**: the owner's team.

When archiving from CI or Terminal without opening Xcode, signing is handled
by `xcodebuild` flags (section 8) instead of these GUI settings.

## 5. Check the app icon (automated)

Nothing to add manually after running `prepare-xcode-project.py` in step 3.
If you open **General › App Icons and Launch Screen**, **App Icons** shows
`AppIcon` from `Assets.xcassets`.

## 6. Try it on an iPhone

1. Connect an iPhone with a cable, unlock it, and tap **Trust**. If iOS asks,
   turn on **Settings › Privacy & Security › Developer Mode** and restart.
2. Choose the iPhone in the device menu at the top of Xcode and press **Run**
   (▶︎).
3. Check that the app opens, reads the library, and that signing in to Yandex
   Disk and Google Drive works.

## Prepare the cloud OAuth apps

Do this before external TestFlight testing and App Review, then test both
sign-ins on a device signed with the release bundle ID `ma.tiotech.spaceviper`.

### Yandex Disk

1. Open [Yandex OAuth](https://oauth.yandex.ru/) in the developer's own account.
2. The app type must be **For user authorization** (*Для авторизации пользователей*),
   not **For API access or debugging**. The type cannot be changed later. If the
   current app has the API-only type, create a new user-authorization app; its
   app-folder will be separate from the old one.
3. Name it **SpaceViper** (for the existing app with ClientID
   `390f25e234be4c8c8ee080c0eba7a3ae` simply edit its name — the ClientID and the
   `app:/` folder stay the same), set a monitored contact email, homepage
   `https://spaceviper.tiotech.ma/`, upload the icon
   (`AppStore/Spacekeeper-yandex-icon.png`), and fill a short description
   (check its public card afterwards).
4. Under app platforms choose **Web service** and set Redirect URI to
   `https://oauth.yandex.com/verification_code`.
5. Grant only `cloud_api:disk.app_folder` (access to the application's folder).
   Do not request access to the whole Disk. Quota pre-checks are optional in the
   app when `cloud_api:disk.info` is not granted.
6. Put the new **ClientID** into `YandexSignIn(client: ...)` in
   `Sources/Spacekeeper/RootView.swift` (and update the existing build if its
   ClientID changed). Yandex OAuth apps do not have an iOS bundle ID.
7. Verify that token lifetime and renewal behavior are acceptable: this client
   uses implicit tokens and asks the user to sign in again after expiry or
   revocation. Signing out locally deletes the Keychain token and Yandex
   cookies; the user can also revoke the grant in Yandex ID settings.

### Google Drive

Project number from the current iOS client ID is `951050873125`. Open the
project explicitly in Google Cloud Console so settings are not changed in a
different project.

1. Enable **Google Drive API**.
2. In **Google Auth Platform › Audience** set **User type: External** and
   **Publishing status: Production** (not Testing, where refresh tokens expire
   after 7 days).
3. In **Data Access** include only
   `https://www.googleapis.com/auth/drive.file`. It is a non-sensitive scope;
   do not add full-Drive or metadata-read scopes.
4. In **Clients** create an OAuth client of type **iOS** with Bundle ID
   `ma.tiotech.spaceviper` (an iOS OAuth client is bound to one Bundle ID, so the
   old client for `com.saa.spacekeeper` cannot be reused). Put the new Client ID
   into `client: ...` of `GoogleAccount` in `Sources/Spacekeeper/AppDelegate.swift`
   (currently `951050873125-oqlbsrpmfthdntiqjstseos8o9f2g3jb.apps.googleusercontent.com`).
   Return URL scheme `callbackURLScheme` in `AccountSheet.swift` derives from it
   automatically.
5. In **Branding** set **App name** to **SpaceViper** (must match the `SpaceViper` heading on the homepage), upload the 120 x 120
   app icon (`AppStore/Spacekeeper-google-icon-120.png`), choose a monitored User
   support email and developer contact email, and set:
   - App homepage: `https://spaceviper.tiotech.ma/`
   - Privacy policy: `https://spaceviper.tiotech.ma/privacy/`
   - Terms of service: `https://spaceviper.tiotech.ma/terms/`
   (all three are hosted in `docs/` of this repository).
6. Domain ownership:
   - Google OAuth brand verification rejects `*.github.io` subdomains as a
     third-party platform even when a URL-prefix property is verified in Search
     Console. Use the custom domain `spaceviper.tiotech.ma` attached to GitHub
     Pages (`docs/CNAME`).
   - In **Google Search Console** verify a **Domain property** for the top
     private domain (`tiotech.ma`) with a DNS TXT record on the root domain,
     under the same Google account that is an Owner of the Google Cloud project.
   - In **Authorized domains** list `tiotech.ma` (not the subdomain and not
     `github.io`), and remove any old `etojesaandro.github.io` entry.
   - Make sure the homepage links to the exact privacy policy URL above; the
     homepage privacy link is an exact URL match on purpose.
7. Publishing and brand verification are separate:
   - `drive.file` is a non-sensitive scope. Clicking **Publish app** on Audience
     moves Publishing status to `In production` and removes the 7-day refresh
     token expiry without scope review or brand verification.
   - To show the verified name and logo without the "Google hasn't verified this
     app" warning, click **Verify Branding** once after fields and URLs are
     saved, wait for the review (typically minutes, sometimes 1-3 business days;
     do not spam the button), then click **Publish branding** while the result is
     valid (7 days). Before retrying after an edit, run Search Console **URL
     Inspection > Test Live URL** and **Request indexing** on homepage and
     privacy policy to bypass cached crawls, and check Spam/Promotions for mail
     from `api-oauth-dev-verification-reply` or "Third Party Data Safety".
8. Test on a fresh iPhone build signed with bundle ID `ma.tiotech.spaceviper` and a
   Google account not listed as a test user: sign in, deny once, retry, check
   refresh after an hour and after 8+ days, revoke Google access, and reconnect.
   Sign out in SpaceViper revokes the stored refresh token.

## 7. Create the app in App Store Connect (once)

1. Open [appstoreconnect.apple.com](https://appstoreconnect.apple.com) with
   the owner's Apple ID, then **Apps › + › New App**.
2. **Platform** iOS, **Name** SpaceViper (the name Spacekeeper is already taken),
   **Primary language** English (U.S.), **Bundle ID** `ma.tiotech.spaceviper`
   (appears in the list once registered — either after signing a build in
   step 6 / CI archive with automatic signing, or manually at
   [developer.apple.com › Identifiers](https://developer.apple.com/account/resources/identifiers/list)
   with type App IDs, explicit bundle ID `ma.tiotech.spaceviper`, no special
   capabilities needed), **SKU** `spaceviper-ios`, **User access** Full. The
   icon label on the iPhone home screen is `SpaceViper` (`CFBundleDisplayName`).

## 8. Upload a build

Do steps 7 and, for external testers, "Prepare the cloud OAuth apps" first.

### Option A: TestFlight from GitHub Actions (no Mac)

One-time setup:

1. In App Store Connect (or developer.apple.com) under **Users and Access ›
   Integrations › App Store Connect API**, create a Team Key with access
   **Admin** or **App Manager** (needed for automatic signing to create the
   distribution certificate and provisioning profile) and download the `.p8`
   file. Record the **Issuer ID**, **Key ID**, and download button (`.p8` is
   downloadable only once).
2. Find your 10-character **Team ID** at
   [developer.apple.com › Membership details](https://developer.apple.com/account#MembershipDetailsCard).
3. In GitHub, open the repository **Settings › Secrets and variables › Actions
   › New repository secret** and add four secrets. Never commit the `.p8` or
   put it in chat or code:
   - `APP_STORE_CONNECT_KEY_ID` — Key ID.
   - `APP_STORE_CONNECT_ISSUER_ID` — Issuer ID (UUID).
   - `APP_STORE_CONNECT_PRIVATE_KEY` — base64 of the `.p8` file (on Linux/Mac:
     `base64 -w0 AuthKey_XXXX.p8` or `base64 -i AuthKey_XXXX.p8 | tr -d '\n'`).
   - `APPLE_TEAM_ID` — owner's Team ID.

Each upload:

1. Merge release changes into `main` and into the release branch
   `release/1.0.0` (or cut a new `release/X.Y.Z` from `main`).
2. Open **Actions › TestFlight upload › Run workflow**, choose the release
   branch (`release/1.0.0`), check **version** (`1.0.0`), leave **build number**
   empty to generate a timestamp-based build number (unique on every run and
   re-run; you can also type an explicit increasing number that is higher than
   any build already uploaded for this version), and press **Run workflow**.
3. The job runs `Scripts/prepare-xcode-project.py` (so `SpaceViper` display name
   and asset-catalog `AppIcon` are set), archives with automatic signing on the
   owner's team and uploads directly to App Store Connect. The `.p8` is written
   to the runner's home folder during the job and deleted at the end.
4. After 10–30 minutes the build appears in App Store Connect under
   **TestFlight**. Export compliance is already answered by the app (it uses
   only standard encryption).

For an unsigned build check without Apple secrets, use **Actions › iOS build
check** (also runs automatically on every push to `main` and `release/**`).

### Option B: Upload from a Mac in Xcode

1. Make sure steps 3 and 4 were done on the release branch. Check **Xcode › About
   Xcode** is 26 or later and the project uses an iOS 26 SDK. In Xcode's device
   menu choose **Any iOS Device (arm64)**.
2. **Product › Archive**. When it finishes, the **Organizer** opens.
3. Select the new archive and press **Validate App**. This catches most
   problems before Apple's review does. Fix anything it reports and archive
   again.
4. Press **Distribute App › App Store Connect › Upload** and accept the
   defaults.
5. After 10–30 minutes the build appears in App Store Connect under
   **TestFlight**.

## 9. Test with TestFlight

1. In **TestFlight › Internal Testing**, create a group, add the owner and
   friends, and add the build.
2. Testers install the **TestFlight** app on their iPhones and accept the
   invitation.
3. Use it for a few days: move, copy, delete, restore, back up to a computer,
   in more than one language.

## 10. Submit for review

In App Store Connect, open the app's **1.0** version and fill in:

| Field | What to enter |
|---|---|
| Name, subtitle, promotional text, keywords, description | From `AppStore/listing.json`, one block per language; add each language under **App Information › Localizable Information** |
| Screenshots | At least one screenshot for **iPhone with Dynamic Island (medium display)** (for example 1179 × 2556 or 1206 × 2622), without alpha channels. More sizes and localizations are optional. |
| Support URL | `https://spaceviper.tiotech.ma/support/` |
| Marketing URL | `https://spaceviper.tiotech.ma/` |
| Privacy Policy URL | `https://spaceviper.tiotech.ma/privacy/` |
| Category | Photo & Video; secondary Utilities |
| Age rating | Complete the current Age Ratings questionnaire and content descriptors based on the app |
| App Privacy | **Data Not Collected**, checked against the answers in the privacy section |
| Price | Free |
| Copyright | `2027 etojesaandro` (or the owner's name) |
| Build | The TestFlight build |

If distributing in the European Union, complete and verify the **trader status**
in App Store Connect before submitting.

**App Review Information**: tick **Sign-in required** and give working test
accounts for both Yandex and Google with a few photos in each SpaceViper folder.
Prepare them carefully:

- They must sign in with email and password alone, without a push prompt or SMS
  code sent to your personal phone (check with an incognito browser session
  first).
- Upload the seed photos into Google Drive **through SpaceViper** under the test
  Google account. With the `drive.file` scope Google Drive only shows files
  created by this OAuth app, so files dropped into the folder via Drive's web UI
  would not appear to the reviewer.

Add a note such as:

> SpaceViper moves photos the user picks to the user's own Yandex Disk or
> Google Drive and deletes them from the iPhone only after the copy is
> verified; iOS asks to confirm every deletion. Sign in under the account
> button at the top left. The Backup tab needs a computer running the
> open-source spacekeeper-backup tool and is optional for review.

Then **Add for Review › Submit**. Review usually takes one to three days.

## If Apple says no

- **Sign-in problems**: check the Google iOS client's Bundle ID
  `ma.tiotech.spaceviper`, Google Audience status (Production, not Testing),
  published branding, Drive API status, and the Yandex app type (user
  authorization, not API-only), scope and Redirect URI. Confirm that Client IDs
  in the app match those OAuth apps.
- Anything else: copy the reviewer's message into an issue on GitHub.
