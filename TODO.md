# TODO

Open work on Tessera Studio, in priority order within each section.
Tick items as they land; once releases start, a feature commit also
adds its bullet under `## Unreleased` in `CHANGELOG.md`. Rules and
conventions live in `CLAUDE.md`, not here.

## Next device round

What only real devices can check, collected on `dev` and tested in one
round when a batch of features is ready (`CLAUDE.md`, "Branches and
releases"). The iPhone and the pad take one TestFlight and one Play
internal testing build; the Mac and Windows sessions build from `dev`.

**The 1.3.0 round started 2026-11-08 evening, at `2cffa70` (1.3.0+13).**
The owner decided to release 1.3.0 with what `dev` has and to freeze it
for the round: only fixes from the round go in until it ships. The iPhone
takes TestFlight build 13 (uploaded by the Mac session), the Xiaomi pad
the Play internal testing bundle of CI run 42521353268; the Mac and
Windows sessions have the list below and run it with the owner. 1.3.0 is
submitted once 1.2.1 is live in every store (one submission at a time).

**The round ended 2026-11-29 at `1.3.0+18`**, which passed on the pad (Play
internal testing), Windows and the Mac, with iOS and macOS on TestFlight.
With the owner's go that day `dev` went into `main` and was tagged
`v1.3.0`; the stores get build 18 (Play bundle 18, Apple `1.3.0 (18)`,
MSIX 1.3.18.0). What is still listed below as not seen stays for the next
round.

iOS 1.3.0 approved and out on 2026-11-30 (Ready for Distribution); macOS
in review that day. Microsoft Store: Submission 4 (1.3.18.0) is out since
2026-11-30 too. macOS 1.3.0 approved and out on 2026-12-01, and Google
Play's 18 (1.3.0) that day too: 1.3.0 is out in every store.

Submitted 2026-11-29 evening, all in review: Play production 18, iOS and
macOS `1.3.0 (18)` (automatic release), Microsoft Submission 4 (publishes
on certification). GitHub Release `v1.3.0` published that day. The store
pages' texts and pictures were updated in all 14 languages; on Play and the
App Store through their APIs, whose keys live outside the repository, on
the owner's laptop. At every release, diff `store/listing` and
`store/screenshots` against the last tag first: the pages change with the
app. The privacy page of 2026-11-09 is online since that evening. Left:
ticking the release item when all four stores are live.

Results so far: the iPhone 14 runs TestFlight build 13; charts and the
header tap work there (owner, 2026-11-09).

The pad found that "Open file…" greyed out Google Sheets in Drive (every
version since 1.0.0: file_picker's CATEGORY_OPENABLE hides virtual
documents). The owner put the fix into 1.3.0 (2026-11-09): Android's own
open dialog, in `1.3.0+14`, for the pad instead of 13. On the pad it said
"Unsupported file type": a test build's log showed that Drive offers a
Google Sheet to other apps only as `application/pdf` (no XLSX, ODS or CSV),
and its share and Download give a PDF too, so no app can read one's cells
through Android. `1.3.0+15` says so instead and tells the user to download
it from Google Sheets as Excel.

- Charts on the iPhone 14, the Xiaomi pad and a phone: the chart button
  in each placement (beside the grid from 840 × 480 dp, above it from
  600 × 600, instead of it on a phone, and back), full screen and out
  again (back, the button), the five kinds, a cell's breakdown, both
  orientations, the system's larger text sizes. A legend too long for
  its room shows its scroll bar (on the iPhone the thin Cupertino one).
  A tap on a pie's slice, and on its legend entry, names it and stays
  until the next tap; a finger drawn across the pie follows it.
- The grid style gallery: on the iPhone, the pad and a phone, the
  previews in light and dark, a tap applies a style and returns to the
  pivot (since `1.3.0+16`; 15 and earlier stay on the gallery), the "Color
  by depth" switch, which leaves the gallery open; the bundled serif and monospaced fonts on every platform
  (Newsprint, Ledger, Terminal); a PDF in such a style opened in each
  platform's viewer; at the system's larger text sizes.
- Chart exports on the devices: PNG, SVG and PDF through the share sheet
  and Save as… (Android, iOS), in every look; open them in the
  platform's viewers. On the Mac, Share beside Save as….
- The group header cell as the tap target (tessera_flutter 0.2.7): on the
  iPhone and the pad a tap on a region's name expands or collapses it, a
  swipe across it scrolls without toggling, and "Total" folds everything
  only through its `−`.
- Android's own open dialog (`1.3.0+15`), on the pad and a phone: a Google
  Sheet in Drive can be tapped and says it is a Google Sheet, which Drive
  gives out only as a PDF, and to download it as Excel; a Google Doc says
  "Unsupported file type"; an `.xlsx` and a `.csv` in Drive, a `.tsnp` and a
  `.jsonl` in Downloads open as before; with the network off, an `.xlsx` in
  Drive that cannot be brought says why and names it; cancelling returns
  quietly.
- The narrow grid (tessera_flutter 0.2.9, since `1.3.0+16`): on a phone
  with two or three row dimensions, and beside a chart with the divider
  drawn to its limit on the pad and the Mac, the headers scroll away with
  the values and the values can be reached; with room again they stay put.
  Passed on the Mac 2026-11-29 (report `20261129-1102-mac`).
- The Mac's title bar (since `1.3.0+16`): Theme… Light, Dark and System
  in the app, on a light and on a dark Mac; the title bar, the menus and
  the save dialog follow the app, at start too, and System follows the Mac
  again. Passed 2026-11-29 on a dark Mac.
- The grid's horizontal scroll bar (tessera_flutter 0.2.10, since
  `1.3.0+17`), on the Mac and Windows: a pivot wider than the window shows
  it along the bottom while it scrolls and under the pointer, and it drags;
  beside a chart it belongs to the grid's pane.
  Passed on Windows 2026-11-29 (report `20261129-1230-laptop`), where the
  rest of this list passed at `1.3.0+16` too, and where two things were
  found: the grid had no vertical scroll bar (tessera_flutter 0.2.11), and
  the chart's controls, scrolling sideways in a low pane (1280 × 720 dp with
  the editors on top, a 1080p laptop at 150 %), gave no sign of it (a scroll
  bar under them since). Both passed on Windows at `1.3.0+18` (report `20261129-1700-laptop`)
  and on the Mac (report `20261129-1823-mac`). iOS and macOS `1.3.0 (18)`
  are on TestFlight since 2026-11-29.
- The pad at `1.3.0+18` (Play internal testing, 2026-11-29, the owner's
  taps, screenshots over adb): the chart beside the grid and above it, a
  pie's slice box, full screen, the gallery and a style applied from it,
  the Share dialog, a chart as PNG and PDF and a Newsprint pivot as PDF
  (Noto Serif embedded, read back here), and the open dialog: a `.tsnp` and
  a `.jsonl` from Downloads, a Google Sheet's message, a Google Doc as
  unsupported, an `.xlsx` from Drive, cancelling. Not tried: a Drive file
  with the network off, as every file the owner has there was already
  cached. Two cosmetic points for later: a pie's tapped slice is forgotten
  when the chart goes full screen (the pie's own state), and in portrait
  Android's gesture bar crosses the current cell line's descenders.
- Charts, chart exports, Share and the bundled fonts passed on the Mac at
  `1.3.0+16` (report `20261129-1430-mac`); Numbers is not installed there.
- Whole numbers in XLSX and ODS (tessera_xlsx and tessera_ods 0.2.4):
  counts and integer sums without decimals in Excel (Windows has none;
  LibreOffice is checked) and in Numbers on the Mac or the iPhone.

## Viewer flow

- [ ] "Expression help" in the app menu, perhaps later (left over from
      the help for expressions, Done): tessera_flutter's `ExpressionHelp`
      on a page of its own, without insertion, to read before opening an
      editor; with the open file's columns where there is one.
- [ ] Cube page follow-ups: a "Settings" entry to restore the automatic
      layout after an explicit choice.
- [ ] Save/load a pivot layout as a `.json` file (`CubeConfig` /
      `CubeJson`, through the file picker), e.g. to apply one pivot to
      another file of the same structure on another device. Less urgent
      since pivots are remembered per structure and snapshots carry
      theirs. The same item sits in `../tessera/TODO.md` for the example
      app; whichever lands first, keep the example minimal.
- [ ] **Question for the owner: Japanese and Chinese in the PDF export?**
      The bundled Noto Sans has no CJK glyphs, so Japanese and Chinese
      text — in the data, or the ja/zh tessera strings such as the total
      — comes out as stray marks in a pivot's PDF and as `?` in a chart's
      (the other formats are fine).
      Prerequisite for every option but the last: per-character font
      fallback in tessera_pdf (in `../tessera/TODO.md`), because the CJK
      fonts lack ő, ű and Cyrillic, and one PDF may need both.
      Measured 2026-10-09 (Noto Sans JP/SC/TC from google/fonts, static
      instances; today's arm64 APK 20.5 MB, Play download about 8–9 MB;
      "Play" = brotli, close to what Play delivers):

      | Fonts (TrueType, as dart_pdf needs)        | APK      | Play     |
      |--------------------------------------------|----------|----------|
      | JP + SC complete, regular + bold           | +18.5 MB | +14.6 MB |
      | JP + SC, standard sets, regular + bold     |  +6.0 MB |  +5.1 MB |
      | JP + SC, standard sets, regular only       |  +3.0 MB |  +2.5 MB |
      | TC (Traditional), Big5 set, regular + bold |  +5.9 MB |  +4.7 MB |

      Standard sets: JIS X 0208 (6 879 characters) for Japanese, GB2312
      (7 445) for Simplified Chinese — everyday text; rare characters
      (names, places) still fail. Japanese and Chinese need separate
      fonts: shared characters are drawn differently. Regular only: bold
      cells (totals, headers) fall back to regular for CJK.
      Which way?
      1. Bundle for everyone (one of the rows above).
      2. Only for those who need it: on Android as language-qualified
         Android resources (`res/raw-ja`, `res/raw-zh`), which Play
         delivers only to devices with that language (to verify with
         bundletool); the in-app language menu then needs an on-demand
         language download through Play (Play Core), or falls back to
         case 1. Web: lazy assets, fetched only by a PDF export that
         needs them. Desktops: bundled.
      3. Leave it: say so in the store listing, revisit on demand.
      (Installed system fonts are no way out: Noto CJK on Linux is
      OpenType/CFF, which dart_pdf cannot embed.)
- [ ] Charts, before they ship: the real devices of "Next device round";
      so far Linux under Xvfb, the API 36 phone and tablet emulators, the
      Mac and Windows (2026-11-07 at `23f84fa`) and the web (2026-11-08 at
      `eb04313`, Chrome under Xvfb: a snapshot through the file chooser, a
      group toggled by its label, the chart beside the grid, full screen and
      Esc, at 500 px in the grid's place and back, a pie, and PNG, SVG and PDF
      downloaded and right). The README, the store listings in 14 languages
      and the screenshots of the desktop and Google Play sets followed on
      2026-11-08 (charts and the style gallery); left: the Apple and
      Microsoft sets (next device round), and publishing the privacy page
      (dated 2026-11-08: the chart kept with each pivot, and the settings
      for color by depth and charts) together with 1.3.0, not before: the
      released 1.2.1 stores neither.
- [ ] A raw date on a pivot axis reads as a whole timestamp in the grid,
      "2025-01-01 00:00:00.000Z" (`Dimension.formatValue` in tessera, found
      2026-11-07). The charts shorten it themselves; the grid, the
      current-cell line and the exports do not. Library work.
- [ ] Sending a file on Linux, for later (owner, 2026-11-07): `share_plus`
      refuses files there, so it takes our own code, the desktop portal's
      email call or `xdg-email --attach`; not tried.
- [ ] Sending a file on Windows: not through `share_plus`. Its mixed path makes
      the dialog fail, and with a native path it stays loading, cannot be
      selected from or closed, and outlives the app until Explorer restarts
      (`~/transfer/tessera-studio/reports/20261107-1034-windows.md`). It would
      not reach the owner's Betterbird anyway, and neither would MAPI while
      the PC's default mail client points at a missing Thunderbird. No plan.
- [ ] Large text outside the charts (found 2026-11-07 while testing them;
      fine at the owner's 1.5, debug builds show it, release builds cut it
      quietly): at 2 a 17 px overflow to the right before the cube opens, on
      a phone either way up, not pinned down; at 3 the schema page's bar by
      349 px and the editors by 850 px in a 900 × 500 window.
- [ ] Entry points beyond the desktop argument, Android intents, the
      clipboard and drag and drop: Windows and Linux file associations with
      packaging (below). The web's `?open=` parameter exists since
      2026-12-01 (`webStartSource`: a file of the page's own site only).
- [ ] Idea (owner, 2026-10-19; not decided for the first release): a
      file dropped on the cube page opens it, as viewers do (mpv, Eye of
      GNOME). Today only the home screen is a drop target. Replace the
      file in place, or ask first when the pivot differs from its
      default? The schema and layout are remembered either way.
- [ ] Idea (owner, 2026-10-15; not decided for the first release): an
      opt-in "Esc closes the app" setting for desktops (Windows, Linux,
      macOS), off by default, for use as the viewer of a file manager:
      Double Commander's F3 with an external viewer → look → Esc → next
      file → F3 (IrfanView has the same option). Esc keeps closing
      menus, dialogs, the editors sheet and full screen first; only an
      Esc nothing else takes exits, through
      `ServicesBinding.exitApplication` (no `dart:io` in `lib/`). A
      checkable menu entry like "Editors on top", key
      `settings:escClosesApp`, the label in all 14 languages. Worth
      measuring the time from launch to the first pivot for this use.
- [ ] Clipboard: files copied as file objects (Explorer, Finder, GNOME
      Files) are not text, so Flutter's `Clipboard` cannot see them;
      `super_clipboard` (all platforms, iOS and macOS included) reads
      `text/uri-list` and file items and would let "Open from
      clipboard" take them too. Also HTML tables copied from a browser
      (`text/html`) could be parsed into rows.
- [ ] Old Excel files (`.xls`, the binary BIFF8 format of Excel 97–2003;
      a closed-test user had some, 2026-10-21): today "Unsupported file
      type". Library work first: tessera has no reader for it, and BIFF8
      lives in an OLE2 compound file, so a reader is a package of its
      own (`tessera_xls`), unless a maintained pure-Dart reader exists
      to build on. Then `FileFormat.xls`, the media type
      `application/vnd.ms-excel` in the Android intent filters and the
      Apple document types, the MSIX file types and the Linux desktop
      entry, and the store listings' format lists.

## App

- [ ] Later (owner, 2026-11-08): a style editor: craft a style, preview
      it, export and import it as a file.
- [ ] Settings persistence beyond theme and language (last export
      format…) — `SettingsStore` is the place.
- [ ] Other text encodings: a CSV or JSON in Latin-1 / Windows-125x
      (Excel's plain "CSV" on Windows) now gets the failure page's
      advice. Offer "Read as…" there instead: tessera's sources take an
      `encoding:`; Dart has `latin1` built in, Windows-1250 (Central
      Europe) and the others need a codec package (check iOS/macOS
      support first).
- [ ] Lower priority (owner, 2026-10-22): survive the system killing
      the app in the background (MIUI does it readily; iOS too). The
      task comes back with a recreated activity and a fresh Dart
      isolate, so the home screen shows: `MainActivity.onCreate` skips
      the intent when `savedInstanceState` is set and empties
      `cacheDir/open` either way. Keep the open file's cache copy
      across a recreation (empty the folder on a fresh start only),
      remember its path and name (Flutter's state restoration, or
      `onSaveInstanceState` on Android), and reopen it; the pivot then
      comes back by itself from `LayoutStore`, unsaved schema edits
      only if they are restored too. Test with `adb shell am kill
      eu.nagylzs.tessera_studio` while the app is in the background.

## Packaging and release

- [ ] Release store by store (owner, 2026-10-30), replacing the joint
      release planned 2026-10-23: the reviews took over a week (macOS 8
      days; iOS still waiting after 10), and a final build for every
      store would have meant one more round of them. 1.0.0 goes out in
      each store as it is approved; the first update, 1.1.0, brings the
      same code to every store; the announcement waits for Android.
      Before each publishing step, the open bugs in this file.
      - Microsoft Store: 1.0.6.0 published 2026-10-30 ("Publish now";
        Store ID `9PB0S6Q0K039`).
      - macOS: `1.0.0 (5)`, approved 2026-10-28, released 2026-10-30
        ("Ready for Distribution"; App Store ID 6824598370).
      - iOS: `1.0.0 (5)`, approved and released 2026-10-31 (the same
        App Store ID).
      - Then 1.1.0 (`1.1.0+N`) from main, with the workbook sheets,
        computed dimensions and the fixes since build 5 (one is a macOS
        bug: a file opened from Finder while the schema page was up kept
        the old file's columns): a new App Store version for iOS and
        macOS once their 1.0.0 is out, the MSIX 1.1.N.0 in a new
        submission. Android's production release and the GitHub Release
        (Linux, the Windows zip: `releases` in
        `tool/linux_metadata.dart`, the tag `v1.1.0`, CI's draft) start
        at 1.1.0, Android once production access is granted (the 14
        days end around 2026-11-03/04, then Google decides within about
        7 days). CHANGELOG.md starts with it. 2026-11-01: `1.1.0 (10)`
        (`1ffd640`) in review for iOS and macOS, the MSIX 1.1.10.0 in
        certification, the GitHub Release `v1.1.0` made; Android waits
        for production access.
      - 1.2.0 (`1.2.0+11`, 2026-11-06), the help for expressions, goes
        to Android's closed test first, while Google reviews the
        production application (sent 2026-11-06, whose answers say the
        help comes in the next build); the owner tried it on the pad and
        the phone and sent it there the same day.
      - 1.2.1 (`1.2.1+12`, 2026-11-07): Google granted production access
        on 2026-11-07, and Android's production release starts here, with
        1.2.0 and the PDF font fix from the `charts` branch (`0d783e6`:
        the no-break space, the thousands separator in cs, fr, hu, pl
        and ru, printed as "¡"; reported upstream as DavBfr/dart_pdf#2003).
        The released 1.1.0 has that bug in every store. Sent to Google's
        production review 2026-11-07 (managed publishing off). The owner
        decided on 2026-11-08 that the other stores follow with the same
        1.2.1, and the charts come later as 1.3.0. On 2026-11-08: the
        GitHub Release `v1.2.1` published (Linux packages, the Windows
        zip); iOS and macOS `1.2.1 (12)` tested through TestFlight and
        submitted (automatic release); the MSIX 1.2.12.0 submitted
        (published as soon as it is certified). Each store's 1.2.1 goes
        live on its approval; tick this item when all four are out.
        iOS 1.2.1 approved 2026-11-09 (Apple's email; automatic release);
        the MSIX 1.2.12.0 is out in the Microsoft Store (2026-11-09).
        Google Play's 1.2.1 is live too (2026-11-09: the store page is
        public, rated PEGI 3, and IARC's notice of the rating came the
        same day). macOS 1.2.1 is Ready for Distribution as well (seen in
        App Store Connect on 2026-11-29): 1.2.1 is out in every store.
      - 1.3.0 (`1.3.0+18`, tag `v1.3.0`), the charts and the grid style
        gallery, submitted to all four on 2026-11-29 and out in every
        store: iOS and the Microsoft Store on 2026-11-30, macOS and
        Google Play on 2026-12-01 (Play's public page says 1.3.0, with the
        new texts and pictures).
      - The README's "Not released yet" note gave way to the store
        links (2026-11-01); Google Play's joined them on 2026-11-08,
        while its production release was still in review.
- [ ] Release signing in CI: the Android upload key, Apple
      certificates and profiles, Windows code signing — as CI secrets
      only; Play and App Store uploads manual at first. Android done
      (2026-10-11): `key.properties`, the secrets
      `ANDROID_UPLOAD_KEYSTORE` / `ANDROID_UPLOAD_PASSWORD`, the
      owner's upload key (kept in the owner's password manager),
      "CN=László Zsolt Nagy, O=nagylzs.eu, C=HU", SHA-256
      `A7:92:EE:A7:E5:6F:76:74:93:0C:A4:12:C6:91:E8:A4:FF:16:56:87:68:6D:41:24:53:CC:11:F6:7C:05:2D:0D`
      — CI run 38131897750 signed the bundle with it. Apple and Windows
      remain.
- [ ] The Windows portable exe is unsigned, so SmartScreen warns ("Windows
      protected your PC" → More info → Run anyway). A code-signing
      certificate or service costs money: the owner's decision.
- [ ] The GTK file chooser's filter is named "Custom" on Linux, hardcoded
      in `file_picker_linux`: an upstream issue.
- [ ] Our own Flatpak repository (owner, 2026-10-20: yes, after the
      first release): built by CI from the tarball, hosted as static
      files (nagylzs.eu or GitHub Pages), GPG-signed, a `.flatpakref`
      for a one-click install, the runtime from Flathub; it gives the
      menu entry, the MIME types, the sandbox and `flatpak update` like
      a Flathub app. finish-args: `--share=ipc --socket=wayland
      --socket=fallback-x11 --device=dri --share=network` (URLs the user
      opens) and no filesystem access: `file_picker_linux` uses the
      FileChooser portal, "Open with" Flatpak's file forwarding.
- Flathub: not, by decision (2026-10-20). Its requirements
      (`https://docs.flathub.org/docs/for-app-authors/requirements`,
      read 2026-10-20; the generative AI policy was amended on
      2026-09-04) rule this app out: "Flathub manifests must not contain
      AI-generated or AI-assisted content. Disclosure does not exempt
      manifests from this restriction."; "AI tools or agents must not
      open or automate Flathub submission pull requests, or generate
      their commit messages, descriptions, review comments, or
      replies."; AI-generated code must be disclosed ("The disclosure
      must identify the affected parts and approximate extent") and
      "Reviewers may reject a submission … based on the extent or role
      of generated material"; "Low quality, automated or machine-
      generated or mixed translations cannot be used." (the interface,
      the desktop file and the metainfo); "Applications that have only
      existed for a very short period of time will generally not be
      accepted." The id `eu.nagylzs.tessera_studio` would have been
      valid, verified through `https://nagylzs.eu/.well-known/
      org.flathub.VerifiedApps.txt`.
- [ ] GitHub issue forms (`.github/ISSUE_TEMPLATE/*.yml` and a
      `config.yml`), since the App Store's support URL points at the
      issues: a bug report (platform, the version from About, steps,
      what happened; a warning not to attach confidential files, with an
      offer to describe the data instead), a translation correction
      (language, where the text appears, current and suggested wording;
      the README's Translations section says where the texts live), and
      a question (the user guide linked first). `config.yml` adds
      apps@nagylzs.eu as the contact for anything else.
- [ ] A native speaker's read of the store listings' translations would
      not hurt (`store/listing/`); the owner reviews Hungarian.
- [ ] After the release: a line in About saying that the languages
      other than English and Hungarian are AI translations and inviting
      corrections, linking the README's Translations section (a new
      string in all 14 languages).
- [ ] App Store: iPhone Duo screenshots (outer 1398 × 2034, inner
      2007 × 2853) become required in April 2027 for apps built with the
      iOS 27.1 SDK or later (Apple's screenshot specifications, checked
      2026-10-20); a simulator for it, once Xcode has one.
      Tried 2026-11-29 on the simulator (iOS 27.2 seed runtime, DeviceHub;
      `~/transfer` report `20261129-1345-mac`): the captures have these
      sizes, but no set could be taken, as the app bar takes no taps there.
      Outer display in portrait (466 × 678 pt, padding right 84, top 0): the
      top 44 pt are dead across the width, in Apple's Settings too, which
      leaves them empty; in landscape they are live with the same padding.
      Inner display in portrait (669 × 951, top 82): the bar below the inset
      is dead as well, so a fixed top margin would not cover it; inner
      landscape (951 × 669, right 84) too. Others report it on Apple's
      forums (thread 848062) with no word on real devices. The taps never
      reach Flutter (a global pointer route logged nothing for them; inner
      portrait is dead down to about y = 179 pt, report `20261129-1415-mac`),
      so iOS or DeviceHub holds them back and no margin of ours fits every
      shape. Open: find out what a real Duo does, or try a later runtime,
      before changing the app.
- [ ] After the first release: register `application/vnd.tessera.snapshot`
      with IANA naming Tessera Studio as the application (form and field
      values in `../tessera/TODO.md`), then claim the type in the file
      associations of every platform, including the Android manifest.
      Submitted on 2026-11-30 through IANA's form (ticket [IANA #1498334],
      status at https://tools.iana.org/public-view), contact apps@nagylzs.eu
      (the answers are in the mail there); the specification got its
      "Security considerations" for it. Waiting for the expert's review.
- [ ] iOS and macOS leftovers: the share sheet on an iPad (untested, no
      iPad; an iPad simulator would do), and JSON Lines for "Open with"
      (needs an imported type: there is no system one).

- [ ] Idea (owner, 2026-10-15; not decided for the first release): a
      web demo on GitHub Pages (`https://nagylzs.github.io/tessera-studio/`,
      or under nagylzs.eu next to the privacy policy), deployed by CI on
      `v*` tags with the matching `--base-href`, linked from the README,
      the store listings and the tessera guide; with the `?open=<url>`
      parameter (Viewer flow) a link could open the demo files directly.
      Check first, for the web target as a whole: Flutter's web build
      by default loads CanvasKit from gstatic.com and missing glyphs'
      fonts from fonts.gstatic.com — requests the user did not start,
      against the privacy promise. `--no-web-resources-cdn` bundles
      CanvasKit; verify the rest in the browser's network tab.
      2026-12-01 (owner: under nagylzs.eu, at `/tessera-studio/app/`,
      deployed by the website session, not by CI): the parameter, a build
      that asks no other site for anything and the script for it exist
      (`tool/web_site.sh`, `CLAUDE.md`). Online since 2026-12-01 (build
      `20261201-1237-laptop`, `e85a10e`; checked against the build file by
      file), linked from the README. A new build goes to the website
      session by its build id in `~/transfer` (a `.tar.gz` holding `app/`,
      and `SHA256SUMS`); its site repository has the deploy script. Open:
      links from the store listings and the tessera guide.

## Done

- [x] A chart's axis labels that skip groups no longer collide at the ends
      (found 2026-11-08 taking the screenshots: "North America" twice,
      side by side, under a pivot's last two groups). The last label, kept
      on the chart, slid over its neighbour; now each label stays within
      its own stretch of the axis, on screen and in the exports
      (`test/chart_scene_test.dart` tries every group count from 8 to 60).
- [x] **For 1.3.0** (owner, 2026-11-08): a gallery of grid styles,
      replacing the six of "Grid style…" (the old theme-gallery idea of
      2026-10-09). A style interface in `tessera` that gives the colours,
      the font family, size and weight of every cell by its kind (value,
      summary, row or column label, title, aggregate name, corner) and
      depth, for the screen and the exports alike; an implementation that
      reads it from JSON; a preview widget in `tessera_flutter` (a small
      sample cube in the style); and the built-in gallery in this app,
      about 20–30 hand-crafted styles to start, picked from previews.
      Built-in only at first. Built 2026-11-08: tessera's `styles` branch
      (`CubeStyle`, `JsonCubeStyle`, `docs/style.md`, `CubeTheme.fromStyle`,
      `CubeStylePreview`, the exporters) and this repository's local
      `styles` branch (24 styles, the gallery page, the fonts), released as
      tessera 0.2.4, tessera_flutter 0.2.8, tessera_pdf 0.2.2 and
      tessera_html 0.2.1 the same day and merged into `dev`.
- [x] **For 1.3.0** (owner, 2026-11-08): colour by depth, a switch over
      any grid style: a value cell's colour follows the depth of its row,
      of its column, of both, or of neither ("off"). Today two styles
      shade by depth on their own terms (Gradient by row + column depth,
      Hue levels by the row's alone, `LevelColor`, `LevelBasis`); the
      switch makes that the user's choice. In all 14 languages, and in the
      exports too. Built 2026-11-08 with the gallery (next item).
- [x] Charts (`lib/charts/`, since 2026-11-07, on `dev` for 1.3.0, in no
      store build yet): bars, stacked bars, a line, a pie or a scatter of
      the pivot, of all the data by dimensions of its own, or of the
      current cell's breakdown; a scatter of single records; a pie that
      names a slice when touched; beside the grid, above it, or on a phone
      in its place, and full screen; remembered per structure; exported as
      PNG, SVG and PDF in four looks. What is left before they ship is the
      "Charts, before they ship" item.
- [x] On the Mac the title bar followed the system appearance, not the
      app's Theme setting (found 2026-10-20). `WindowAppearance` sets the
      application's `NSAppearance` from `AppSettings.themeMode` through the
      channel `eu.nagylzs.tessera_studio/window` (2026-11-29, in
      `1.3.0+16`); to be seen on the Mac, "Next device round".
- [x] A grid narrower than its row headers, or lower than its header rows,
      showed no values (the Mac, 2026-11-07: the chart's divider at its
      limit, and a low window with "Editors on top"). tessera_flutter 0.2.9
      pins the headers only while a value fits beside them; tried on Linux
      under Xvfb at 260 px wide and 120 px high (2026-11-13). In `1.3.0+16`.
- [x] Share on the Mac, beside Save as… (owner, 2026-11-07). Tried at
      `d01669a`: `share_plus`'s menu opens at the button, Mail gets the
      attachment under its real name, accents too, in the sandbox and the
      release build (`~/transfer/tessera-studio/reports/20261107-0945-mac.md`).
- [x] Google Play: account 2026-10-12, identity verified 2026-10-14,
      internal testing 2026-10-14, the closed test of 12+ testers for 14
      days, production access granted 2026-11-07, 1.2.1 sent to production
      review the same day (every answer in `store/play-console.md`; the
      account log in the owner's vault).
- [x] Linux packages (owner, 2026-10-20): a tarball and a `.deb` for x64
      and arm64, built and tested by CI and attached to the GitHub Release
      since `v1.1.0` (`CLAUDE.md`, Linux). Not Flathub (Packaging and
      release).
- [x] iOS and macOS: built and signed on the owner's Mac, on the App Store
      since 2026-10-30/31 (App Store ID 6824598370); "Open with" from
      Finder and the Files app, `.tsnp` as the app's own type, drag and
      drop on the Mac (`CLAUDE.md`).
- [x] Microsoft Store (owner, 2026-10-10): published 2026-10-30 (Store ID
      `9PB0S6Q0K039`), CI builds the Store package and the portable zip;
      tried on the owner's Windows (the zip runs, the test MSIX installs
      and Explorer offers the app under "Open with").
- [x] Store screenshots and graphics for every store (`store/screenshots/`:
      the README's desktop set, Google Play phone and tablet, Microsoft,
      the Apple iPhone, iPad and Mac sets, the Play feature graphic and
      icon). The 1.3.0 listings will need chart shots ("Charts, before
      they ship").
- [x] A pie's values when touched (owner, 2026-11-08): fl_chart has no
      tooltip for a pie, so `_Pie` draws one. A slice under the pointer,
      or tapped on the pie or in the legend, stands out, and a box in the
      tooltips' style names its group, value and share; a second tap, or
      one beside the pie, hides it. Seen under Xvfb with a mouse (hover,
      click, "Others"); the touch is tested, the real one is in "Next
      device round".
- [x] A scatter of single records (owner, 2026-11-08): "Single records"
      heads a scatter's "Break down by" menu in "All data" and "Current
      cell"; a dot per record at two numeric columns (X and Y pick them,
      by default those the scatter's values read), coloured by the series,
      at most 5,000 taken at even steps with a caption saying so. Smaller,
      fainter dots, so crowds show. Where a scatter of groups lacks a second
      value, its message now points at it. Seen under Xvfb (3,000 records)
      and in PNG, SVG and PDF.
- [x] The chart's own dimensions, independent of the pivot (owner,
      2026-11-08): "All data" in the chart's source menu breaks all the
      facts the filter lets through down by any dimension and series, as
      "Current cell" does a cell's, whatever the pivot shows and wherever
      the selection is (`ChartSource.all`). The pickers are up to 320 px
      wide, so "Break down by: Date month" is whole. Seen under Xvfb at
      1400 × 900 and 500 × 800: revenue by month as bars, a line and stacked
      by region beside a pivot of regions.
- [x] A chart's legend that did not fit scrolled inside its 76 px with no
      sign that it did (found on the web, 2026-11-08: a pie of 12 slices at
      500 px wide listed 11, Singapore hidden below). Now its scroll bar
      shows whenever it scrolls, and it has more room: a quarter of the
      pane, a pie's a third and all that its circle leaves below
      (`legendRoom`). Seen under Xvfb at 500 × 800 (all twelve) and
      640 × 360 (scrolls, the bar shown).
- [x] The stores' pivot PDFs printed the thousands separator as "¡" in cs,
      fr, hu, pl and ru ("1¡771¡020"), since at least 1.1.0. Fixed in the
      bundled fonts (`0d783e6` here, `64bdf09` on `main`) and shipped as
      1.2.1 to every store (2026-11-08; see the release item). The cause is
      in `package:pdf` (3.13.0 and 3.13.1, `TtfParser.readGlyph`): reported
      as DavBfr/dart_pdf#2003, and the open #1980 holds the same check
      among much else; the one-point glyphs can go once it is fixed there.
- [x] Number formats in XLSX and ODS pivot exports (found 2026-11-08 by
      the Windows test of 1.2.1): every value cell got the export
      theme's one format, `CubeExportTheme.numberFormat`, two decimals
      by default, so a count read "1 014,00" in Excel and LibreOffice
      while the grid and the PDF say "1 014"; exports had done this
      since 1.0. Fixed in tessera_xlsx and tessera_ods 0.2.4 (owner,
      2026-11-08, before the charts): a whole number gets the theme's
      format without decimals, as the grid and the text formats show
      it, the others keep it; tested there through LibreOffice's "as
      shown" csv.
- [x] Help for expressions (a closed-test user, 2026-11-04, could not
      write a formula without knowing the syntax and the functions, and
      the app has no help offline). The help is tessera_flutter's
      (agreed with the owner; 0.2.5): a ? at the end of every expression
      field opens a reference — what the expression does there, examples
      with the file's own columns, the columns, operators, values, empty
      values, the functions — where a tap inserts at the cursor; full
      screen on a phone, offline, in the app's language. Checked on the
      Android emulator and the Linux build from the owner's laptop,
      which found what 0.2.6 fixed: on desktop every return from the
      help selected the whole expression; on a phone in landscape with
      the keyboard up the filter dialog had no room for its rows and the
      dimension picker's form hid its field; a rotation mid-edit lost
      the forms' labels and the help's insert.

- [x] Sheets of .xlsx / .ods files (a tester, 2026-10-23: only the first
      sheet could be opened; his workbook starts with a README sheet).
      A workbook opens on the sheet it was saved on, as Excel and
      LibreOffice do (owner's choice), else on its first sheet with a
      value; a sheet with a heading and no rows gives way to the next.
      With several sheets, the title of the schema and cube pages shows
      the sheet with a ▾ and opens the list (hidden and empty sheets
      left out); each sheet is read like a new file, with its own stored
      schema and pivot, and exports are named "<file> - <sheet> …".
      Library work: `sheets()` in tessera_xlsx and tessera_ods 0.2.3.
      The schema page is keyed by document now, as the workbench was: a
      file arriving while it was up kept the old file's columns.
      Checked with the tester's file under Xvfb and on the API 36
      emulator.
- [x] Computed dimensions (owner, 2026-10-22: a list of movies, the
      average rating per decade of the integer `year`): the dimension
      picker's "Expression…" entry, pinned under the list, adds an
      `ExpressionDimension` such as `floor(year / 10) * 10` with an
      optional label ("Decade"). Library work, tessera_flutter 0.2.4;
      the engine already grouped, saved and restored them, so the
      layout store brings them back with the file. Checked under Xvfb
      against the local packages (decades with the average rating,
      restored after a restart; `rating >= 8`; the full-screen picker).
      Follow-ups in tessera's TODO.md: editing from the chip, localized
      true/false.
- [x] Android: a file opened from Telegram showed the schema page, but
      after a screenshot the launcher icon brought back the home screen
      and the page seemed lost (owner, Xiaomi pad, 2026-10-22). Telegram
      starts viewers without `FLAG_ACTIVITY_NEW_TASK`, so the
      `singleTop` activity ran in Telegram's task (Telegram's icon on
      the recents card), and the launcher started a second, empty
      instance. `MainActivity` is `singleTask` now: one instance in its
      own task, a file arriving through `onNewIntent`. Verified on the
      API 36 emulator from the Files app, which starts viewers the same
      way: the launcher returns to the schema page, back twice returns
      to Files, a second file reaches the running instance, the in-app
      picker still returns its file.
- [x] Android's "Open file…" greyed out files the app opens: the picker
      filters by the media type the system has on record for a file, and
      `file_picker` builds that filter from the device's extension table,
      dropping the extensions it does not know — so `.tsnp` (the app's
      own snapshots; confirmed by the owner on the Xiaomi pad),
      `.jsonl` and `.ndjson` could never be picked, nor a CSV that a
      website served as Excel or as binary data (a closed-test user's
      screenshot, 2026-10-21). On Android the picker now shows every
      file (`FileType.any`), and a name without a known extension is
      judged by its first 64 KB before the whole file is read, so a film
      picked by mistake is turned down as "Unsupported file type"
      without filling the memory (`test/file_opener_test.dart`,
      2026-10-21). The other platforms filter by extension, which works.
- [x] A 1-point black square at the top-left corner of the iOS screen in
      the simulator's screenshots (debug build). Not on the device: a
      screenshot of the TestFlight release build on the owner's iPhone 14
      has no such pixel (iOS rounds all four corners of its screenshots
      transparent), so a debug or simulator artefact, not the app's
      drawing; the store shots cover it (2026-10-20).
- [x] A file opened from outside ("Open with", the share sheet, a drop)
      left the old page's sheets and dialogs on top of the new file's
      page, still showing — and acting on — the old file (found on the
      iPhone simulator with the editors sheet open, 2026-10-20; Android,
      the desktops and the Mac alike). `app.dart` now closes every route
      above the root whenever the document, the failure or the page
      changes (a navigator key, `popUntil(isFirst)` in an effect); a
      widget test opens a dialog, delivers an open request and expects
      the dialog gone (2026-10-20).
- [x] The dimension picker, the aggregate picker and the filter's
      value list on a phone in landscape: the search field opened the
      keyboard at once and the fixed-size dialog left the list no room
      (owner, iPhone 14). tessera_flutter 0.2.3 opens them full screen
      under 480 dp of height, without opening the keyboard (2026-10-15).
- [x] Android back with one of tessera's menus open (a value chip's
      "Show values as", "Rows ▾", a dimension's `▾`, the filter
      editor's add menu) closes only the menu; it used to close the
      editors sheet on a phone and the whole file on a tablet. Flutter's
      `MenuAnchor` ignores back (flutter#80052): tessera_flutter 0.2.2
      menus hold a local history entry while open, and the cube page's
      `PopScope` lets that pop through (2026-10-11).
- [x] tessera_pdf 0.2.1: the PDF's page title, date and page numbers in
      the cell text colour, so the standard style's PDF has the same
      green headers as the other formats; the light PDF variant is gone
      (2026-10-11).
- [x] Store listing texts in all 14 languages (`store/listing/`): the
      English master reviewed by the owner (American English), 13
      translations with the app's own terms, every store's fields within
      its limits (`test/store_listing_test.dart`) (2026-10-10).
- [x] Privacy policy (`store/privacy/index.html`, English and Hungarian)
      published at `https://nagylzs.eu/tessera-studio/privacy/`, checked
      identical to the repository's (2026-10-10).
- [x] "Tessera snapshot" in the export dialog ("To reopen in Tessera
      Studio"): the facts with the pivot and expanded groups in one
      `.tsnp`, named like the source, which reopens as it was
      (2026-10-09).
- [x] Failure page for a file that was read but cannot be opened: what
      went wrong in words (not UTF-8, damaged, syntax error, empty,
      headings only, other), the technical detail folded away, the rows
      read before an import error, "Open another file…", "Schema…" on
      the cube page; over the previous document, which close returns
      to (2026-10-09).
- [x] CI: analyze, format, tests and unsigned builds of all six
      platforms on every push (GitHub's Windows and macOS runners for
      those); downloadable builds for tags and manual runs; iOS and
      macOS folders added for it (2026-10-09).
- [x] About in the overflow menu: version and build, copyright and
      licence, the "free and ad-free, forever" promise, links to the
      tessera guide and the source, the licences page with Noto Sans
      (2026-10-09).
- [x] Grid styles: "Grid style…" in the menu with six styles (standard,
      spreadsheet, gradient, hue levels, high contrast, compact), each
      with a matching export theme the exports follow; remembered;
      checked in light and dark (2026-10-09).
- [x] The pivot is remembered per source structure (spec, expanded
      groups, shown aggregates; `LayoutStore`), so a known file opens on
      last time's pivot without the schema page; the banner says so and
      offers "Default pivot" (2026-10-09).
- [x] Export: Share (phones, tablets) or Save as… opens a dialog with
      the cube in every format tessera writes (xlsx, ods, html, svg,
      pdf, csv, json, jsonl; the aggregates the grid shows) and the
      facts as a table (xlsx, ods, csv, jsonl); `FilePicker.saveFile`
      and `share_plus`; the tessera green theme; Noto Sans embedded in
      the PDF (2026-10-09).
- [x] Full screen on phones, like a video player: in the grid-alone
      layout a finger tap on a value hides the app bar and the system
      bars (sticky immersive), the next tap or back brings them back;
      the grid keeps its scroll position (2026-10-09).
- [x] Cube page: import in an isolate with progress and report, axis
      and aggregate editors, filter, `CubeView`, current-cell line;
      editors inline from 840 dp or in a bottom sheet below, switchable
      from the overflow menu and persisted (2026-09-15).
- [x] Overflow menu on every app bar with Language… and Theme… dialogs
      (system / light / dark; system + the 14 languages by endonym),
      persisted, system default for both (2026-09-15).
- [x] Drag and drop a file onto the home screen (Windows, Linux, web)
      with a highlight while dragging (2026-09-15).
- [x] "Open from clipboard": a URL, a file path or URL, or tabular text
      (cells from a spreadsheet, CSV text); disabled while the clipboard
      is empty. Formats are also detected from a URL's
      Content-Disposition and Content-Type and from the bytes (snapshot
      magic, zip contents, JSON, delimited text with a sniffed
      delimiter), so semicolon CSVs and extension-less downloads open
      (2026-09-15).
- [x] Schema page with the column editor, and schema edits remembered
      per source structure (`Schema.structureKey` in tessera) and
      restored automatically with a banner (2026-09-15).
- [x] Home screen with the logo and the "Open file…" picker (2026-09-15).
- [x] Command-line argument (path or URL) with progress (2026-09-15).
- [x] Android "Open with…" and share sheet through a hand-written
      channel, verified on a device (2026-09-15).
