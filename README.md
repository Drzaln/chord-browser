# Chord Browser

<img src="docs/branding/chord-icon-1024.png" alt="Chord Browser icon" width="120" align="right" />

A native macOS browser built in Swift on top of `WKWebView`. It borrows **Arc's
interaction model** — Spaces, a fuzzy command bar, ephemeral tabs, a sidebar tab
list — while running on **Apple's own WebKit engine** rather than a bundled
Chromium. The goal is a personal, fast, memory-disciplined Arc replacement that
stays on the platform's rails.

The name plays on the geometry in the icon: a straight **chord** cutting across a
circle. Brand assets and colors are in [docs/branding/](docs/branding/BRANDING.md).

> **Status:** all spec milestones (M1–M7) plus native content blocking are
> shipped on `main` and verified live, along with a run of post-spec additions
> (multiple windows, folders, per-site permissions, notifications, YouTube ad
> skipping, a built-in password vault, user-renamed tabs, swipe-to-close,
> Arc-style split closing with pane-level reopen, web geolocation,
> self-updates from GitHub releases, an Arc-style Ctrl+Tab
> most-recently-used tab switcher, and closing a tab returns to the
> previously active tab rather than a positional neighbour).
> 681 tests pass; schema is at v14; `./scripts/prepush.sh` is green.
> See [CHECKPOINT.md](CHECKPOINT.md) for the detailed state and
> [BROWSER_SPEC.md](BROWSER_SPEC.md) for the full specification.

> 📖 **New here? Read the [User Guide](docs/USER_GUIDE.md)** — keyboard shortcuts,
> the command bar, Spaces, split view, extensions, and content blocking.

---

## Features

- **Browsing** — a sidebar with a flat tab list, one `WKWebView` per tab,
  favicons/titles, and process-termination recovery.
- **Multiple windows** — `Cmd+N`. Sidebar, active Space, selection, and find are
  per window; tabs, Spaces, and folders are shared. Tabs drag between windows
  (with a confirm when the move crosses Spaces and therefore cookie stores), and
  each window's Space/tab is persisted and restored.
- **`window.open()` / `target="_blank"` popups** — new windows open as tabs, but
  as *real* popup web views: the page keeps its `window.open()` reference and
  `window.close()` actually closes the tab. That is what makes OAuth logins work
  — e.g. **"Continue with Google" on shopee.co.id** hands the login back and the
  popup tab closes itself instead of lingering
  ([ADR 018](docs/adr/018-window-open-popups-are-real-web-views.md)).
- **Spaces** — isolated browsing contexts, each with its own
  `WKWebsiteDataStore`, so two Google accounts stay logged in simultaneously in
  two Spaces. Gradient theming per Space, `Cmd+1…9` to switch.
- **Command bar** — `Cmd+T` panel with fuzzy ranking over tabs and history, and a
  URL/search fallback pinned to the top so Return always acts on what you typed.
- **Ephemeral tabs** — auto-sweep timer with archive. **Closing a tab returns
  to the previously active tab** (the one you were on before it), like Chrome,
  Firefox, and Arc — not a positional neighbour; open a tab from a page, close
  it, and you land back where you were. With no earlier tab to return to, the
  window goes blank and the command bar opens, as for Pinned tabs.
- **Favourites & Pinned tabs** — three tab tiers: a Favourites icon grid, a
  collapsible Pinned-tabs list (both sweep-exempt and homed at the URL they were
  pinned at — double-click/click to return, "Set Current Page as Pinned URL" to
  re-home), and ephemeral tabs. Closing a favourite or Pinned tab unloads it but
  keeps the sidebar entry and its favicon; with nothing left to focus the window
  goes blank (like Arc) and the command bar opens for an instant destination.
- **Liquid Glass** — on macOS 26 the sidebar and the blank window render with
  Apple's Liquid Glass material (`.glassEffect`); earlier macOS keeps the
  frosted `.ultraThinMaterial` look.
- **Picture-in-Picture** — `View ▸ Enter/Exit Picture in Picture`
  (`Cmd+Ctrl+P`) floats the active page's video into a native macOS PiP window.
  App-driven (the only PiP path a macOS `WKWebView` exposes), so it works even
  where YouTube's own right-click PiP item is disabled.
- **Session restore** — `interactionState` persistence; a force-quit relaunch
  restores everything, including scroll and form state.
- **Downloads** — `WKDownload` handling with progress UI.
- **Split view + Little Chord** — multi-pane tabs and a floating quick-open panel
  (shared with Peek; resizable and size-remembered). Closing a split tab (Cmd+W,
  close button, or swipe) closes only the focused pane, Arc-style; Cmd+Shift+T
  reopens a closed pane at its previous position.
- **Polish** — swipe-driven Space switching, cross-section drag-and-drop,
  find-in-page, print, and PDF viewing.
- **Swipe-to-close** — the "undo page" swipe (a two-finger rightward drag) on a
  page with **no back history** closes the tab — or the Little Chord panel, if
  that's what you're swiping on. On a split tab it closes the swiped pane only.
  WebKit's own back-swipe is untouched when there
  *is* history. Toggleable in **Settings → General → Gestures**.
- **Frosted-glass chrome** — the sidebar and border frame are `.ultraThinMaterial`
  over the Space tint, blurring the desktop behind a non-opaque window; the web
  card stays opaque.
- **Extensions** — a `WKWebExtension` host with a `.crx`/`.xpi` unpack helper and
  popover surfacing. Install, enable per Space, and uninstall from **Settings**.
  Bundles are **signature-verified at install** (CRX2/CRX3); unsigned or
  unknown-signer ones still install but are flagged with a warning (ADR 017).
  Each bundle gets Chrome's id and `chrome-extension://<id>/` origin, an
  unpacked copy for Chord's compatibility shim, and the full Search-derived
  Chrome API shim (offscreen, bookmarks, history, downloads, folders-as-tab-
  groups, side-panel fallback, scripting, native messaging, extension screen
  recording through `desktopCapture` with a recording pill and Stop, sounds
  from offscreen documents, and more). Script errors an extension throws
  show under it in Settings. The
  Store links and ids can be installed from Settings through the public CRX
  endpoint; the store page's own Add button is still a later slice. Extension
  gaps are tracked as M9 in CHECKPOINT.md.
- **Background tabs and battery** — hidden tabs keep running by default
  (Settings → General → Background Tabs can suspend them, as Safari does,
  but on macOS 27 a suspended tab can keep the window drawing; see
  `docs/perf/`). Hidden tabs' timers slow down the longer they stay hidden,
  extension workers woken on a cycle are held instead of relaunched, and
  Speedometer 3.1 scores on par with Safari (51.9 against 47.9, macOS 27.2).
- **History** (`Cmd+Y`) — a searchable, **per-Space** window of visited pages
  grouped by day, with per-entry and multi-select delete, open-in-new-tab, and
  clear. Each Space keeps its own history, matching its isolated data store.
- **Folders** — group tabs in the sidebar into collapsible, renamable folders;
  foldered tabs are exempt from the auto-archive sweep.
- **Bookmark import** — **File → Import Bookmarks…** reads the Netscape-format
  HTML every browser exports, shows a dry-run count, then adds root-level
  bookmarks as Pinned tabs and folders as sidebar folders. Only `http(s)` URLs
  are kept; repeating an import adds nothing twice.
- **Import from Arc** — `File ▸ Import from Arc…` reads Arc's
  `StorableSidebar.json` from the data folder you pick. Each Arc Space becomes a
  Chord Space (matched by name on re-import), Arc's Pinned list becomes Chord's
  Pinned tabs homed at their Arc URLs, top apps become favourites, and Arc
  folders become Chord folders (nested paths flatten to `Parent / Child`). A
  dry-run count per Space comes before anything is written. http(s) only;
  passwords and cookies are never read.
- **Import passwords** — `File ▸ Import Passwords…` reads a Chromium browser's
  `Login Data` file (Chrome, Chromium, Arc, Brave, Edge, Vivaldi, Opera, Dia,
  Helium, Comet) from a private temporary copy, decrypts it with that browser's
  Safe Storage Keychain key, and writes the logins through the existing vault.
  A dry run counts imported / already present / skipped / undecryptable rows
  before anything is written; Cancel writes nothing. HTTPS-only, exact-origin,
  no overwrites, and no plaintext ever in the database or a log.
- **Peek** — click a link inside a Favourite or Pinned tab and it opens in a
  floating preview instead of navigating the protected page away; promote with
  `⌘O` or dismiss with `Esc`.
- **Per-tab mute** — a speaker toggle on any tab making noise; sticks across
  reloads and silences every pane of a split.
- **Ctrl+Tab MRU tab switcher** — Arc's most-recently-used switcher. Press
  `Ctrl+Tab` to jump to the tab you were just on (no overlay on a quick tap);
  hold `Ctrl` to show a horizontal row of the tabs you've opened this session
  (most recent first, with page thumbnails) and step with `Tab`/`Shift+Tab`,
  releasing to commit. Unopened sidebar tabs stay out of the row, like Arc.
  Switching tabs hands the page keyboard focus, so the spacebar and arrow keys
  work without a prior click into the page.
- **Configurable search, new tab & archive time** — pick the search engine
  (Google, DuckDuckGo, Bing, Brave, or a custom `%s` template), what a new tab
  opens to (blank, the search engine's home, or a specific page), and how long
  before idle tabs are archived — all from **Settings → General**.
- **Indonesian** — the interface follows the system language: English or
  Bahasa Indonesia (some dialogs are still English only).
- **Find a setting** — `Cmd+F` in Settings searches every row by name or
  synonym (`archive`, `mcp`, `camera`, `dark`) and jumps to it.
- **Default browser** — **Settings → General → Make Default** sets Chord as the
  Mac's default browser through the system prompt; local `.html` files open in a
  new tab.
- **Full-page zoom** — `Cmd+=` / `Cmd+-` / `Cmd+0` from the **View** menu, applied
  at the layout/viewport level via `WKWebView.pageZoom` and persisted globally.
- **Developer mode** — a toggle in **Settings → General** (and the **Develop**
  menu, off by default even in release) that enables WebKit's **Web Inspector**
  (right-click "Inspect Element", and **Show Web Inspector** via `Cmd+Opt+I`) and
  the **DRM Diagnostics** panel (`Cmd+Opt+D`), which reports the codecs and HDCP
  chain behind streaming quality.
- **Action toasts** — a confirmation appears top-right for actions like zoom,
  copy URL, and "open link in new tab" (tapping the latter jumps to the new tab).
- **Password vault** — saves logins, offers them back, and fills on a click.
  Metadata lives in SQLite; the password itself lives in the **macOS Keychain**,
  never in the database. Filling requires an exact origin match and a deliberate
  click — never on page load. Manage or delete anything saved in **Settings →
  Passwords**, where revealing a password is gated behind Touch ID. Design,
  threat model, and phases in
  [docs/design/password-vault.md](docs/design/password-vault.md).
- **Site permissions** — camera, microphone, location, and web notifications are
  asked for **once per site, per Space**, then remembered, and are
  reviewable/revocable in Settings
  ([ADR 014](docs/adr/014-site-permissions-asked-once-per-space.md)).
- **Web notifications** — `window.Notification` is shimmed and delivered through
  Notification Center, with click-through back to the tab. Not Web Push: the page
  must be open ([ADR 015](docs/adr/015-web-notifications-by-shim.md)).
- **Web geolocation** — `navigator.geolocation` works for Google Maps, Apple Maps,
  etc. macOS WKWebView ships no CoreLocation provider (the WebKit one is iOS-only,
  so the native permission delegate never fires), so the page API is shimmed and
  served from the host's own `CLLocationManager` — ask-once per site per Space,
  then the OS TCC prompt. `watchPosition` polls in-page.
- **Screen-share awareness** — a "this page is sharing your screen" banner with a
  working Stop, plus Presentation mode (`Cmd+Ctrl+S`) for clean window sharing.
  Tab capture does not exist on WebKit
  ([ADR 012](docs/adr/012-screen-share-awareness-without-tab-capture.md)).
- **YouTube ad skipping** — a built-in script skips and fast-forwards YouTube and
  YouTube Music video ads and hides their static ad surfaces. Best-effort, and
  deliberately not an extension
  ([ADR 013](docs/adr/013-youtube-ad-blocking-by-user-script.md)). Kept current
  by a recurring selector-compatibility check (see
  [.agents/skills/chord-browser-youtube-ads](.agents/skills/chord-browser-youtube-ads/SKILL.md)).
- **User-Agent control** — Default / Chrome / Firefox / Safari-iPhone or a custom
  string from **Settings → General**, plus **per-domain override rules** (e.g.
  force `meet.google.com` back to Default), for the occasional site that sniffs.
- **Routing rules** — send a site's links to the Space they belong in
  (**Settings → Sites**): host pattern → Space, subdomains included. External
  launches land there and are shown; ⌘-clicked links are queued there in the
  background. Split, Peek, and private windows still win
  ([ADR 023](docs/adr/023-routing-rules-decide-the-space.md)).
- **Site overrides** — per-site CSS, JavaScript, and click-to-hide elements
  (**Settings → Sites**). Hiding is a stylesheet, so it survives a page's own
  re-renders; changes apply on the next load
  ([ADR 024](docs/adr/024-site-overrides-are-generated-css.md)).
- **Local agents (MCP)** — Chord is an MCP server for AI agents on the same Mac,
  such as Claude Code (**Settings → Agents**, off by default). Each Space is
  Off, Read or Read & Act; private Spaces are never shared. Read lists tabs,
  reads page text and takes screenshots; Read & Act adds opening, navigating,
  clicking, typing and scrolling, with a confirmation sheet before sign-ins,
  POST forms and anything labelled like buying, sending or deleting. Running an
  agent's own JavaScript is a separate switch and asks on every run. The agent
  starts Chord's own executable with `--mcp-stdio`, which bridges to a
  user-only Unix socket; there is no network listener
  ([ADR 027](docs/adr/027-local-mcp-server.md)).
- **Settings** (`Cmd+,`) — General preferences, clear browsing data (cache,
  cookies, site storage, history) across every Space, per-site permission
  management, extensions, and updates.
- **Self-updates** — **Settings → Updates** checks the GitHub releases page
  (`Drzaln/chord-browser`), compares the latest tag against the installed
  version (SemVer), and — when a click confirms — downloads the zip, extracts
  it, and swaps the new `.app` into `/Applications`. Everything is manual: the
  check runs on open, but nothing downloads without a **Download & Install**
  click, and relaunching waits for the old instance to quit so session state is
  flushed first ([ADR 021](docs/adr/021-github-release-self-updater.md)).
- **Offline Space Impact** — a failed load with no network shows an endless,
  procedural side-scrolling shooter in the spirit of Nokia's *Space Impact*
  instead of a blank page. Waves draw from an enemy pool and formations that
  unlock as difficulty climbs from **EASY** to **ULTRA** (and keeps going), with
  a boss of a random attack pattern each wave. Arrows/WASD fly, `Space` fires,
  `X` uses the homing-missile/laser/wall special. Pickups grant lives, special
  refills, and **gun upgrades** — an 8-step ladder from single up to a piercing
  rapid fan, lost a step when you're hit). A **Try again** button retries the
  site. It also opens on demand at `chord-offline://no-internet`.
- **An error page for loads that fail** — a wrong domain, a refused connection,
  a timeout or a certificate that does not hold shows a page that names the
  site and the reason, with **Try Again**. The address field keeps the address
  you asked for, and a failed load is not written to history. Certificate
  errors cannot be bypassed.
- **Link destinations** — pointing at a link shows where it goes at the bottom
  of the pane, read from the link itself rather than its text.
- **Native content blocking** — see below.

### Content blocking

Blocking is **on by default** and native — it compiles EasyList + EasyPrivacy
into `WKContentRuleList`s, caches the compiled lists on disk, and refreshes them
weekly. Because the compiled list is a shared, immutable WebKit object, attaching
it to every view costs almost nothing and adds no measurable idle CPU.

Both **network** filtering (drop tracker/ad requests) and **cosmetic** filtering
(hide ad elements via `css-display-none`) are supported. Standard CSS `:has()`
container-hiding rules are honoured — verified end-to-end against WebKit — which
recovers hundreds of EasyList element-hiding rules that hide the wrapper _around_
an ad.

**What it cannot do (by design):** `WKContentRuleList` cannot run scriptlets, so
first-party-served video ads — most notably **YouTube's** — are _not_ blockable
through this path. Defeating those requires runtime JavaScript injection, which is
a different engine entirely (this is how Brave and uBlock Origin do it) and is
out of scope for the native approach. Proprietary procedural cosmetic filters
(`:upward`, `:xpath`, `:-abp-`, …) are likewise dropped rather than mis-applied.

**Why a Chrome ad blocker (AdBlock, uBlock Origin) can't stand in for this:**
Chromium browsers (Arc, Brave, Chrome) and Orion (WebKit, but with a custom
extension runtime Kagi built) can run those extensions with full request-blocking
and scriptlet injection. This browser uses WebKit + Apple's `WKWebExtension`,
which caps blocking rules (~50k, below AdBlock's ~63k) and offers no
request-blocking or scriptlet injection — so those extensions can't block here.
The built-in blocker above is the intended path. Full analysis and future options
are in [CHECKPOINT.md](CHECKPOINT.md) ("Ad-blocking & YouTube") and the
[User Guide](docs/USER_GUIDE.md#content-blocking).

### Known platform limits

These are properties of WebKit-without-Safari-entitlements, not bugs, and each is
recorded where it was diagnosed so it is not re-litigated:

- **No hardware AV1.** macOS gives the AV1 hardware-decode path to Safari, so
  `mediaCapabilities` reports AV1 as not power-efficient here and sites serve VP9
  (YouTube) or a softer ladder (Meta Reels). Everything else decodes in hardware.
  The `Cmd+Ctrl+P` debug overlay reports per-codec `hw`/`sw`/`no` so this can be
  re-checked on a future macOS.
- **No Web Push.** Notifications work while the page is open; background delivery
  needs Safari-gated APNs (ADR 015).
- **No tab capture.** Screen sharing offers screen and window, never "this tab"
  (ADR 012).
- **No first-party video-ad blocking through content rules** — see above; the
  YouTube case is handled by its own script (ADR 013).
- **No system passkeys.** A plain `WKWebView` reports no platform authenticator,
  and the native path needs the browser public-key-credential entitlement (a
  paid Apple membership). Passkeys kept in a password-manager extension's vault
  do work: Bitwarden registers and signs in with its own.
- **Password-manager extensions are Bitwarden-verified only.** Bitwarden works
  end to end (login, autofill and its inline menu, vault passkeys, Touch ID
  unlock through its desktop app); other managers are untested.

---

## Requirements

- **macOS 15.4** or later (the deployment target).
- **Xcode 16+** with the macOS SDK.
- A Swift toolchain (bundled with Xcode).

No third-party runtime beyond the Swift packages resolved automatically
([GRDB](https://github.com/groue/GRDB.swift) for persistence).

---

## Building and running

### In Xcode

```bash
open Chord.xcodeproj
```

Select the **Chord** scheme and run (`Cmd+R`).

### From the command line

Build and test the packages, then build the app:

```bash
./scripts/prepush.sh
```

This is the local CI gate ([BROWSER_SPEC §7.6](BROWSER_SPEC.md)): it builds every
package with **warnings-as-errors**, runs the full test suite, and builds the app.
Run it before every push.

To build or test just the Swift packages:

```bash
swift build --package-path Packages -Xswiftc -warnings-as-errors
swift test  --package-path Packages
```

The app is signed with the Apple Development identity
(`DEVELOPMENT_TEAM = 74XUPW85K2`) — **not** ad-hoc — so the code signature is
stable across rebuilds and macOS TCC / Keychain permissions survive a rebuild.
The camera/mic device entitlements live in `ChordApp/Chord.entitlements` even
though the app is unsandboxed: WebKit's WebContent child process derives its
sandbox from those host entitlements, so without them `getUserMedia` is denied
before the OS prompt ever appears (2026-08-20).
`com.apple.security.personal-information.location` plays the same role for
`navigator.geolocation`, letting the WebContent child reach CoreLocation
(2026-08-22).

> **Note:** `swift test` runs **unsandboxed**, so anything entitlement-dependent
> (data-store isolation, downloads to protected locations) must be verified
> against the real app, not the package tests.

### Resetting to a clean profile

Chord is unsandboxed (direct/notarized distribution, not the Mac App Store), so
user state (cookies, Spaces, tabs, history, extensions, caches, preferences)
lives in the real Application Support folder. To wipe it and start fresh — e.g.
before using a Release build daily:

```bash
scripts/reset-data.sh
```

It quits the app and prompts before deleting. Flags: `--yes` skips the prompt,
`--build` also clears `DerivedData`/`Packages/.build`. Irreversible.

The data lives in `~/Library/Application Support/Chord` (plus `~/Library/WebKit`
and the preferences plist). A leftover sandbox container from an older sandboxed
build is also cleared.

### Releasing

Push a `v*` tag and `.github/workflows/release.yml` does the rest: builds the
Release configuration on a macOS runner, fails if the tag doesn't match the
app's `CFBundleShortVersionString`, packages `Chord.zip` (same `Chord/Chord.app`
layout), and creates the GitHub Release — which is what the built-in updater
(ADR 021) reads. Signing is stable when the `MACOS_CERTIFICATE_BASE64` /
`MACOS_CERTIFICATE_PASSWORD` secrets are set (your Apple Development `.p12`),
otherwise ad-hoc.

```bash
./scripts/prepush.sh          # gate first
git tag v1.4.0 && git push origin v1.4.0
```

---

## Project layout

```
ChordApp/            The macOS app target (AppDelegate, entitlements, Info.plist)
Chord.xcodeproj/     Xcode project wrapping the app + Swift packages
Packages/              All logic, as a Swift package (ChordPackages)
  Sources/
    ChordCore/         Value types, no WebKit — models, converters, ranking
    ChordPersistence/  GRDB-backed storage (history, tabs, spaces)
    ChordEngine/       The WebKit-importing layer (WKWebView, content blocking)
    ChordExtensions/   WKWebExtension host + .crx unpack + prepared shim bundle
    ChordCrypto/       Security/CryptoKit — Chrome ids + extension signature verification
    ChordUpdater/      GitHub-release self-updater (check, download, install)
    ChordSecrets/      Keychain + LocalAuthentication for the password vault
    ChordMCP/          Local MCP server — JSON-RPC over a Unix socket, stdio bridge
    ChordLogging/      The one logging sink (os.Logger + rotating file)
    ChordStore/        App state store
    ChordUI/           SwiftUI views
  Tests/                 One test suite per source module
scripts/               prepush.sh (local CI), soak.sh (memory soak harness)
docs/adr/              Architecture Decision Records
docs/design/           Long-form design proposals (password vault, cross-device sync)
BROWSER_SPEC.md        The full specification (read this first)
CHECKPOINT.md          Living status log, updated with the work it describes
SMOKE.md               Manual smoke-test checklists and soak measurements
THIRD_PARTY_NOTICES.md Licenses for adapted third-party code
```

**Architectural rule:** WebKit is imported only inside `ChordEngine` (and the
extension/UI layers that need it). Compiled `WKContentRuleList`s and `WKWebView`s
never leak above the engine boundary — everything above it works in plain value
types. See [BROWSER_SPEC §3](BROWSER_SPEC.md) and [docs/adr/](docs/adr).

---

## Development notes

This project follows a strict set of working agreements
([BROWSER_SPEC §11](BROWSER_SPEC.md)). The load-bearing ones:

- **Never invent WebKit API.** Check the SDK headers before assuming a symbol or
  signature exists; report when something does not exist rather than guessing.
- **Verify UI work by driving the real app**, not by reasoning about it.
- **Before trusting a regression test, watch it fail against the bug** it claims
  to cover, then put the fix back.
- **No performance debt carried forward** — every milestone is gated on
  [§6](BROWSER_SPEC.md)'s memory and CPU budgets via a 30-minute soak.
- **Stay in scope** — no features outside the current milestone without asking.

---

## License

Copyright © 2026 Doddy Rizal Novianto.

**Source-available, all rights reserved.** This repository is public so the code
can be read and studied, but no license is currently granted: you may not reuse,
redistribute, or modify any part of it. If you would like to use any part of it,
please open an issue or contact the author first. A permissive open-source
license may be added later.
