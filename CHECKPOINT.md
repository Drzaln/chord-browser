# Checkpoint

Living handoff document. **Update it in the same commit as the work it
describes** — a stale checkpoint is worse than none, because the next agent will
believe it.

Read [BROWSER_SPEC.md](BROWSER_SPEC.md) first. It is the contract; this file is
only the current position within it.

---

## Status

|                                  |                                                                                                                                                                                                   |
| -------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Completed**                    | M1 Browse, M2 Spaces, M3 Command bar, M4 Session restore + downloads, M5 Split view + Little Chord, M6 Polish                                                                                       |
| **Completed (M7)**               | **M7 Extensions** — 7.1–7.6 all done and **VERIFIED LIVE**                                                                                                                                        |
| **Completed (M8 foundation)**    | Chrome ids + `chrome-extension://` origin, prepared bundle + narrow `chrome.offscreen` shim, native messaging, worker recovery. **Not** Chrome Web Store or the full API shim — see the dated M8 section at the end. |
| **In progress (M9)**            | Full Search JS shim active, native bridge core + data service, bookmarks store, folders-as-tabGroups, side-panel fallback. Store install, popup/capture/identity/sockets, permission UI and real-extension matrix remain. See the dated M9 section at the end. |
| **Completed (content blocking)** | **§4.8 — C1–C4 + chunking, all VERIFIED LIVE** (converter, compile/cache/attach, weekly refresh, full-list chunking, soak).                                                                       |
| **Shipped**                      | **Extensions and content blocking are ON by default — `FeatureFlags` deleted (§7.4).** Both always wired in `AppEnvironment.live()`. **Every spec milestone (M1–M7) + content blocking is done.** |
| **Next**                         | **Local MCP server (0mu, ADR 027): merged to `main` 2026-11-11 and released in 1.26.0; the SMOKE.md checklist is not walked yet — see the dated section at the end.** Otherwise **nothing assigned. The password vault is complete — V1–V7 all shipped and verified live** (V7, the lock, on 2026-07-31); this is a review stop point. **2026-08-20 signing fix** removed the ad-hoc rebuild keychain dialog and fixed camera/mic TCC prompts (stable Apple Development identity + the three device entitlements; see the dated section below). Design and threat model in [docs/design/password-vault.md](docs/design/password-vault.md). **2026-08-07 security pass done** (ADR 017): extension signature verification (warn-but-install, new `ChordCrypto` package), per-list content-blocker refresh, and one source of truth for the Safari UA token. Open non-spec items, none started, **ask first** (§11): per-site content-blocking whitelist / runtime disable toggle. (§9.6's per-domain UA map is **done** — 2026-08-01.) |
| **Post-M7 (non-spec)**           | Pinned tabs (three tiers, v8) · folders (v7) · per-Space history (v6) · **multiple windows + window layout (v9)** · **per-site camera/mic/notification permissions (v10, re-scoped v11)** · web notifications · YouTube ad skipping · UA setting · General settings · **password vault V1–V7 (v12, v13)** · **private windows** · **per-domain UA rules** · **extension signature verification (warn-but-install, ADR 017)** · **per-list content-blocker refresh** · **single source of truth for the Safari UA version token** (neither needs a migration) · **Arc-style Peek + resizable remembered panel** (2026-08-08; replaced the ⌘-hover preview) · **`window.open()` popups as real web views** (keep the `window.open()` reference, `window.close()` closes the tab — fixes OAuth logins like Shopee's Google button; ADR 018) · **user-renamed tabs (v14)** · **swipe-to-close with a disable flag** (2026-08-18) · **Arc-style split close + pane-level Cmd+Shift+T undo** (2026-08-21) · **engine state hygiene** (2026-08-21) · **web geolocation** (2026-08-22) · **self-updates from GitHub releases** (ADR 021, 2026-08-22) · **Arc-style Ctrl+Tab MRU tab switcher + page thumbnails** (2026-08-23) · **closing a tab returns to the previously active tab** (2026-08-26) · **Developer mode (Web Inspector) + page zoom + DRM Diagnostics + action toasts** (2026-08-27, 1.7.0) · **UA token bumped to Safari 26.6** (2026-08-27) · **close-MRU blank end + Liquid Glass** (2026-09-08, 1.9.0) · **Picture-in-Picture** (2026-09-10, 1.10.0) · **content blocker compiles one list per source so `@@` exceptions work** (2026-09-10, 1.10.1) · **swipe-to-close yields to canvas apps (Sheets, Figma) and horizontally-scrollable content** (2026-09-17) · **command bar leads with up to two matching open tabs ("Switch to Tab"), URL/search fallback below them — Arc order** (2026-09-17) · **command bar scoped to the active Space** (2026-09-17) · **command bar tinted with the active Space gradient** (2026-09-17) · **offline endless Space Impact** (procedural waves, EASY→ULTRA difficulty, `chord-offline://` scheme + `OfflineGamePage`, 2026-10-08) · **routing rules + site overrides** (host→Space routing; per-site CSS/JS/click-to-hide; Settings → Sites; ADR 023 + ADR 024, 2026-10-23). See §4.9 of the spec and the dated sections below. |
| **Branch**                       | `main` — single branch, linear history, one commit per milestone                                                                                                                                  |
| **Tests**                        | **1,264 passing** (`scripts/prepush.sh`, per target, 196 suites), measured 2026-11-12                                                                |
| **Schema**                       | **v15** — … `v12_credentials`, `v13_credential_never_save`, `v14_tab_custom_title`, `v15_window_blank_spaces`                                                                                                      |

**File inputs work (2026-12-16).** WebKit on macOS shows no picker of its own:
without `webView(_:runOpenPanelWith:initiatedByFrame:completionHandler:)` on
the UI delegate a file input click behaves as Cancel, so LocalSend, Instagram
web uploads and every other `<input type="file">` did nothing.
`NavigationCoordinator` now forwards the request to `FileUploadPanel`, which
maps `WKOpenPanelParameters` (multiple selection; `webkitdirectory` asks for a
folder, not a file) to an `NSOpenPanel` sheet on the pane's window, with an
app-modal fallback when the view has no window. `FileUploadPanelTests` pins the
delegate selector and the panel configuration.

**Cross-device sync accepted (2026-12-12).** No code yet. [ADR 029](docs/adr/029-cross-device-sync.md)
and [docs/design/cross-device-sync.md](docs/design/cross-device-sync.md) define an
opt-in, zero-server sync for non-private Spaces, folders, pinned/favourite
single-pane tabs and history, exchanged as an encrypted `.mhsync` file first and
over Tailscale/LAN second. Cookies/sessions, credentials, settings, permissions,
extensions and ephemeral tabs never sync. Implementation is broken into epic
`webkit-arc-like-browser-2c0`; start with `2c0.2` (core), not a whole-profile
copy.

**Routing rules and site overrides (2026-10-23).** Two per-site tools in
**Settings → Sites**, both non-spec and user-requested, with their own ADRs.

*Routing rules* (`RouteRule`, `RouteRules`, `TabStore+Sites.swift`; ADR 023) send
a site's links to the Space they belong in. A rule is host pattern → Space
(longest suffix wins, subdomains covered, dot required, same `DomainRules`
matcher as the UA/referrer maps), with a `routesNewTabs` switch so a rule can
apply to external launches only. Two callers consult one function,
`TabStore.spaceID(forRouted:kind:in:)`: `AppDelegate.application(_:open:)` now
goes through `store.openExternally`, and `paneRequestedBackgroundTab` goes through
`openRoutedBackgroundTab`. An external launch **switches** to the Space and
selects the tab (a link the user asked the system to open has to be visible); a
⌘-click appends the tab there in the background and shows an actionable toast
("Opened in Work"). Split, Peek, private windows, and an explicit Space switch
all beat a rule; private windows ignore rules entirely. `window.open()` popups
are deliberately not routed — their web view is created from the opener's
configuration and belongs to that Space's data store. Rules persist in
`UserDefaults` (`prefs.routeRules`, like the per-domain UA map), a rule for a
deleted Space is inert, and Space deletion removes its rules. `insertTab` grew an
explicit `spaceID` parameter for the routed-open path; `selecting: true` with a
different Space switches the window first.

*Site overrides* (`SiteOverride`, `SiteOverrides`, `SiteOverrideInjector`,
`SiteOverridePicker`; ADR 024) are per-site CSS, JS, and click-to-hide selectors.
Hiding compiles to a stylesheet (`display: none !important`) rather than a
MutationObserver, so it survives SPA re-renders for free. Host-guarded
`WKUserScript`s are installed only when at least one override is enabled — one
stylesheet script plus one script per override with JS, so a syntax error in a
user script cannot take the CSS down with it. User JS is inlined (not `eval`'d,
which page CSP would block) and wrapped in try/catch. Because `WKUserContentController` has no public
`removeUserScript`, edits reinstall the script set via
`installUserScripts(on:)` — handlers are untouched, and pages pick the change up
on their next load, which the editor states. The picker is `evaluateJavaScript`'d
into the live document (a document-start script would not run on the page already
open), draws its own highlight, writes the shortest selector it can (id →
`data-*`/`aria-*` → bounded `nth-of-type` path), and is main-frame only. A pick
that lands on another site is refused. Edits save explicitly (Save button) rather
than per keystroke, since each save rebuilds the script on every live view.
Persistence: `prefs.siteOverrides`. No migration — both are choices, not
schema-bound data, so the schema stays **v15**.

Tests: `RouteRuleTests`, `SiteOverrideTests` (ChordCore), `SiteRoutingStoreTests`,
`SiteOverrideStoreTests`, `SiteOverrideInjectorTests` (17 new).

**Offline Space Impact easter egg (2026-10-08).** When a navigation fails
because the machine has no network (`NSURLErrorNotConnectedToInternet` or
`NSURLErrorNetworkConnectionLost`), the pane shows a small side-scrolling
shooter in the spirit of Nokia's *Space Impact* instead of a blank page
(non-spec: user-requested). It is **endless and procedural**: waves are generated
from a type pool that unlocks as difficulty rises (drone → wave/zig → tank →
shooter → spinner/diver/bomber) and a random formation (single/column/diagonal/
pincer/swarm), with a boss of a random attack pattern at the end of each wave.
A single smooth difficulty dial — `(wave-1) + progress-through-wave` — ramps
speed, HP, fire rate, bullet speed, spawn rate, group size, and boss stats from
**EASY** through **NORMAL / HARD / EXPERT** to **ULTRA** and keeps climbing past
it, so it is infinitely replayable and never hits a ceiling. The classic
specials (homing missile / laser / wall) and power-ups return — extra lives,
special refills, and a **gun upgrade** that walks the normal gun through 8 levels
(single → double → triple → quad → quint fan → rapid → piercing fan → full
pierce, losing a step on a hit, never below single) — all drawn as vectors on
`<canvas>` with no external assets. The page is served through a private
`chord-offline://` scheme (`OfflineGamePage` +
`OfflineGameSchemeHandler` in `ChordEngine`), so it never enters history, never
runs under a site's origin, and is recognisable by URL when the engine decides
what a reload means. The failed URL rides along as a query item, so the page's
**Try again** button — and `⌘R`, via `WebKitEngine.reload`, which sees the
`chord-offline` scheme — both retry the real site. `handleSnapshot` deliberately
never records the game as a pane's last-known URL, so a reload or crash-recovery
targets the site, not the game. The scheme handler is re-asserted on each copied
configuration (guarded — a popup config copied from a live view already carries
it, and double-registration is an exception). Typing `chord-offline://no-internet`
opens the game directly. Covered by `OfflineGamePageTests` +
`OfflineGameE2ETests` (the scheme serves through a real `WKWebView`; the page's
script initialises and starts; a reload retries the target). **1.17.1 fix:** the
piercing-round refactor had reordered the bullet-vs-enemy check so non-piercing
bullets damaged but never killed; normal bullets kill again (verified headlessly
with specials disabled).

**Self-updates from GitHub releases (2026-08-22).** A built-in updater
(non-spec: user-requested) keeps the app current without a browser download.
**Settings → Updates** shows the installed version and checks on open; if the
latest tag outranks the installed version (SemVer, `v` prefix tolerated,
prereleases never offered) it offers **Download & Install**, which downloads
the zip, extracts it with `ditto` (preserves the bundle's
symlinks/permissions), and swaps the `.app` into `/Applications` — replacing a
running app is safe on macOS, and the quarantine attribute is stripped so
Gatekeeper does not flag the update the user just asked for. Relaunch is
deferred: a detached helper waits for this process to exit (so
`applicationShouldTerminate` flushes session state) and then `open -n`s the new
app through LaunchServices.

**2026-08-22 hardening.** The version check no longer touches the GitHub REST
API — `api.github.com/releases/latest` caps unauthenticated callers at 60
requests/hour per IP, and the app hit the wall (a bare "HTTP 403", verified
`X-RateLimit-Remaining: 0`). `GitHubReleaseChecking` now follows the public web
URL `github.com/<repo>/releases/latest`, which 302-redirects to the tag page, and
reads the version from the `Location` header — no API, no limit. The zip is
fetched from the stable `releases/latest/download/<asset>` link, so the download
URL needs no version number either. Automatic checks are throttled to one per 5
minutes (explicit **Check for Updates** forces through). The relaunch helper was
also made self-healing: it sweeps stale Chord instances, waits ~5 s for its own
PID to exit, force-kills it if the async shutdown hangs, then opens the new app
— earlier versions left a second, orphaned Chord in the dock (two-dock bug, seen
on 1.4.0→1.4.1 and fixed by 1.4.3).

Everything lives in a new Foundation-only **`ChordUpdater`** package (`Version`
semver type, `GitHubRelease` decoding, `GitHubReleaseChecking` over the web
redirect, `AppInstaller`, and a `@MainActor @Observable UpdateController` that
drives the Settings UI). The UI layer alone imports AppKit, for relaunch/terminate — the
one-OS-framework-per-target rule of ADR 011 holds. Deliberately **manual**: the
check runs on open, but nothing downloads without a click and nothing is
installed without another (ADR 021). The user's installed copy (1.2.0, build 10)
matched the latest release (v1.2.0) at ship time, so the section shows "up to
date" until a newer release is published.

Tests: `ChordUpdaterTests` — `VersionTests` (parse/compare/prerelease
precedence), `GitHubReleaseTests` (payload decoding, zip-asset selection),
`UpdateControllerTests` (fake release checker: up-to-date, update, prerelease
ignored, no-release, failure). The full download→extract→install pipeline was
verified live against the real `Chord.zip` into a temp directory (not
`/Applications`) during development. **657 tests, 98 suites.**

**Releases are automated from here (2026-08-22).** `.github/workflows/release.yml`
runs on every `v*` tag push: builds the Release configuration on a `macos-26`
runner (macOS 26 SDK — required since the app uses Liquid Glass), fails if the tag doesn't match the app's `CFBundleShortVersionString`,
packages `Chord.zip` (`Chord/Chord.app`, ditto), and publishes the GitHub
Release — so the updater sees the new version the moment the tag lands. Signing
uses the developer certificate when the `MACOS_CERTIFICATE_BASE64`/
`MACOS_CERTIFICATE_PASSWORD` secrets are set (stable signature), else ad-hoc.

**User-renamed tabs (2026-08-18).** Any tab can be given its own name — right-click
a favourite, a Pinned tab, or a loose tab and choose **Rename Tab…** (non-spec:
user-requested). A page reload or a later title report never clobbers it.
Blank input clears the name and falls back to the page title. The sweep archive
carries it (`archivedTab.customTitle`), so a renamed ephemeral tab comes back
renamed after restore. Schema **v14** adds both columns; purely additive (7.2).

The name is **tab-level, not per-pane**: `renameTab` writes a nullable
`customTitle` to *every* pane and `Tab.customTitle` reads the first non-empty
one, so focusing a different half of a split never changes the sidebar name,
and a new split pane inherits it. Closing/unloading a renamed Pinned tab keeps
the name too (`unloadTab` carries `customTitle` onto the fresh home pane). The
alert is presented from `RootView` (not the sidebar) and
`WindowState.renamingTabID` holds the revealed sidebar open while it is on
screen — otherwise the auto-hiding sidebar collapsed beneath the alert and
dismissed it. Tests: `DisplayTitleTests`, `RenameTests` (store),
`SplitTests.renameIsTabLevelAcrossPanes` / `.splitPaneInheritsTabName`,
`PinnedTests.closingAPinnedTabReturnsHome`,
`MappingTests.customTitleRoundTrip`, `MigrationTests.v14AddsCustomTitle`,
`RenameAlertSidebarTests`.

**Collapsing the Pinned section keeps the active tab visible (2026-10-06).** The
Pinned header collapses its list to save vertical space, but the ephemeral list
renders only *un*Pinned tabs — so when the window was on a Pinned tab, collapsing
hid it with no highlighted row left anywhere in the sidebar. The collapsed
section now still renders the active Pinned tab's single row as a highlighted
anchor; the rest stay hidden. `PinnedList` gained an optional `tabs:` override so
`SidebarView` can pass just the selected tab.

**Switching tabs or Spaces no longer resets in-page state (2026-09-30).** An SPA
that kept its place across a switch in other browsers lost it here — an Instagram
carousel snapped back to slide 1. Root cause was laid bare with a temporary
in-page probe (now removed): `WebContentCard` swapped the selected tab's
`SplitContentView` via `.id(tab.id)`, so on a switch the outgoing `WKWebView` was
removed from the window; on return it rejoined the hierarchy at `0×0`, reported
`visible`, then fired a `resize` back to full — and SPAs re-init on that. It was
**not** an eviction or a reload (the pool kept the view, `nav start`/`didFinish`
never re-fired). Fix: the content card now keeps a **stable `ZStack` slot for
every open tab**, non-selected ones behind the selected with hit-testing off — a
switch is *covered*, not detached, so no `0×0` resize fires. Mounting is limited
to tabs whose panes already have a live view (so lazy/restored tabs stay lazy and
the pool's 12-view cap still bounds memory), and a Space another window is
showing is left to that window (one `NSView`, one superview). Spaces this window
has visited stay mounted too, so a **Space** switch is covered as well. New:
`WindowState.visitedSpaceIDs`, `TabStore.hasLiveView`, and
`TabStore.spaceActiveInOtherWindow`; `SplitContentView` gained `isParked`.
Tests: `SpaceTests.selectSpaceRecordsVisited` /
`.spaceActiveInOtherWindowDetects`.

The **Downloads popover** gets the same hold-open treatment: it is anchored to a
button in the sidebar header, so a collapsed (auto-hiding) sidebar removed the
anchor and closed it. Its presentation moved from local `@State` to
`WindowState.isDownloadsPopoverOpen`, now part of `isSidebarHeldOpen`.
Tests: `DownloadsPopoverSidebarTests`.

**A first visit to a service-worker site no longer downloads or blanks the page
(2026-09-30).** Opening `youtube.com` cold sometimes *downloaded* the page's HTML
instead of rendering it. Diagnosed from the log: the navigation failed with
`Frame load interrupted`, followed by a response policy with `main=true
canShow=false mime=nil url=nil` — a service-worker-served document, which WebKit
reports with no URL and no MIME and which `decidePolicyFor navigationResponse`
was turning into a download because `canShowMIMEType` was false. On the next
load it failed differently (`WebKitInternal` "Request canceled from preloader"),
leaving the pane blank until a manual reload. Two fixes in
`NavigationCoordinator`: (1) the response policy never auto-downloads a
**main-frame** response that has no URL or is HTML — only a named, non-HTML
response is a file to save (an explicit `Content-Disposition: attachment` still
downloads, and subresources are unchanged); (2) a transient provisional failure
(`WebKitInternal` / `WebKitErrorDomain` 102) is retried **once** per URL, which
is exactly the manual reload that always worked, done automatically.

**Right-click downloads (2026-09-30).** "Download Image" saved nothing — WebKit's
own `WKMenuItemIdentifierDownloadImage` arrived as an ordinary main-frame
navigation to the image (`shouldPerformDownload == false`), so the image
rendered instead; the response policy cannot tell that apart from opening an
image link. `ChordWebView.willOpenMenu` now takes the menu item over and starts
a real download (`webView.startDownload(using:)`) of the image URL, captured by
`ContextImageMonitor` (the same in-page `contextmenu` trick as
`ContextLinkMonitor`). `decidePolicyFor navigationAction` also returns
`.download` when `navigationAction.shouldPerformDownload` is true (helpers,
`<a download>`). A download that starts while the sidebar is collapsed — where
the toolbar's Downloads button is hidden — shows a "Downloading …" toast
(`DownloadsStore.onStarted` → `WindowState.showToast`), so the click is
acknowledged. Verified on picsum, Google Images, and Google Drive.

**Search with … searches in-app (2026-09-30).** Selected text → right-click →
"Search with Google" handed the query to the **system default browser** (Safari).
`ChordWebView.willOpenMenu` now takes that item over (id `…SearchWeb`), reads the
live selection, and routes it to `paneRequestedSearchWeb`, so the search opens in
a new tab here with the **configured** engine (`SearchEngine.queryTemplate` via
`URLInput.search`). The item is also relabelled to match the provider —
"Search with Brave" — from the engine's pushed `searchEngineName` (the store
pushes it on change and at restore, the same shape as the User-Agent setting).

**Settings sheet widened (2026-09-30).** The five-segment tab bar
(General · Passwords · Privacy & Data · Extensions · Updates) overflowed the
520-pt sheet and clipped the first and last labels; the sheet is now 660 pt wide.

**Engine state hygiene + Arc-style split close & pane undo (2026-08-21).** Three
memory/behaviour changes, verified live:

- **Closed tabs no longer leak engine state.** `engine.forget(paneID:)` (new on
  the `WebEngine` protocol) clears a pane's interaction-state cache, last-known
  URL, context-link URL, mute flag, and pending sleep-timer work item. It is
  called on every true-close path — ephemeral `closeTab`, `closePane`, the sweep,
  `deleteSpace`, private-session teardown, Little Chord discard — but **never** on
  `unloadTab`/`moveTab`, where the cached state is what lets a favourite/pinned
  tab revive without a reload. Before this, every closed tab's `interactionState`
  blob stayed parked in `WebKitEngine.interactionStates` for the life of the
  process (real, silent RAM growth).
- **Interaction-state cache is LRU-capped at 20.** `interactionStates` now keeps
  only the 20 newest blobs in memory. The persistence layer is restore's source
  of truth (written on deactivation, §6.5), so a dropped entry costs a disk read
  on revive, never a reload.
- **`tearDown` releases the media pipeline.** `closeAllMediaPresentations()` now
  runs before the JS pause/flush in `LiveWebView.tearDown()`, so closing a tab
  with media (Meet, YouTube) actually releases its AVPlayer/audio buffers instead
  of relying on the page-side flush alone.
- **Arc-style split close.** `closeTab` on a split tab (Cmd+W, close button,
  swipe) closes only the **focused pane**, leaving the rest — Arc behaviour. The
  whole-tab close was split into `closeTabRemovingEveryPane`, which drag-to-split
  still uses for its source tab (a source is *moved*, so it must go entirely even
  if it was itself a split). See ADR 020.
- **Pane-level Cmd+Shift+T undo.** `recentlyClosed` is now a unified stack of
  `RecentlyClosed` (`.tab` or `.pane`). Closing a pane records the pane, its tab,
  and its position; Cmd+Shift+T re-inserts it at that position and re-focuses it.
  The pane is captured **before** eviction — `tearDown()` navigates the view to
  `about:blank`, whose KVO snapshot would otherwise overwrite the recorded URL
  and make the reopened pane come back blank (found via a real-engine E2E test).
  Private panes are never recorded (store-wide rule, same as tabs).

Tests: `SplitTests` (pane-close-on-`closeTab`, swipe-on-split, reopen-restores-
position, LIFO across pane+tab closes), `SplitViewE2ETests.reopenClosedPaneReloadsURL`,
`WebViewPoolTests`/engine tests for the LRU cap and `forget`. **633 tests, 94
suites.**

**2026-08-21 follow-up (same session).** The debug overlay (Cmd+Ctrl+P) now shows
`interaction blobs` (cached interaction-state count vs. the 20 cap) and
`forgotten panes` (running `forget` count), so the state-hygiene fixes are
observable while testing — engine `interactionStateDiagnostics()` → store → overlay
(DEBUG-only). The 30-minute soak was re-run (see SMOKE.md): **app process flat at
65 MB** over the run (state hygiene holds); the WebKit-helper total grows only
during active Space switching and plateaus when idle — WebKit's process-reuse
cache, not an app leak (the private-SPI kill that would address it was explicitly
skipped). Also fixed `scripts/soak.sh`: its data path still pointed at the old
sandbox container (empty since the app went unsandboxed) and its `restore()`
used `cp` instead of `.backup` — both corrected.

**Swipe-to-close — the "undo page" swipe closes a tab with no history (2026-08-18).**
The two-finger rightward swipe that would normally go back now does something when
there is nothing to go back to: it closes the tab — or the **Little Chord**
panel, if that is what is being swiped. WebKit's native
`allowsBackForwardNavigationGestures` is untouched, so a page *with* history still
gets WebKit's interactive back-swipe; WebKit gives no callback for "swiped but
could not go back", so `BackSwipeMonitor` (Engine) observes the same
`.scrollWheel` stream WebKit's gesture consumes and fires only when a committed
rightward swipe ends on a pane whose `canGoBack` was **false at the start of the
gesture** — that snapshot at `.began` is the guard against misreading a successful
back navigation (which flips `canGoBack` false mid-swipe) as a failed one. The
store routes the result: a pane owned by a tab closes the tab; a pane owned by no
tab is a Little Chord panel and dismisses it. **Disable flag**: `Settings → General
→ Gestures`, persisted as `prefs.swipeToCloseEnabled` (default **on**), pushed to
the engine which starts/stops the monitor — WebKit's default (the swipe just does
nothing) is restored when off. Known trade-off, by design: on a page with no back
history, a deliberate rightward *scroll* of wide content can read as a close —
`BackSwipeDecision.commitDistance` (60 pt) and the horizontal-dominance guard are
the tuning knobs. Tests: `BackSwipeMonitorTests`, the store routing cases in
`TabStoreTests`/`LittleChordTests`, and `PreferencesTests` for the flag.

**Stable signing + camera/mic device entitlements (2026-08-20).** Two fixes, both
about how the app is signed. Together they restored camera/mic prompting and
killed the per-rebuild Keychain dialog:

- **Ad-hoc signing removed.** Both build configs hard-coded
  `CODE_SIGN_IDENTITY[sdk=macosx*] = "-"`, forcing ad-hoc signing with a new
  cdhash on every build. TCC could not pin a stable identity, so after the app
  went unsandboxed the camera/mic prompt never appeared — Chord's per-site grant
  succeeded but the OS layer never asked, and `getUserMedia` failed with
  "permission needed". The keychain "Always Allow" dialog was the same root
  cause. Removed the override so Automatic signing + `DEVELOPMENT_TEAM =
  74XUPW85K2` produce a stable Apple Development signature.
- **Device entitlements restored for the WebContent child.** WebKit derives its
  WebContent process sandbox from the *host app's* entitlements, so even
  unsandboxed, `getUserMedia` needs `com.apple.security.device.camera` /
  `.microphone` / `.audio-input` in the signature or it is denied before TCC is
  consulted. Added all three to `ChordApp/Chord.entitlements` — the earlier
  comment that "no entitlements are needed" was wrong for WKWebView. The host
  stays unsandboxed; these keys do not re-enable the sandbox.
- **Consequence:** a rebuild no longer changes the code identity, so TCC and
  Keychain grants survive rebuilds. Existing Keychain items created under the old
  ad-hoc identity may prompt once as the ACL re-matches; re-save if a read fails.
  Verify with `codesign -dv` — expect `TeamIdentifier=74XUPW85K2`, no `adhoc`.

**AdBlock cannot block on WebKit — DNR rule limit (2026-07-25, diagnosis).**
After the two fixes below, **Enhancer for YouTube works** (content script) and
AdBlock's popup loads, but AdBlock still does not block ads. This is **not a
fixable bug** — it is a WebKit platform limit:

- AdBlock is fully wired: DB confirms `<all_urls>` + all declared API permissions
  granted for its slug. Host access is not the problem.
- AdBlock blocks via `declarativeNetRequest` with **63,466 enabled static rules**
  across its default rulesets — one single ruleset is **53,575 rules**.
- WebKit rejects DNR rulesets over its ceiling. This is the _same_ limit our own
  content blocker chunks around: `ContentBlocker.maxRulesPerList = 50_000`
  because `WKContentRuleList` compilation caps ~50k/list. A 53k-rule ruleset is
  over it, so AdBlock's rules never load and it blocks nothing.
- **No code fix.** We cannot repackage a third-party extension's rulesets. The
  right answer for the user is the **built-in content blocker** (on by default),
  which is fed the same EasyList/EasyPrivacy data, uses native `WKContentRuleList`
  (not DNR), and chunks at 50k so it loads the full ~137k rules. AdBlock the
  extension is redundant here and can be uninstalled.
- UI note (fixed 2026-07-25 in commit `5455c7e`): toolbar buttons used to render
  only after a sidebar collapse/re-expand — `load`/`unload` now fire
  `onActionsChanged` so the header refreshes on launch. (Was: `ExtensionActionsBar`
  in the header only re-read `actions(in:)` on a token bump that never happened at
  load time.)

**Frosted-glass chrome (2026-07-25).** The docked sidebar and the border frame
now use the same `.ultraThinMaterial` frosting the collapsed sidebar had. Three
coordinated changes (verified live):
- `SidebarView` background: `.ultraThinMaterial` in **both** modes (was
  `.regularMaterial` when docked); Space-gradient tint at 0.1 floating / 0.28
  docked.
- `RootView.spaceBorderTint`: base is now `.ultraThinMaterial` (was opaque
  `windowBackgroundColor`) + gradient tint at 0.4.
- `RootView.configureWindow()` sets `window.isOpaque = false` /
  `backgroundColor = .clear` (called from the existing `onChange(of: window ==
  nil)` — **not** inline in `body`, which is already at the SwiftUI type-checker's
  complexity limit; adding a multi-line closure there triggered "unable to
  type-check in reasonable time"). The material only reads as glass because the
  window is non-opaque; the web content card stays opaque so pages are unaffected.

**Rebrand → "Chord" (2026-07-25).** User-facing name is now **Chord**
(icon: a white chord across a coral→magenta gradient circle,
`#FF512F`→`#DD2476`). Applied **display-only** to avoid data loss:

- `CFBundleDisplayName = "Chord"` (Info.plist) + window title in
  `ChordApp.swift`. `PRODUCT_NAME`/target stay `Chord`; **bundle id stays
  `com.rizal.chord`** — it keys the on-disk profile, so renaming it orphans
  cookies/Spaces/extensions.
- Brand assets + rationale in `docs/branding/` (`chord-icon.svg`,
  `chord-icon-1024.png`, `BRANDING.md`). A ready `AppIcon.appiconset` is at
  `ChordApp/Assets.xcassets/` but **needs a manual Xcode step** to wire (add
  the catalog to the target + set the app-icon name — both are `project.pbxproj`
  changes this repo excludes from commits).
- Icon is a circle on transparent; macOS masks to a squircle so it floats. A
  full-bleed variant is a quick follow-up if wanted.

**Ad-blocking & YouTube: why it works elsewhere but not here (design note,
durable).** Recurring user question — "Brave/Arc/Orion block YouTube ads with the
same extension, why can't mine?" The answer is always the **engine + extension
runtime**, never the extension or the filter lists:

- **The mechanism YouTube blocking needs:** YouTube serves video ads from the same
  domain and player as the video, so there is no ad URL to match. Defeating them
  needs **scriptlet injection** — arbitrary JS patched into YouTube's own page
  (null the ad objects, prune the ad data from the player response, fake
  ad-finished events). It also needs blocking `webRequest` for the general case.
- **Arc = Chromium.** Runs the _full_ Chrome extension engine for free: high DNR
  limits (hundreds of thousands of rules), blocking `webRequest`, content scripts,
  scriptlet injection. So AdBlock/uBO block YouTube ads there. Also true of Brave,
  Edge, Chrome.
- **Orion = WebKit, but Kagi _rebuilt_ the WebExtensions runtime** (~70% of the
  APIs, incl. `webRequest` blocking + scriptlets). That is why a WebKit browser
  _can_ run real uBlock Origin and block YouTube — it bypasses Apple's APIs.
- **Ours = WebKit + Apple's `WKWebExtension`.** DNR rule cap ~50k/list (same limit
  `ContentBlocker` chunks around), **no blocking `webRequest`, no scriptlet
  injection**. So AdBlock's rules are rejected and YouTube ads cannot be touched.
  This is inherent to the spec's WebKit-native, low-memory bet, not a bug.
- **uBlock Origin here:** classic uBO is **MV2 → rejected** by our MV3-only load
  guard (`WebKitExtensionHost.load`). uBO **Lite** (MV3) would install but is
  DNR-based → same rule-limit wall, and cannot block YouTube even when fully
  working. So "install uBO" does not help.

**Two (large) future options if Arc-level blocking is ever wanted — NOT started,
NOT in scope without an explicit ask (§11):**

1. **Chromium engine** — abandons the WebKit-native design that is the whole point
   of `BROWSER_SPEC`. Effectively a different browser.
2. **Custom WebExtensions/scriptlet engine on WebKit (the Orion route)** — a
   `webRequest`-style blocking layer + a `WKUserScript` main-world scriptlet/
   content-script injection system. A major new subsystem and a permanent
   cat-and-mouse with YouTube. A _minimal_ first slice would be `WKUserScript`
   main-world scriptlet injection for a **curated** site list — enough to prove the
   mechanism, far short of running uBO.

- **Server-side YouTube ads** (ad stitched into the video stream) can't be blocked
  by _anyone_ client-side, Orion/uBO included — worth remembering before promising.

**Streaming video quality: AV1 is software-only in our WKWebView (design note,
durable, verified 2026-07-30).** Recurring user question — "why does YouTube show
VP9 here but AV1 in Safari, and why do Instagram/Facebook Reels look soft?" On an
Apple-silicon Mac with a hardware AV1 decoder:

- **Not a decode-support gap and not the User-Agent.** `MediaSource.isTypeSupported`
  returns true for AV1, and our default UA is a full, correct Safari token
  (`…Version/26.5 Safari/605.1.15`) — verified against `postman-echo.com/get`,
  byte-identical to Safari's. Sites do not distinguish us by UA here.
- **The real lever is `navigator.mediaCapabilities.decodingInfo().powerEfficient`.**
  Sites pick a codec on hardware-decode, not raw support, to save battery. In our
  WKWebView the probe reports **AV1 `powerEfficient: false` (software), while VP9 /
  HEVC / H.264 are `true` (hardware)**. So YouTube serves VP9 (hardware here) and
  Meta's high-efficiency AV1 Reels ladder is skipped, dropping to the softer
  fallback. Safari gets hardware AV1 and is offered it.
- **Root cause:** macOS exposes the AV1 hardware-decode path to Safari (and holders
  of Apple's special browser entitlement), not to a general WKWebView-hosted app,
  which silently falls back to software AV1. **Not fixable in app code.**
- **Diagnostic:** the `Cmd+Ctrl+P` debug overlay reports per-codec `hw`/`sw`/`no`
  for the active tab (`WebEngine.codecSupport`, DEBUG-only, compiled out of
  release). Use it to re-check on a future macOS/WebKit.

**Extensions-still-not-working, 2nd fix (2026-07-25).** After the host-access
fix, AdBlock's popup showed "the AdBlock menu had trouble loading" and Enhancer
still did nothing. Root cause: an MV3 extension's declared **API permissions**
(`tabs`, `storage`, `scripting`, `declarativeNetRequestWithHostAccess`,
`webNavigation`, …) start in WebKit's "requested" state, not granted — a real
browser grants these at install without a prompt. A background service worker
that cannot use its declared APIs fails to start, which is the "menu had trouble
loading" symptom. Fix: in `WebKitExtensionHost.load`, after re-applying persisted
grants, `setPermissionStatus(.grantedExplicitly)` for every
`webExtension.requestedPermissions` (host access still gated behind the enable
prompt). Also log `context.errors` after load so a broken bundle is diagnosable.
**Not yet live-verified** — the test session had the real Arc browser open
alongside, our app's toolbar buttons were not rendering, and sandboxed-app logs
did not surface via `log show`; builds + 318 tests pass. AdBlock's actual
blocking still depends on WebKit's _partial_ `declarativeNetRequest`, so expect
limited blocking even with the popup fixed. Next agent: verify live (enable →
Allow → open a fresh page; click the AdBlock toolbar button and confirm its popup
renders) and check `context.errors` in Console.

**Extensions-not-working fix (2026-07-25).** User installed AdBlock + Enhancer
for YouTube (both MV3, unpacked fine) and neither worked. Root causes, both
fixed:

- **No host access, no prompt.** WebKit does not prompt for a required
  `host_permissions` extension, so a freshly enabled extension had no site access
  and sat inert. Fixed: `WebKitExtensionHost.promptForHostAccess(slug:in:)` reads
  `webExtension.allRequestedMatchPatterns`, prompts (reusing the 7.5c permission
  sheet), grants + persists on Allow, then fires `onHostAccessChanged`.
  `ExtensionsService.enable` calls it (user-initiated enable only; restore stays
  silent).
- **Controller not on existing tabs.** `WKWebViewConfiguration.webExtensionController`
  is set only at view creation, so tabs open before an extension was enabled
  never ran it. Fixed: `extensionControllerHandle(for:)` now `prepare`s on demand
  so **every** web view attaches a controller. `onHostAccessChanged` →
  `TabStore.reloadTabs(inSpace:)` reloads so content scripts inject into
  already-open pages.
- **Verified LIVE:** enabling Enhancer for YouTube surfaced a host-access prompt
  listing its real requested patterns (`*://www.youtube.com/*`, `/embed/`,
  `/shorts/`, `youtube-nocookie`…) read from the loaded `WKWebExtension`; Allow
  granted and the tab reloaded. This proves load + pattern-read + grant + reload
  all work. Enhancer (pure content script) should now function; **AdBlock depends
  on `declarativeNetRequest`, which WebKit supports but incompletely** — expect
  partial blocking, and it can never touch YouTube video ads.
- Updated `PerSpaceControllerTests` (controller now always attaches) and added
  `ExtensionsServiceTests.enablePromptsForHostAccess`.

**User-requested non-spec features shipped (2026-07-25):**

- **Settings sheet** (`Cmd+,`, app-menu _Settings…_), presented from `RootView`
  like the other sheets. Two sections behind a segmented picker.
- **Privacy & Data — clear browsing data.** `BrowsingDataType` OptionSet
  (WebKit-free, in Core) → `TabStore.clearBrowsingData` fans website types
  (cache/cookies/site-storage) to `WebEngine.clearWebsiteData` (clears each
  Space's `WKWebsiteDataStore` via `removeData(ofTypes:modifiedSince:.distantPast)`
  — data-type constants verified against SDK headers) and `history` to
  `HistoryRepository.deleteAllHistory` (new). Global across all Spaces;
  confirmation dialog; irreversible.
- **Extensions UI** — install a `.crx`/`.xpi` via `.fileImporter`
  (security-scoped access), per-Space enable/disable switch, uninstall (trash).
  New `ExtensionsService.remove(slug:from:)` unloads from every Space then deletes
  from the library. This closes the "no in-app extension install" gap.
- **Verified live:** launched the built app, `Cmd+,` opened the sheet, Privacy &
  Data section renders all four toggles + Clear Data + confirmation copy. (The
  Extensions-tab screenshot was blocked by a macOS screen-recording permission
  dialog — not clicked, being a system prompt — but the tab is the same
  `SettingsView` switch and its actions are unit-tested.)

**Toolchain:** Swift 6.3.3, Xcode 26.6, macOS 26.5 host, target floor 15.4 (SPM
platform raised from `.v15` to 15.4 in M7). (The schema row that used to sit here
said v5; the live number is in the Status table above — v11.)

**The §6.1 performance gate passes** — re-run for M6 on 2026-07-24 with the
swipe scroll monitor, the sidebar drop layer, and the find bar's cancellable
task all in play. App process flat at 40–50 MB (43 MB at end), total settled at
~410 MB, no leak over 30 minutes. Every budget clear by a wide margin. Numbers
and method in [SMOKE.md](SMOKE.md); the runner is `scripts/soak.sh` (`seed` then
`run`, `restore` to put the real session back). Two gaps remain, neither
blocking: the full Instruments GUI trace (SwiftUI body counts, Energy Log) and
sidebar scroll are still unmeasured — but the §6.7 **Leaks** pass is now done and
clean (2026-07-25, framework noise only). See Carried debt.

## Kickoff prompt for the next session

Paste this whole block. It is deliberately blunt about the traps, because every
one of them has already cost a session here.

```
Read BROWSER_SPEC.md and CHECKPOINT.md in full before writing any code.

**Every spec milestone is done.** M1–M7 and content blocking (§4.8) shipped long
ago and are verified live. A long run of agreed post-spec additions has landed on
top (BROWSER_SPEC §4.9): multiple windows, folders, per-Space history, per-site
camera/mic/notification permissions, web notifications, YouTube ad skipping, the
UA setting, a **built-in password vault**, and — most recently — **private windows**.

State: single `main`, **638 tests**, `./scripts/prepush.sh` green, **schema v14**.

## Where the work is

**Nothing is assigned.** The newest work is **Arc-style split closing and
pane-level undo** (2026-08-21): Cmd+W / the close button / a swipe on a split tab
close only the focused pane, and Cmd+Shift+T reopens a closed pane at its previous
position (plus the engine-state hygiene pass that stops closed tabs leaking
`interactionState` blobs and releases media on teardown — read the dated section
before touching `engine.forget`, the `interactionStates` LRU cap,
`LiveWebView.tearDown`, or the `RecentlyClosed` stack). Before it, the
**swipe-to-close gesture** (2026-08-18): a rightward swipe on a page with no back
history closes the tab (or
Little Chord), off via **Settings → General → Gestures** — read the dated section
before touching `BackSwipeMonitor` or `paneRequestedSwipeClose`. Before it, the
**command bar focus / `Cmd+L`
pre-fill fix** (2026-08-13): `Cmd+L` now opens with the current tab's URL
selected, and the bar cannot lose focus when the sidebar New Tab button
re-presents over an open bar (the `@FocusState` stale-true trap — read that
section before touching `CommandBarView.reset()`). Before it, **file-backed
logging** (2026-08-06)
— every `os.Logger` line is now mirrored to a rotating file in
`Application Support/Chord/Logs/chord.log`, because `log show`/`log stream`
have never been readable on this machine (all previous debugging went through
screenshots). Read that section before touching the `ChordLogging` package or
any `Log.*` call site. Before it, **per-domain User-Agent rules**
(§9.6, 2026-08-01) — read that section for the two traps it turned up, one of
which (`customUserAgent` reading back as `""`) breaks navigation outright. Before
it, **private (incognito) windows, ⌘⇧N**
— read that section before touching any persistence path, because the feature is
defined by what it does *not* write, and two of its leaks were found only by
driving the real app. "New Blank Tab" moved to ⌘⌥N to free the binding.

Before it, the password vault was completed **V1 through V7**
(docs/design/password-vault.md), all of it verified live in the real browser:
saving, filling, management, and the lock (idle timeout, sleep, screen lock, Lock
Now, and an unlock required before a fill).

Open, non-spec, **ask-first** items (§11): a per-site content-blocking whitelist /
runtime disable toggle. (§9.6's per-domain UA map is **done** — 2026-08-01.)

The §6.1 gate is **current**: the soak was re-run **2026-09-18** on v1.13.0
(build 30) with the **mainstream-SPA fixture** (`SOAK_URLS`) — real daily-use
sites rather than the curated cheap-site list — and passes with no leak (app
61 MB flat, peak 122 MB, 99 MB idle; total 311 → 611 MB peak → 492 MB idle;
idle CPU 0.075%). See the soak log below and SMOKE.md. Prior run 2026-08-07
(app 69 MB steady, total 576–577 MB flat). Still never run: the full Instruments
GUI trace and sidebar-scroll fps.

## Vault rules you must not break

- **Secrets never enter SQLite, logs, or observable state.** Metadata rows in
  `credential`; passwords in the Keychain via `ChordSecrets`, joined by id.
  `CredentialSavePrompt` deliberately has no password field — the secret sits in a
  private side table on `TabStore`.
- **Fill matching is exact origin equality** (scheme + host + port). No
  parent-domain matching, ever. The near-miss test table is longer than the happy
  path for a reason.
- **Never fill without a user gesture.** No fill on load, no fill on focus. There
  is exactly one caller of `fillCredential`, and it is a button.
- **The origin is re-checked inside the engine**, against the live `WKWebView`, at
  the moment of writing — not trusted from when the offer was made.
- **Filling uses the prototype value setter**, not `el.value =`. A direct
  assignment is swallowed by React's value tracker: the field looks filled and the
  form submits an empty string.
- `CredentialOrigin.Policy` is `.strict` everywhere in the app. Only `E2EHarness`
  relaxes it, and two tests exist to keep it that way.
- **The lock is evaluated lazily, never polled**, and a vault with no biometry and
  no device passcode fills rather than becoming unusable — reveal still refuses.
  Both are deliberate; see "Password vault V7".

## Traps that have already cost time here

**Never invent WebKit API.** Check the SDK headers under
$(xcrun --sdk macosx --show-sdk-path)/System/Library/Frameworks/WebKit.framework/Headers/
That is how M4 learned `decidePlaceholderPolicy` is iOS-only and M6 learned
`WKFindResult` reports only `matchFound`.

**Verify UI work by driving the real app.** `screencapture -x -o out.png`,
`osascript` for keys, `cliclick` for the pointer (`dm:` not `m:` between `dd:` and
`du:`). `os.Logger` is NOT readable on this machine — if you need to see state,
render it on screen temporarily. That is how the V6 fill-button bug was found:
both its conditions were true, but the view computed matches in a `.task(id:)`
that raced the page load. **Page URL and login report arrive as separate
snapshots** — never key a task on both and assume they settle together.

**Before trusting a regression test, watch it fail against the bug.** This has paid
for itself repeatedly: it caught a loose origin matcher, an untested tokenising
rule, a missing shadow-DOM walk, and the naive `el.value =` fill. Break the fix,
see red, put it back.

**`swift test` runs UNSANDBOXED**, so it proves nothing about entitlements, the
Keychain under sandbox, or Hardened Runtime. Those need a real app. Debug and
Release share the same entitlements and Hardened Runtime; the device keys and the
stable signing fix landed 2026-08-20 (ADR 014).

**Two test files assert `Migrations.currentVersion` literally.** A migration that
updates only one leaves prepush red after everything else looks finished.

**Do not repair a broken app bundle by re-signing it** — `xcodebuild ... clean
build`. Manual `codesign --force` cannot put it back, and the only place the real
reason appears is `~/Library/Logs/DiagnosticReports/Chord-*.ips`.

**The keychain dialog after a rebuild is gone** since 2026-08-20: the app now
signs with a stable Apple Development identity, so the designated requirement no
longer changes per build. If it does return every build, the build has fallen
back to ad-hoc signing (check `codesign -dv`).

Stage with `git add -A ':!Chord.xcodeproj/project.pbxproj'` and commit/push ONLY
when the user asks. Update CHECKPOINT.md in the same commit as the work it
describes.
```

## Build and verify

```bash
./scripts/prepush.sh
```

Builds all packages, runs all tests, builds the app. Warnings are errors.
Manual checks live in [SMOKE.md](SMOKE.md).

It starts with the **feature guard** (ADR 028, 2026-11-17):
`scripts/feature-guard.py check` fails when a test listed in
`scripts/feature-guard.lock.json` is deleted, disabled or left with fewer
assertions, so a new feature cannot remove an old one by removing its test.
After adding tests run `scripts/feature-guard.py update`; a deliberate removal
needs `retire <test-id> --reason "..."`. The rules for agents are in
[AGENTS.md](AGENTS.md) under "Feature guard".

The app ships **unsandboxed** (direct/notarized, not the Mac App Store); runtime
data lives at `~/Library/Application Support/Chord/` (with cookies/sessions in
`~/Library/WebKit` and preferences in `~/Library/Preferences/com.rizal.chord.plist`).
The old sandbox container
(`~/Library/Containers/com.rizal.chord/Data/...`) is migrated to the real paths
on first launch. Inspecting `chord.sqlite` with `sqlite3` is the quickest way to
confirm real behaviour after driving the UI.

**Never `cp` that database to back it up, and never restore one next to a
stale `-wal`.** GRDB runs in WAL mode: recent commits live in
`chord.sqlite-wal`, so a copy of the main file alone is stale, and dropping
it back beside a _newer_ WAL replays that WAL over an older database. That
corrupted the store on 2026-07-23 and took a `sqlite3 .recover` pass to undo
(history and archive survived; the tab list did not). Use `.backup` to snapshot
and delete `-wal`/`-shm` when restoring — `scripts/soak.sh` does both now.

### Driving the running app

Accessibility automation **is** granted on this machine, and it is how the
command bar was verified. This works:

```bash
osascript -e 'tell application "System Events" to tell process "Chord" to set frontmost to true'
osascript -e 'tell application "System Events" to keystroke "t" using command down'
osascript -e 'tell application "System Events" to tell process "Chord" to return count of windows'
```

Window count is the cheapest signal: 1 = main window only, 2 = command bar open.
`value of value of attribute "AXFocusedUIElement"` reads the focused field.
**Screen recording is granted** (confirmed 2026-07-23) — `screencapture -x -o
out.png` works, so you _can_ see the app, not merely query it. Earlier
milestones recorded the opposite and it was true then; that is why the command
bar shipped for two milestones with its result list invisible. Take a
screenshot before believing any claim about appearance.

Note that AX returns `missing value` for role, title, and value on the command
bar's SwiftUI hosting view. Element _count_ is still a usable signal, but to
read its text you need a screenshot.

## Where things are

```
ChordApp/              @main, AppDelegate, debug overlay (Cmd+Ctrl+P, DEBUG only)
Packages/Sources/
  ChordCore/           value types + pure logic (ranking, sweep policy). Foundation only.
  ChordPersistence/    GRDB, migrations, row types, mappers
  ChordEngine/         the ONLY package importing WebKit
  ChordStore/          TabStore (+Spaces/+Sweep/+CommandBar/+Split/+LittleChord/+Restore/+Find)
  ChordUI/             SwiftUI + command bar and Little Chord panels. Never WebKit.
  ChordTestSupport/    fakes, TabBuilder, TestHTTPServer
Packages/Tests/
  Chord*Tests/         unit tests per package
  ChordE2ETests/       full stack: real engine + real SQLite + real HTTP
docs/adr/                why the non-obvious calls were made
```

## Invariants — do not break these

1. **No `WK*` type in `ChordEngine`'s public interface.** UI sees web content
   only as `AnyWebSurface`. Resist adding a JS-eval method to observe pages —
   the e2e tests report through the page title instead, precisely to avoid it.
2. **`ChordCore` imports Foundation and nothing else.** The interesting logic
   (fuzzy ranking, sweep eligibility) lives there as pure functions, which is
   why it is testable without a UI, a clock, or WebKit.
3. **Restore is lazy.** N saved tabs must create 0 web views. Asserted in unit
   _and_ e2e tests.
4. **Volatile state (load progress) goes to `PaneRuntime`, never to `tabs`.**
5. **A web view belongs to the Space it was created in.** Resolve the Space from
   the _tab_, never the selection; evict before moving a tab. ADR 006.
6. **Per-view `WKUserContentController`.** `WKWebViewConfiguration.copy()` shares
   it, and a duplicate script-handler name throws and kills the app on the
   second tab. ADR 008.
7. **Keyboard shortcuts live in `ChordCommands` only.** A view-level
   `.keyboardShortcut` is handled in the window's responder chain and silently
   beats the menu item with the same key. See "Keyboard shortcut hazards".
8. **Never persist `Codable` app models.** Row types + mappers only.
9. **Decoding is defensive.** A corrupt row costs one tab, never a launch.
10. **Migrations are forward-only, named, never edited once shipped**, each with
    a fixture test built from the prior version (`Migrations.v1ForTesting`).
11. **Never invent WebKit API.** Verify against the SDK headers:
    `$(xcrun --sdk macosx --show-sdk-path)/System/Library/Frameworks/WebKit.framework/Headers/`
    This is how the missing `isPlayingAudio` was caught before writing against it.

## Keyboard shortcut hazards (learned the hard way in M3)

All three of these cost real debugging time. They are not obvious from the code.

- A SwiftUI **view-level `.keyboardShortcut` beats a menu item** with the same
  key. A leftover `Cmd+T` on the sidebar's New Tab button silently swallowed the
  command bar shortcut and quietly opened tabs instead. Shortcuts belong in
  `ChordCommands`.
- A focused **`TextField` consumes Return** for its own submit, and **ignores
  Cmd+Return entirely** — `onSubmit`, `onKeyPress`, and a scoped
  `.keyboardShortcut(.return, modifiers: .command)` all fail to see it. Cmd+Enter
  is therefore caught in `CommandBarPanel.performKeyEquivalent`.
- The command bar panel is **built once and reused**, so `onAppear` fires only
  on the first presentation. Reset and focus are driven by `CommandBarSession`'s
  present token. Focus is requested repeatedly for ~200 ms because the panel
  becoming key races the view update; a single request loses that race
  intermittently and yields a bar you cannot type into.

Window tabbing is disabled in `AppDelegate.disableWindowTabbing()` — we have our
own vertical tabs and do not want the system tab bar or its shortcut claims.

**Any panel must size itself from its content, and say so twice.** This has now
bitten in two milestones. Assigning `contentViewController` makes the window
adopt that controller's _fitting_ size, and a web surface has no intrinsic
height — Little Chord's panel opened at 105x37 until `setContentSize` was called
_after_ the assignment.

**The panel must size itself from its content.** It shipped in M3 with a fixed
`640x60` frame and an `autoresizingMask` on the hosting _view_ — which makes the
view follow the window, never the reverse. The result list rendered correctly
and was clipped away entirely; every M3 behavioural check passed because Return
still activated the right row. It is an `NSHostingController` with
`sizingOptions = [.preferredContentSize]` now, and `setFrame` is overridden to
anchor the top edge, because AppKit preserves the bottom-left corner on resize
and the bar would otherwise crawl upward as you type.

## How M5 works

- **Split view is a tab with more panes** (3.2), so no new type and no
  migration: `PaneRow` already carried `position` and `widthFraction` from M1.
- `SplitLayout` in Core owns the width maths, so the invariant that fractions
  sum to 1.0 is provable without a gesture.
- A divider drag must be measured in **`.global`** space and applied to the
  widths snapshotted at drag _start_. The divider moves as it resizes; local
  coordinates and accumulated deltas both make it run away from the cursor.
- **Little Chord's page is an ordinary `Pane` that is in no `Tab`** — invisible to
  the sidebar, the sweep, and persistence. It uses the active Space's data
  store, so a link arrives already logged in. Promotion hands the pane itself, id
  and all, to a new tab (`insertTab`, as a `window.open()` popup is hosted), so
  the tab shows the view the panel had and the page does not reload; the title
  and icon the page reported while in no tab wait in `littleChordPages`. A
  view is bound to its Space's data store, so promoting into a window on a
  different Space still discards it and loads the _current_ URL afresh. Esc
  tears the view down: nothing else refers to that pane.

### How drag-to-split works

Both ends of the drag are AppKit and both are ours. That is the whole fix.

- **The source is `TabDragSource`**, an `NSView` overlaid on the sidebar row
  that starts a `beginDraggingSession` with an `NSPasteboardItem`. SwiftUI's
  `onDrag` is what held this up for a milestone: its `NSItemProvider` reaches
  the destination with `com.rizal.chord.tab` advertised on the pasteboard and
  **zero bytes** behind it — `data(forType:)` returns empty `Data`, not nil, via
  both the pasteboard and `pasteboardItems`. A lazy `registerDataRepresentation`
  and an eager `NSItemProvider(item:typeIdentifier:)` both do it. Do not go back
  to `onDrag` here.
- **The destination is `TabDropTarget`**, mounted over a pane only while a drag
  is in flight. `WKWebView` registers for dragged types itself and AppKit picks
  the _deepest_ registered view under the cursor, so a SwiftUI `onDrop` on the
  hosting view always loses to the page. A permanent AppKit layer would win the
  drop but eat every ordinary click.
- **The destination must return an operation the source offers.** `onDrag`
  advertised `.copy` while 4.5 wants a move, and returning `.move` against it
  made AppKit refuse the drop outright — the pane highlighted on hover and
  release did nothing. Our source offers `.move` within the app and nothing
  outside it.
- **`TabDragPayload` is the one place the byte format lives**, because the
  destination cannot tell "the source wrote something else" from "the source
  wrote nothing" — both look like a drop that did nothing.
- The source view takes the row's click too (it sits above the row), and stops
  short of the close button so that stays clickable. Its "was this a drag?" flag
  is cleared by the next `mouseDown` and never when the session ends: clearing
  it in `draggingSession(_:endedAt:operation:)` let a mouse-up arriving
  afterwards read as a plain click, so ending _any_ drag also selected the row
  that had just been dragged.
- Tests cover the payload only (`ChordUITests`). **No test covers the drag**,
  and the one that would have mattered cannot be written: the empty-payload bug
  only happens inside a live drag session. It was found, and the fix verified,
  by driving the real app — see SMOKE.md.

- The app is a `Window`, **not a `WindowGroup`** (1). A group spawns a second
  window when a URL is handed to the app, whose `RootView` then calls
  `store.restore()` again on the same store — which failed its load and replaced
  a working session with an empty one. `restore()` is now guarded to run once.

## How M6 works (so far)

### The sidebar: hide and reveal

Arc's model: collapsed means **gone**, not narrowed, and the pointer reaching
the window's left edge brings it back over the page.

- **The lane and the sidebar are different widths.** `RootView` reserves
  `laneWidth` — zero when collapsed — and draws the sidebar over it in a
  `ZStack`. A revealed sidebar overhangs the page instead of pushing it: 4.1
  requires that revealing not shift web content, and shifting it would relayout
  every web view for as long as the pointer sat there.
- **The edge reveal is an `NSTrackingArea`, and that detail matters.** With the
  sidebar fully hidden there is no view left to hover, and the strip that
  replaces it lies over the web view. Two approaches failed first: a SwiftUI
  `onHover` overlay swallows clicks meant for the page (and
  `allowsHitTesting(false)` kills the hover too — the M5 drop-target trap), and
  a `mouseMoved` local monitor never fired. A tracking area reports enter and
  exit _regardless of hit testing_, so `hitTest` returns nil and clicks pass
  straight through.
- **The traffic lights are hidden while the sidebar is** (`TrafficLights`).
  AppKit puts them at a fixed offset from the window's top-left regardless of
  what is underneath, so with no sidebar they land on the page. **Except in
  fullscreen:** hiding them there left no way out but the keyboard, so
  `RootView.shouldHideTrafficLights` is `isHidden && !isFullscreen` and the
  fullscreen enter/exit notifications re-evaluate it. In fullscreen AppKit shows
  the lights in the auto-revealing top overlay, not over the page, so the
  land-on-content reason does not apply.
- **Fullscreen with the sidebar collapsed goes edge-to-edge, border and all**
  (non-spec: user-requested, matching Arc). `RootView.isEdgeToEdge` is
  `isFullscreen && isSidebarCollapsed && !isRevealed`; while true, the content
  card's inset and corner radius both drop to zero, so the Space-tinted frame
  and the inset card are gone and the page reaches the screen edges. Revealing
  the sidebar (or leaving fullscreen) restores both. The clip radius lives on
  the AppKit container the engine owns, so `RootView` threads the value down to
  `PaneCard`, which calls `TabStore.setContentCornerRadius(_:for:)` on appear
  and whenever it changes; the engine applies it to a live view and remembers it
  for a pane whose view is built later (`paneCornerRadii`, cleared in
  `forget`). Kept per pane, not engine-wide, so squaring one window's corners
  does not square another's. The fullscreen notifications are now filtered to
  *this* window — they were app-wide, so a second window going fullscreen used
  to flip this one's `isFullscreen` too.
- **Hide-on-exit is delayed and cancellable** (`Motion.sidebarCollapseDelay`).
  Zero delay makes the sidebar snap shut while the pointer travels toward a row
  near its edge.
- The revealed sidebar is a floating card — rounded, shadowed, inset — and the
  in-lane one is flush. That is Arc, and it is what makes the revealed state
  read as _over_ the content rather than part of it.
- The collapsed state is a window preference in `UserDefaults`, not a schema
  column: it is not user data and has no business carrying a migration.

### Favourites (pinned tabs)

- `TabPlacement.pinned` and `setPinned` existed from M1, in the model _and_ the
  schema. The sidebar simply never separated them from the ephemeral tabs, so
  there is no new state here and no migration — only §4.1's section, finally
  rendered, as `PinnedGrid`.
- **Per-Space comes for free** because `pinnedTabs` filters `visibleTabs`,
  which is already scoped to the active Space. That is worth a test rather than
  a comment: a regression leaks one Space's favourites into another.

### Find-in-page

- **`WKFindResult` reports `matchFound` and nothing else** — no total, no index
  of the current match. "3 of 12" is not buildable on the public API, so the bar
  says found or not found. Do not add a counter by injecting a DOM-walking
  script; that is a page-rewriting mechanism this app has no other use for.
- **Clearing the highlight goes through `evaluateJavaScript`**, which is not the
  preferred route and is deliberate. There is no modern equivalent:
  `deselectAll` belongs to the legacy `WebView`, and `WKWebView` has no
  stop-finding call. Verified against the headers, not assumed.
- It searches the **focused pane**, not the tab. In a split, Cmd+F means the
  pane you are reading; searching all of them scrolls panes you are not.
- An emptied field reports _nothing_ rather than "not found", or the bar flashes
  red on every backspace as a query is deleted.

### Swipe-driven Space switching (4.2)

- **Raw scroll-phase `NSEvent`, not a gesture recogniser** — a recogniser
  reports a swipe after the fact and cannot drive progress continuously, which
  is the whole feel. `SpaceSwipeMonitor` installs a _local_ event monitor
  (`addLocalMonitorForEvents(matching: .scrollWheel)`) so it sees the event
  before any view dispatch and can consume a swipe the `WKWebView` would
  otherwise scroll. It engages only when a gesture _begins_ with
  `abs(scrollingDeltaX) > abs(scrollingDeltaY)` **and** carries a real trackpad
  `phase` — a mouse wheel has no phase and a vertical scroll reaches the page.
- **Scoped to the sidebar, so it never fights back/forward.** The gesture only
  engages when the swipe begins over the sidebar (`event.locationInWindow.x <=
engageMaxX`, where `RootView` keeps `engageMaxX` at the sidebar's right edge —
  zero while the sidebar is hidden — and passes the main window so a floating
  panel is ignored). A swipe over the web content falls straight through to
  `WKWebView`'s own back/forward navigation gesture
  (`allowsBackForwardNavigationGestures`, already on). Without this the two
  same-shaped gestures collided and a two-finger swipe over a page switched Space
  instead of navigating.
- **The maths is pure and lives in Core** (`SpaceSwipe`): full-swipe distance,
  commit threshold, rubber-band curve, and the stop-for-stop gradient blend
  (`ColorHex.lerp`). Tested without a trackpad.
- **The gradient blend is continuous across the commit.** On release past the
  threshold the monitor springs `spaceSwipeProgress` to `±1` and only _then_
  calls `commitSpaceSwipe` — `blend(old, new, 1.0)` equals the neighbour's stops
  exactly, and resetting to 0 over the now-active Space shows the same pixels,
  so there is no jump. Below the threshold it springs back to 0.
- **The idle path does not blend.** `SidebarView` uses the cached
  `SpaceTheme.gradient(for:)` while `spaceSwipeProgress == 0` and only builds the
  uncached blended gradient during an active swipe, so an idle sidebar is not
  rebuilding a gradient every frame (6.4).
- **Not verified by driving the real app.** A two-finger phased swipe cannot be
  synthesized by `cliclick`/`osascript` — they cannot emit `.began`/`.changed`/
  `.ended` scroll `NSEvent`s. The blend/commit/rubber-band logic is unit-tested,
  and the _rendering_ path is shared with discrete `Cmd+1…9` switching, which was
  screenshot-verified (blue Space → red Space). The continuous gesture itself
  still wants a hands-on trackpad check.

### Cross-section drag-and-drop (4.1)

- **Destinations beside the source, one mechanism.** The row is already a
  `TabDragSource` (AppKit, real `NSPasteboardItem` bytes). The sidebar now has
  `SidebarDropTarget` — a generic AppKit drop view reading the same `.browserTab`
  payload — laid over three regions, so nothing here reaches for SwiftUI
  `onDrop`/`onMove` (see "How drag-to-split works").
- **`reorderTab(_:toPinned:at:)` in Core-adjacent Store logic** does both jobs at
  once: `pinned == the tab's current section` is a reorder, a change of section
  pins/unpins it as it moves. It renumbers only the _destination_ section densely
  and leaves the source's orders monotonic-with-a-gap, which `visibleTabs` sorts
  fine. Unit-tested (`ReorderTests`), including per-Space isolation.
- **Three drop regions**, all mounted only while `draggingTabID != nil` so they
  never eat an ordinary click: the ephemeral list (reorder / accept an unpin,
  with a cursor-Y insertion indicator), the favourites grid (pins, appends), and
  each Space button (moves Spaces via the existing `moveTab(_:toSpace:)`). When a
  Space has no favourites yet, a dashed "Pin to Favourites" zone appears during a
  drag so the first one can be made by dragging.
- **Pinned tiles are drag sources too** now, so a favourite can be dragged out to
  unpin, onto a Space, or reordered.
- **Verified live with `cliclick`** (`dd`/`dm`/`du`, as the divider drag was):
  drag-to-pin moved a tab from the list into the grid (list 4→3), and
  drag-onto-Space-2 moved a tab out of the active Space (list 3→2). Reorder
  _within_ a section was not eyeballed — the fixture tabs share a title, so it is
  invisible on screen — but it is the same drop path and is unit-tested.
- **Simplification:** a drop onto the grid appends rather than landing on the
  aimed-at cell; the grid has no obvious linear slot and the end is predictable.

### Print and PDF

- **Print goes through the engine so no AppKit-print type leaks.** The store
  calls `engine.printPane(paneID:)` on the focused pane (like find, 4.1); the
  `NSPrintOperation` is built and run entirely inside `WebKitEngine`.
- **It must be `runModal(for: window…)`, not `runOperation()`.** WebKit builds
  its printing view lazily against a window context; the synchronous
  `runOperation()` runs before that exists and AppKit puts up "This application
  does not support printing." Also a pane with no live view is skipped — there is
  nothing to render.
- **The sandbox needs `com.apple.security.print`.** Without it the print system
  is refused and you get the _same_ "does not support printing" alert even with
  the correct call — which is the trap, since it looks identical to the code bug.
  Added to `Chord.entitlements`. `swift test` runs unsandboxed and cannot catch
  this; it was found and the fix confirmed by driving the real app (the print
  panel with a live page preview now appears). Re-verify by hand after touching
  entitlements — no automated test covers it, exactly as with downloads.
- **PDF viewing is free.** `WKWebView` has a built-in PDF renderer, so
  `canShowMIMEType` is true for `application/pdf` and the navigation policy
  already returns `.allow` — no download, no code. Verified live: a PDF URL
  rendered inline, and the tab even picked up the document's title and favicon.
  Nothing was built for it; the only risk is a future WebKit that drops the
  built-in viewer, at which point the response policy would start downloading
  PDFs and this note is where to look.

### Animation and Reduce Motion pass (5)

- **Every animation entry point already routes through one helper**,
  `Motion.respectingReduceMotion`, or honours the setting explicitly: the tab and
  Space-switch springs, the sidebar collapse, the progress bar, the swipe
  release, and Little Chord's scale-in (which skips straight to `alphaValue = 1`
  under Reduce Motion). This was an audit as much as a change — the discipline was
  already there.
- **The sidebar reveal now _fades_ under Reduce Motion** rather than sliding.
  `respectingReduceMotion` only speeds the driving animation to near-instant; the
  `.move(edge: .leading)` transition still travelled. Swapping it for `.opacity`
  when `reduceMotion` is set drops the travel, which is the actual point of the
  setting. One line in `RootView`.
- **Not toggled live.** Flipping Reduce Motion means driving System Settings'
  accessibility pane, which changes a system-wide setting — not done. The routing
  is auditable in source (all through the single helper) and the helper itself is
  trivial and unit-testable; a hands-on toggle is the one remaining manual check.

### Custom Space icon and colour (post-M6 addition)

- **Emoji or SF Symbol, no schema change.** `iconSymbol` and `gradient` were
  already free-form persisted columns, so a custom emoji lives in `iconSymbol`
  and a custom colour in `gradient` with no migration. `Space.isEmojiIcon` picks
  the render path: an SF Symbol name is always ASCII, so any non-ASCII scalar
  means draw it as `Text`, not `Image(systemName:)`.
- **`SpaceEditor`** is a sheet from the Space context menu ("Edit Space…") with a
  name field, an icon field (free entry + a quick-pick emoji row), and a
  `ColorPicker`. The picked colour becomes a two-stop gradient (accent + a darker
  sibling) so the sidebar stays a gradient rather than a flat fill. Colour↔hex
  conversion is AppKit-side in the editor, kept out of Core.
- **Store:** `setSpaceAppearance(_:icon:gradient:)` persists both; an empty icon
  is ignored rather than blanking the Space, and an empty gradient falls back to
  the default. `SpaceTheme`'s cache invalidates on a stops change by itself.
  Covered by `SpaceTests`; the emoji render and edit flow were verified live.
- **The editor sheet is presented from `RootView`, not the sidebar.** The
  trigger (`store.editingSpaceID`, ephemeral UI state) is in the store so the
  `.sheet` can live on `RootView`. Presenting it from `SpaceSwitcher` — inside
  `SidebarView` — meant the sheet vanished the moment the sidebar collapsed or
  auto-hid, since the sidebar is pulled out of the view hierarchy then. Reported
  by the user (edit modal gone in collapsed mode); verified live: opened from a
  revealed sidebar, the modal stays centred on the window.
- **The emoji picker is the native macOS Character Viewer**, not a hardcoded
  preset list: the editor's emoji button focuses the icon field and calls
  `NSApp.orderFrontCharacterPalette(_:)`, whose selection inserts into the first
  responder. An `onChange` keeps the field to a single glyph (it only fires for a
  non-ASCII value, so an SF Symbol name is left intact). Verified live — the
  Character Viewer opened and picking 😎 replaced the icon.
- **The Space colour also tints the window border** — the inset frame around the
  content card — not just the sidebar (`RootView.spaceBorderTint`, following the
  swipe blend). It **must** be `.background { spaceBorderTint.ignoresSafeArea() }`:
  without `ignoresSafeArea` the tint stops at the titlebar safe-area line and the
  card's _top_ inset shows raw window chrome, so every edge but the top is
  coloured. Found and fixed by driving the app — the top strip was visibly
  untinted until the tint was told to bleed to the top edge. Verified live: the
  border turns blue for one Space and green for another, top edge included.

### UI polish (post-M6, 2026-07-24)

A batch of small UI improvements. Not manually re-driven by the agent (the user
tests these by hand); they build and the unit suite is green.

- **Space colour tints the tab highlights and address button.** `SidebarView`
  passes `SpaceTheme.accent(for:)` down as a `tint`; `TabRowView` and the
  `PinnedGrid` tiles fill their selected/hover states with `tint.opacity(...)`
  instead of the system `.selection`, and the address button uses the same tint.
  So a selected tab in a green Space reads green, not system blue (items 1 & 4).
- **The sidebar address field is now a button, not a text field.** Clicking it
  opens the command bar in `.currentTab` mode pre-filled with the current URL and
  the text selected — i.e. exactly Cmd+L (item 3). The `openCommandBar` closure
  grew a `String?` prefill argument (threaded App→Root→Sidebar→NavigationBar), and
  `CommandBarSession.initialQuery` carries it; `CommandBarView.reset()` seeds the
  field and `selectAll`s it via the field editor. The button shows the host, not
  the full URL.
- **The command bar dismisses on losing focus.** `CommandBarPanel` observes its
  own `didResignKeyNotification` and orders out — clicking the window behind it
  now closes it, which `hidesOnDeactivate` alone did not do (item 2).
- **The floating sidebar aligns with the traffic lights.** Its card is inset on
  three sides but no longer the top, so the collapse button sits on the same line
  as the lights instead of 8 pt below (item 5).

### The User-Agent

`WKWebView`'s default UA stops at `(KHTML, like Gecko)` — no `Version/` and no
`Safari/` token, because both come from `applicationNameForUserAgent`, which is
unset by default. It is set now (`WebKitEngine.safariUserAgentSuffix`) and
asserted end-to-end, since no unit test sees a real request.

Two things worth knowing:

- **The hard-coded version will go stale.** WebKit exposes no API for Safari's
  version and the sandbox blocks reading its Info.plist. A stale-but-plausible
  version degrades far better than no token at all.
- **This is not the Chrome spoofing §9.6 warns against.** We are WebKit at the
  same version Safari ships; saying so is accurate. Per-domain overrides remain
  the answer for sites that demand Chrome specifically.
- `TestHTTPServer` records request headers per path. Per _path_ because a page
  load is followed by a favicon fetch, and that one comes from `URLSession`
  with CFNetwork's own UA — "the last request" answers about the wrong one.

## How M7 works (so far)

### Phase 7.1 — seam + package + per-Space controller wiring (2026-07-24)

- **Extensions are per-Space** (ADR 011, resolving §12). One
  `WKWebExtensionController` per Space, its configuration keyed by the Space's
  `dataStoreID` (`WKWebExtensionController.Configuration(identifier:)`, verified
  in the SDK headers) and its `defaultWebsiteDataStore` set to the same
  identifier — the storage isolation lives on the controller's config, so
  per-Space _contexts_ on a shared controller would not isolate. A private Space
  gets `.nonPersistent()`.
- **The engine layer is the WebKit boundary now, not just `ChordEngine`.**
  §7.1 was amended: the extension host is a _second_ WebKit importer,
  `ChordExtensions` (imports Core + Engine), rather than bloating the engine
  with an unrelated job. The two engine-layer packages share `WK*` types with
  each other; nothing WebKit-shaped crosses into Store or UI.
- **The seam is the `AnyWebSurface` trick.** `ChordEngine` declares
  `ExtensionControllerHandle` (opaque; its `WKWebExtensionController` is
  _internal_ to the engine) and a WebKit-free `ExtensionControllerProviding`
  protocol. `WebKitEngine.makeWebView` sets `config.webExtensionController =
handle.controller` when the provider has one for the Space, unwrapping on its
  own side. `WebKitExtensionHost` (in `ChordExtensions`) builds the
  controllers and conforms to the provider.
- **`AppEnvironment` wires it without importing WebKit** — provider and host are
  WebKit-free in their public surface. `ChordStore` gained a dependency on
  `ChordExtensions`; dependencies still flow downward. The host is retained by
  `AppEnvironment` (the engine holds the provider `weak`).
- **Behind a flag** (§7.4): new `FeatureFlags` in Core, `extensionsEnabled`
  default off. With it off `AppEnvironment` builds no host and attaches no
  controller, so the shipping browser is exactly what it was before M7. The flag
  is deleted when M7 ships.
- **SPM platform floor raised `.v15` → `15.4`** to match the documented hard
  floor (§2/§7.3) so the extension API is available without scattering
  `if #available`. The app target was already 15.4.
- **Tests** (`ChordExtensionsTests/PerSpaceControllerTests`, 6): per-Space
  controller identity and isolation, idempotent `prepare`, nil handle before
  `prepare`, persistent-vs-private configuration. The isolation test was
  confirmed to go red against a deliberately shared-controller bug, then
  restored (per the "verify a regression test fails" rule).
- **Not yet done in 7.1** (by design): no `.crx` unpack, no
  `WKWebExtensionContext` load, no tab/window model. Those are 7.2–7.5.
- **Not verified against the real app.** `swift test` runs unsandboxed;
  extension _processes_ may need entitlement additions that only show against
  the sandboxed app, and 7.1 loads no context anyway. First live check is owed
  once a context actually loads (7.3).

### Phase 7.2 — `.crx`/`.xpi` install helper (2026-07-24)

- **Deviation from the plan, verified against the header: store a ZIP, not an
  unpacked directory.** `WKWebExtension.extension(resourceBaseURL:)` reads "a
  directory … _or a ZIP archive_ containing a `manifest.json`" (SDK header). So
  `ExtensionInstaller` normalises each bundle to a ZIP and stores
  `Extensions/<slug>.zip` — no hand-rolled ZIP extractor (no central-directory
  parse, no deflate, no zip-slip surface) for a tree WebKit re-reads anyway. See
  ADR 011.
- **`ExtensionArchive` is the pure part**: detect format by magic bytes (`Cr24`
  / `PK\x03\x04`), and for a `.crx` strip the signed header — CRX2 (pubkey+sig)
  and CRX3 (protobuf header), little-endian offset math — to recover the
  embedded ZIP. `.xpi`/`.zip` pass through. No file system, no WebKit; unit
  tested against synthetic CRX2/CRX3 blobs (the CRX3 offset test was confirmed
  red against an off-by-header bug, then restored).
- **`ExtensionInstaller` is the I/O part**: `install(from:)`,
  `installedExtensions()`, `remove(slug:)` over the on-disk library. Slug from
  the source filename stem, sanitised so a hostile name cannot escape the
  directory. Reinstalling overwrites in place. It is WebKit-free — pure file +
  byte work — living in `ChordExtensions` because that is the subsystem.
- **MV3 enforcement is deferred to load (7.3).** Nothing in 7.2 reads inside the
  ZIP; `WKWebExtension.manifestVersion` is where "MV3 only" gets enforced (WebKit
  itself accepts MV2, so it is our policy at load, not WebKit's).
- **Not wired to the app yet** and not driven live: no UI calls `install`, and
  nothing loads the stored ZIP. That is 7.3+. The installer's directory will be
  `support/Extensions/` when wired.

### Phase 7.3a — extension load path + MV3 enforcement (2026-07-24)

7.3 split into 7.3a (loading, done here) and 7.3b (the tab/window model). The
split is deliberate: **the whole `WKWebExtensionControllerDelegate` is
`@optional`** (verified in the header), so `controller.load(context)` succeeds
with no delegate — the extension just sees an empty browser. That makes the
loading path buildable and unit-testable _now_, while the tab/window model needs
`TabStore` injection and a hands-on check with a real extension (§11), so it is
its own slice.

- **`WebKitExtensionHost.load(_:in:)`**: `WKWebExtension(resourceBaseURL:)`
  (async throws) → **reject `manifestVersion < 3`** → `WKWebExtensionContext(for:)`
  with `uniqueIdentifier = slug` (stable per Space+slug; the controller is
  already per-Space) → `controller.load(context)`. Tracks loaded contexts keyed
  by Space then slug; `unload(slug:in:)` and `loadedExtensions(in:)` round it
  out. All three are on the WebKit-free `ExtensionHost` protocol
  (`LoadedExtension` in, out — no `WK*`).
- **MV3 is our policy, not WebKit's.** WebKit loads MV2 fine (the break-test
  confirmed it loaded an MV2 bundle when the gate was weakened). We reject it at
  load, the first point the manifest is parsed.
- **Verified against real WebKit in `swift test`**: a synthetic MV3 manifest in a
  temp directory (which `resourceBaseURL` accepts, same as a ZIP) loads into a
  real per-Space controller; MV2 is rejected with
  `unsupportedManifestVersion(2)`; a manifest-less directory throws
  `unreadableBundle`; loads are per-Space isolated. 7 tests; the MV3 gate was
  confirmed red against a `>= 2` weakening.
- **Not yet driven in the real app.** `swift test` is unsandboxed; extension
  _processes_ (background service workers) may need entitlement additions that
  only surface against the sandboxed app, and a synthetic inert extension
  exercises no worker. First real-app check comes with 7.3b, when a loaded
  extension has tabs to see.

### Phase 7.3b — the tab/window model (2026-07-24)

The `WKWebExtensionTab`/`WKWebExtensionWindow` model, so a loaded extension can
see and drive tabs.

- **Mapping: extension tab = our `Tab` (focused pane); extension window = a
  Space.** One window per Space, because extensions are per-Space (ADR 011): a
  Space's controller sees exactly its Space's tabs. In a split, the extension
  sees the focused pane — the one the user is reading, like find (§4.1).
- **The seam runs three ways.** (1) A WebKit-free `ExtensionTabModel` protocol is
  defined _in_ `ChordExtensions` and `TabStore` conforms
  (`TabStore+Extensions.swift`) — the adapters sit below the Store, so tab state
  is injected downward (§3.5). (2) `webView(for:)` must return a pane's live
  `WKWebView`, which the engine holds privately, so `ChordEngine` gained a
  `PaneWebViewProviding` protocol (WebKit-typed, kept **off** the `WebEngine`
  protocol; `AppEnvironment` forwards it as an existential without naming
  `WKWebView`). This is the one place the boundary runs Engine→Extensions; the
  7.1 controller handoff went the other way and could stay opaque. See ADR 011.
  (3) `TabStore` calls `extensionTabDidOpen/Activate/Close` on the host as tabs
  change, so each controller fires the matching WebExtensions events.
- **Adapters are `NSObject`s cached per (Space, tab) and per Space** — WebKit
  relies on object identity for tabs/windows, so the host hands back the same
  adapter each time. The host is now the `WKWebExtensionControllerDelegate`
  (`openWindowsFor:`, `focusedWindowFor:`), set on `prepare`.
- **All `WKWebExtensionTab`/`Window` methods are optional**, so the adapter
  implements the useful subset: window `tabs`/`activeTab`/`windowType`/`isPrivate`;
  tab `window`/`url`/`title`/`isSelected`/`indexInWindow`/`webView` + `activate`/
  `loadURL`/`reload`/`goBack`/`goForward`/`close`. `reload(fromOrigin:)` maps to a
  plain reload — WebKit exposes no from-origin bypass we can honour, and the
  argument is accepted rather than faked.
- **Lifecycle wiring is at three chokepoints only** — `newTab`, `select`,
  `closeTab`. Other creation paths (split panes, restore, adopt-orphans, Little
  Arc promotion) do **not** yet notify the host; an extension would not see tabs
  born that way until it re-queries. Noted as 7.3b debt; fold into 7.4.
- **Covered by tests, and now VERIFIED LIVE (2026-07-24).** 9 unit tests
  (adapter mapping/actions/`webView(for:)`/caching identity; Store snapshots +
  open/activate/close hooks, didOpen verified red). Then driven in the real
  sandboxed app with a synthetic MV3 content-script extension loaded into one
  Space: **its banner appeared on a page in that Space and not in another**, so
  content-script injection through our `WKWebView` and per-Space isolation both
  work end-to-end. No extra entitlement was needed for content scripts. Two
  findings came out of the drive, both expected and folded into later phases:
  - **Restored tabs never fire `extensionTabDidOpen`**, so the extension only
    saw _freshly opened_ tabs, not restored ones (the lifecycle debt above).
    Fold into 7.4: also notify on restore/split/adopt/promotion.
  - **Content scripts do not inject until host permissions are granted.** MV3
    `<all_urls>` is silently inert until `context.setPermissionStatus(
.grantedExplicitly, for: .allHostsAndSchemes())` (or the delegate prompt).
    That granting is **7.5** (permission UI); the check used a throwaway
    `grantAllHostsForTesting` to prove the pipe.
  - **Tooling note:** `os.Logger` notice/info logs were _not_ retrievable via
    `log show`/`log stream` on this machine — the reliable signal was a
    `screencapture` of the injected banner. Prefer screenshots over logs here.

### Phase 7.4 — per-Space enable/disable + persistence (2026-07-24)

- **Schema decision: a SQLite table, not per-Space prefs.** Enablement is
  behaviour-affecting user state, not a window preference, so it gets the
  migration/backup/row-mapping discipline of §7.2. Migration
  **`v4_extension_enablement`** — table `extensionEnablement(spaceId, slug)`,
  PK `(spaceId, slug)`, `spaceId` a cascade FK to `space` so deleting a Space
  reclaims its rows. Presence = enabled; disabling deletes the row. Additive,
  no existing data touched. Schema is now **v4**.
- **`ExtensionEnablementRepository`** in Core (WebKit-free, beside the other repo
  protocols), `SQLiteExtensionEnablementRepository` in Persistence.
- **`ExtensionsService`** (ChordStore, WebKit-free) coordinates the three
  parts: `ExtensionInstaller` (library), `ExtensionHost` (load/unload), and the
  enablement repo. `enable` = load **then** persist (a bundle that fails to load
  is not left marked on); `disable` = unload then unpersist; `restoreEnabled`
  re-loads everything that was on, best-effort (a since-uninstalled bundle or a
  vanished Space is skipped and logged, never a launch failure).
- **Launch reload** runs _after_ `store.restore()` via a new `afterRestore`
  hook, because extensions load into Spaces and the Spaces must exist first.
  `AppEnvironment` wires it when the flag is on.
- **Lifecycle gap closed.** The only runtime tab create/remove path that did not
  already notify the host was **`moveTab` across Spaces** — now fires
  `didClose(fromSpace)` + `didOpen(toSpace)`. Everything else already routes
  through `newTab`/`closeTab`: Little Chord promotion calls `newTab`, drag-to-split
  absorb and last-pane close call `closeTab`, and restored/adopted tabs are seen
  via the load-time `tabs(for:)` query (extensions load after restore). A
  same-Space split adds a pane to an existing `Tab`, so there is no extension-tab
  change.
- **UI deferred to 7.5** (user's call): 7.4 is model + persistence only. No
  surface yet calls `enable`/`disable` — that is the popover work.
- **11 new tests** (4 enablement persistence incl. the v4 migration + per-Space +
  idempotency; 6 service enable/disable/restore with fakes; 1 `moveTab`
  close+open, verified red). All green; prepush green.

### Phase 7.5a — WK-free action model + `didUpdate` wiring (2026-07-24)

First slice of 7.5. Builds the WebKit-free action surface the sidebar header
(7.5b) will render; no UI yet.

- **`ExtensionActionSnapshot`** (ChordExtensions, WK-free): slug, spaceID,
  `label`, `badgeText`, `presentsPopup`, `enabled`, `icon` as pre-rendered PNG
  `Data?`. The live `WKWebExtension.Action` never leaves the host — the icon is
  rasterised to PNG inside the host (`NSImage` → `NSBitmapImageRep` → PNG) so no
  AppKit image type crosses into UI (ADR 011).
- **`ExtensionHost.actions(in:)`** rebuilds snapshots from each loaded context's
  `context.action(for: nil)` (the default, tab-independent action) every call, so
  it always reflects the current label/badge/enabled state. Sorted by slug.
  Mirrored on `ExtensionsService.actions(in:)`.
- **The Swift type is `WKWebExtension.Action`, not `WKWebExtensionAction`** (the
  ObjC name is obsoleted in Swift), and the icon accessor is `icon(for:)` not
  `iconForSize:`. Both bit once during the build — noting so 7.5b/c don't repeat.
- **Change signal, not change data.** The host implements
  `webExtensionController(_:didUpdate:forExtensionContext:)` and, on a change,
  fires an `onActionsChanged` closure. `AppEnvironment` wires that to bump a new
  observable `TabStore.extensionActionsToken`; a SwiftUI view reading the token
  re-queries `actions(in:)`. No action data flows through the token — the
  WK-free values stay in the service, the token is purely an observation trigger.
- **Verified against real WebKit** (`swift test`): two MV3 bundles (one with
  `default_popup`, one without) load into a Space; `actions(in:)` returns both
  sorted by slug, and `presentsPopup` is `true`/`false` respectively — proving
  the snapshot reads real action state, not a guess. 2 new tests; 270 total.
- **No UI, no popover, no live-app check yet.** The header buttons and the
  popover are 7.5b; the `onActionsChanged`→UI path is wired but nothing renders
  it until then.

### Phase 7.5b — popover + sidebar-header buttons (2026-07-24)

The first extension UI. Behind `extensionsEnabled`, so with the flag off the
sidebar header is byte-for-byte what it was.

- **`ExtensionActionsBar`** (ChordUI/Sidebar) renders one button per action in
  the active Space, in the header between the spacer and the collapse button. It
  reads `store.extensionActionsToken` to observe 7.5a's change signal and
  `store.activeSpace` to rescope, then queries `host.actions(in:)`. Icons come
  from the snapshot's PNG bytes (`NSImage(data:)`), falling back to
  `puzzlepiece.extension.fill`; the badge is a small red capsule.
- **The popover stays in the host** (ADR 011). Clicking a button calls
  `host.presentAction(slug:in:)`, which runs `WKWebExtensionContext.performAction`
  for the Space's active tab — that either fires the extension's click event or
  asks us to present its popup. The popup arrives at the
  `presentActionPopup` delegate, where the host shows
  `WKWebExtension.Action.popupPopover` (a ready-made `NSPopover` wrapping the
  popup `WKWebView`) relative to a registered anchor. No WebKit type crosses into
  UI — the button only hands over an `NSView` anchor.
- **The anchor is a zero-size `NSViewRepresentable`** behind each button
  (`PopoverAnchorView`), registered **weakly** with the host per (Space, slug) so
  a removed button clears itself with no explicit unregister. Both a user click
  and an extension-initiated popup resolve the anchor by `locate(context)` →
  (Space, slug) → the weak view.
- **Layering:** `ChordUI` now depends on `ChordExtensions` (to name
  `ExtensionActionSnapshot` and `any ExtensionHost`) — same as `ChordStore`
  already does, and `ChordExtensions`' public surface stays WebKit-free so UI
  imports no `WK*` type. The `NSView` anchor lives on the `ExtensionHost`
  protocol; `ChordStore` is untouched and still imports no AppKit. `RootView`
  and `SidebarView` gained an `extensionHost` param (default `nil`); `ChordApp`
  passes `environment.extensionHost`.
- **API note:** the click/popup entry point is
  `context.performAction(for:)` (verified in the SDK header — it triggers an
  event _or_ presents a popup per config, and popup actions require the
  `presentActionPopup` delegate). There is no per-action "click" method on
  `WKWebExtension.Action`.
- **NOT yet live-verified.** With no extension loaded, `actions(in:)` is empty
  and the header is unchanged, so there is nothing to screenshot until a dev
  extension with an `action` is loaded — the same scaffold 7.5c needs for its
  injection check. Fold the header-button + popover live check into 7.5c. Popup
  pages are the extension's own page and should render without host permissions;
  content-script injection is the part that waits on 7.5c's grants. Prepush
  green (270 tests + app build).

### Phase 7.5c — permission-grant UI + schema v5 (2026-07-24)

The load-bearing slice: content scripts stay inert until host permissions are
granted (the 7.3b finding), so this is what makes an ad-blocker or dark-mode
extension actually do anything.

- **Schema v5, `grantedPermission` table** (migration `v5_granted_permissions`):
  `(spaceId, slug, kind, value)`, all four the primary key so a repeat grant is
  idempotent; `spaceId` cascades from `space` like `extensionEnablement`.
  `kind ∈ {permission, url, matchPattern}` — WebKit's three prompt kinds. We
  persist grants **ourselves** and re-apply them on load, rather than trusting
  WebKit's own storage (the decision recorded for 7.5).
- **`GrantedPermissionsRepository`** (Core, WebKit-free) +
  `SQLiteGrantedPermissionsRepository` (Persistence): `granted` / `grant` /
  `revokeAll`. `GrantedPermissionKind` + `GrantedPermissionRecord` are the value
  types.
- **The three prompt delegates** on the host map one-to-one to the kinds:
  `promptForPermissions` (named API permissions), `promptForPermissionToAccess`
  (URLs), `promptForPermissionMatchPatterns` (host patterns). Each turns the
  WebKit set into strings (`permission.rawValue` / `url.absoluteString` /
  `pattern.string`), stashes the WebKit completion handler keyed by a fresh id,
  and surfaces a **WK-free `PermissionRequest`** through `onPermissionRequest`.
- **The flow is all-or-nothing per request** (how browsers present these). The
  Store queues requests in `pendingPermissionRequests`; `RootView` shows
  `ExtensionPermissionSheet` (Allow / Don't Allow) for the first one; the button
  calls `store.resolvePermissionRequest(id, allow:)` → `host.resolvePermission`,
  which answers WebKit (`respond(allow)` → full set or empty) and, on allow,
  persists the grant. An Esc / swipe dismiss is treated as a denial by the sheet
  binding's setter, so the completion handler is never dropped.
- **Re-apply on load:** `host.load` reads the Space+slug's grants and calls
  `context.setPermissionStatus(.grantedExplicitly, for:)` for each — permission,
  URL, or `WKWebExtension.MatchPattern(string:)` — **before** `controller.load`,
  so the extension starts with its permissions in place and does not re-prompt.
  Only `.grantedExplicitly` is ever set; denials are the WebKit default and are
  never persisted.
- **API notes (SDK-verified):** the Swift permission type is
  `WKWebExtension.Permission` (a String `rawValue` typed enum);
  `WKWebExtension.MatchPattern(string:)` is a **throwing** init (there is also a
  failable `matchPatternWithString:`); `context.webExtension.displayName` names
  the extension for the sheet. `setPermissionStatus(_:for:)` has three overloads
  (permission / URL / matchPattern) disambiguated by argument type.
- **Wiring:** `AppEnvironment` sets `host.permissionsRepository =
SQLiteGrantedPermissionsRepository(...)` and
  `host.onPermissionRequest = { store.pendingPermissionRequests.append($0) }`.
  `ChordStore` still imports no AppKit/WebKit — the whole surface is WK-free
  values.
- **Tests:** 5 persistence (v5 migration, round-trip across all three kinds,
  idempotency, `revokeAll` scoping, per-Space) + 1 Store (resolve forwards to
  host and clears the queue). 276 total, prepush green.
- **VERIFIED LIVE (2026-07-24)** with a throwaway `devbanner` MV3 extension
  (action + `default_popup`, `optional_host_permissions: ["*://*/*"]`, an
  `<all_urls>` content script injecting a red banner), loaded into a Space via a
  temporary `AppDelegate` DEBUG hook (since reverted). All five behaviours held,
  each screenshot-confirmed:
  1. **Action button** appears in the sidebar header (the `puzzlepiece`
     fallback, since the dev extension ships no action icon) — 7.5b.
  2. **Popover** — clicking the button rendered the extension's own popup page
     ("DEV POPUP OK") in an `NSPopover` anchored under the button — 7.5b.
  3. **Permission sheet** — the popup calling `chrome.permissions.request(
{origins:["*://*/*"]})` surfaced our `ExtensionPermissionSheet`
     ("'Dev Banner' wants to read and change your data on: `*://*/*`") — 7.5c.
  4. **Grant → inject** — clicking Allow granted the match pattern and, after a
     reload, the content-script banner injected. The grant landed in
     `grantedPermission` (`devbanner | matchPattern | *://*/*`).
  5. **Persistence** — after a full quit + relaunch + reload, the banner injected
     **with no re-prompt**, so the persisted grant was re-applied via
     `setPermissionStatus` at load. `setPermissionStatus` **before**
     `controller.load` is correct — no ordering problem observed.
- **KEY FINDING — WebKit does not proactively prompt.** A fresh content-script
  extension with declared `host_permissions` stayed inert with **no** prompt on
  page load; the runtime prompt delegate only fired when the extension called
  `permissions.request` for an origin in **`optional_host_permissions`**
  (a declared `host_permissions` request did _not_ trigger a runtime prompt).
  Implication for a real ad-blocker/dark-mode extension whose manifest uses
  required `host_permissions`: our three prompt delegates will not fire on their
  own, so **7.5d (or a follow-up) should add a UI affordance to grant host access
  directly** (e.g. an "Enable on all sites" control that calls
  `setPermissionStatus(.grantedExplicitly, for: .allHostsAndSchemes())`), mirroring
  Safari's per-site toolbar menu. The prompt path is proven; the _trigger_ for
  required host permissions is the gap.
- **Tooling note (still true):** `os.Logger` logs were not retrievable via
  `log show`/`log stream`; `screencapture -x -o out.png` + Read the image was the
  reliable signal, exactly as in 7.3b.

### Phase 7.5d — background-worker presence + host-access toggle (2026-07-24)

Completes 7.5. Surfaces §6.6's per-Space cost and folds in the host-access
affordance the 7.5c live finding showed was needed.

- **Background-worker presence.** `LoadedExtension` gained
  `hasBackgroundContent` + `hasPersistentBackgroundContent`, read from
  `WKWebExtension.hasBackgroundContent` / `hasPersistentBackgroundContent` at
  load. A background service worker costs one process **per Space it is enabled
  in** (ADR 011), which the panel makes visible. **Memory itself stays deferred**
  — no `WKWebExtension*` API exposes per-process memory (re-checked); proc
  sampling is SPI-adjacent and was explicitly ruled out.
- **`ExtensionsPanel`** (ChordUI) is a SwiftUI `.popover` off a new
  `ellipsis.circle` "Manage Extensions" button in the header (shown whenever any
  extension is loaded — an extension may have no toolbar action of its own). Per
  extension it shows the name, a ⚡ background-worker chip
  ("Persistent" vs "on demand"), and an "Access on all sites" toggle; a footer
  counts workers ("N of M run a background worker in this Space").
- **Host-access toggle — the 7.5c-finding fix.** WebKit does not prompt for a
  _required_ `host_permissions` extension, so the toggle calls
  `host.setAllHostsAccess(_:slug:in:)` →
  `context.setPermissionStatus(.grantedExplicitly/.deniedExplicitly, for:
WKWebExtension.MatchPattern.allHostsAndSchemes())`, persisting the grant (or
  dropping the extension's grants on off). `hasAllHostsAccess` reads
  `context.hasAccessToAllHosts`. This is the analogue of Safari's per-site
  toolbar menu, all-sites at once.
- **VERIFIED LIVE (2026-07-24)** with a required-`host_permissions` +
  service-worker dev extension (scaffold since reverted): the panel showed the
  ⚡ "Background worker (on demand)" chip and "1 of 1 run a background worker in
  this Space"; the banner was **inert** on load (no prompt for required host
  perms, as expected); toggling **Access on all sites** on then reloading
  **injected** the banner; the grant persisted (`devbanner | matchPattern |
*://*/*`). This closes the 7.5c finding end-to-end.
- **Tests:** +1 (`reportsBackgroundWorkerPresence` — a `service_worker` manifest
  reports `hasBackgroundContent`, a content-script-only one does not; against
  real WebKit). 277 total, prepush green.

### Phase 7.6 — soak with extensions across 3 Spaces (2026-07-24)

The §8/§6.6 gate for M7. Ran `scripts/soak.sh` (new `SOAK_URLS` override) with a
**mainstream-SPA** fixture — 3 Spaces / 21 tabs / 32 panes over Google, YouTube,
X, Instagram, Reddit, Wikipedia, GitHub, Amazon — and one extension (`soakext`:
content script + background worker + `<all_urls>`) **enabled in all three
Spaces**, so a per-Space background worker ran and content scripts injected on
the live pages. 30 minutes of Cmd+1…3 Space switching.

- **Pass, wide margins, no leak.** App process **55→64 MB then flat at 64 MB**
  for 20+ min (≪ 150 MB target). Total peaked ~747 MB as every SPA loaded at
  once, then WebKit eviction (§6.2) settled it to **~470–485 MB and held**
  (≪ 1.2 GB target). Idle CPU 0.63% (app, window visible) — under the 1% ceiling;
  the 0.5% target is a no-animation baseline the live SPAs don't represent.
- **The extension subsystem adds no measurable app-process cost.** Even with
  three per-Space workers, the end process inventory was 1 app + 5 WebKit helpers
  (1 networking / 3 WebContent / 1 GPU) — WebKit consolidates the workers rather
  than one-process-per-worker blowing up the count. Per-Space isolation did not
  multiply footprint.
- Numbers and method in [SMOKE.md](SMOKE.md) ("30-minute soak — M7"); samples in
  `/tmp/soak-220853.tsv`. Setup used a temporary `AppDelegate` DEBUG flag flip
  (reverted) plus pre-seeded `extensionEnablement`/`grantedPermission` rows; the
  real session was `.backup`'d and restored via `scripts/soak.sh restore`.
- **`SOAK_URLS` override added to `scripts/soak.sh`** so a heavier run needs no
  edit to the curated (cheap, not-ours-to-hammer) default list.

## M7 is complete — ready for review

All of M7 (7.1–7.6) has landed on `main` behind `FeatureFlags.extensionsEnabled`
(default **off**), so the shipping browser is unchanged until the flag is
flipped. Everything is verified live, `./scripts/prepush.sh` is green (277
tests), schema is v5, and the §6.1 budgets pass with the extension soak. This is
the M7 stop point (§8: stop after each milestone and wait for review).

**Owed / carried into the review, none blocking:**

- Instruments Allocations/Leaks pass (§6.7) — never run, same as M1/M3/M6.
- `optional_host_permissions` is the only path that triggers WebKit's runtime
  permission prompt; required `host_permissions` needs the 7.5d "Access on all
  sites" toggle. Both work; noted so a future extension-management UI keeps the
  toggle prominent.
- No extension-management surface beyond the header (install/remove is
  `ExtensionsService`-only, no UI); fine for personal use, a candidate follow-up.

## How content blocking works (so far)

### Milestone plan (§4.8, agreed 2026-07-25)

Native content blocking via `WKContentRuleList` — its own milestone (deferred out
of M7). Phases, one commit each: **C1** pure ABP→JSON converter · **C2**
`ContentBlocker` compile/cache/attach off-main + bundled seed list · **C3** weekly
refresh + fetch · **C4** soak/measure, then review. Flag-gated
(`FeatureFlags.contentBlockingEnabled`, added in C2, default off).

**The spec item is infeasible as literally written, and the plan says so.** §4.8
says "compile EasyList + EasyPrivacy into `WKContentRuleList`", but
`compileContentRuleList` takes **Apple's content-blocker JSON**
(`[{trigger,action}]`), not ABP filter syntax — so there is a conversion step,
and `WKContentRuleList` cannot express all of ABP (no scriptlets, limited
cosmetics, ~150k-rule cap that EasyList+EasyPrivacy exceed). v1 is a deliberate
**subset**. Decision (user, 2026-07-25): an **in-house Swift converter**, not a
bundled pre-converted list or a third-party Safari-format feed — it keeps the
logic pure/testable in Core, adds no dependency, and the weekly refresh just
re-runs our own code over the real lists (fits §2/§3.6 and the solo-tool mandate).

### Phase C1 — pure ABP→JSON converter (2026-07-25)

- **`ContentBlockRule`** (Core) is the `Encodable` model of one Apple rule —
  `trigger` (`url-filter`, `if/unless-domain`, `resource-type`, `load-type`,
  `url-filter-is-case-sensitive`) + `action` (`block` / `ignore-previous-rules`
  / `css-display-none`), with hyphenated `CodingKeys`. `[ContentBlockRule]
.contentRuleListJSON()` serialises with `.withoutEscapingSlashes`.
- **`ContentBlockConverter`** (Core, Foundation-only) turns a filter list into
  rules + counts (`parsedLines`, `skipped`). Supports: network rules (`||host^`,
  `|`/`|` anchors, `*`, `^`, substrings), exceptions (`@@` →
  `ignore-previous-rules`), options (`$third-party`/`~third-party`/`first-party`
  → `load-type`; `$domain=a|~b` → `if/unless-domain` with a `*` subdomain
  prefix; resource types via a map; `$match-case`), and element hiding
  (`##`/`###`, domain-scoped) → `css-display-none`. Standard **`:has()` is
  KEPT** — WebKit's selector engine compiles and hides it (verified end-to-end
  against `WKContentRuleListStore` + a live `WKWebView`: `div:has(> a.ad)` →
  `display:none`, control stays `block`). Recovers ~595 container-hiding rules
  from EasyList alone. **Drops and counts** regex literals, scriptlets, cosmetic
  exceptions/extended markers (`#%#`/`#$#`/`#?#`/`#@#`), and _proprietary
  procedural_ cosmetics only (`:-abp-`, `:upward`, `:xpath`, `:has-text`,
  `:matches-css`, …), negated resource types, and any unmapped modifier
  (`redirect`, `csp`, `removeparam`, …) — dropping beats blocking wrong. An
  unsupported `##` selector is now dropped outright, never re-parsed as a network
  URL (`convertLine` routes every `##` line through the cosmetic path only).
- **VERIFIED the JSON compiles in real WebKit** (throwaway
  `WKContentRuleListStore.default().compileContentRuleList`, since removed).
  This caught a real bug: **Apple's `url-filter` engine rejects disjunctions** —
  the natural `^`-separator translation `(?:[^…]|$)` failed with "Disjunctions
  are not supported yet." Fixed to the character class alone (`[^a-zA-Z0-9_.%-]`);
  a resource URL's trailing `/`/`:`/`?` satisfies it. Also learned for C2: the
  compile completion handler runs on the **main queue**, so a semaphore-blocked
  main thread deadlocks — C2's off-main compile must use async/await or a
  non-main wait.
- **14 tests** (url-filter translation, network/exception/options/resource-type
  mapping, element hiding, dropped-rule table, JSON shape + round-trip). 291
  total, prepush green. No WebKit imported by C1 — the whole converter is pure.

### Phase C2 — ContentBlocker compile/cache/attach (2026-07-25)

- **`ContentBlocker`** (ChordEngine, WebKit-importing) owns a
  `WKContentRuleListStore` and the compiled `WKContentRuleList`, which never
  leaves the engine. `prepare()` looks the list up by identifier (the store is
  the on-disk cache — §6.6's "never compile on window open"); only when it is
  absent does it read the seed, run C1's `ContentBlockConverter`, and
  `compileContentRuleList`. **Compilation runs off-main inside WebKit** via
  `await` — no main-thread block, so no deadlock (the C1 finding).
- **`WebKitEngine.applyContentRuleList(_:)`** stores the compiled list and adds
  it to each view's `WKUserContentController` — both in `makeWebView` for new
  views and, crucially, **retrofitted onto already-live views**, because the
  first-launch compile finishes after the first views exist (they would browse
  unblocked until reloaded otherwise). `nil` clears via
  `removeAllContentRuleLists`.
- **Bundled seed list** (`Resources/seed-blocklist.txt`, a curated
  EasyList/EasyPrivacy subset — major ad/tracker networks) so blocking works on
  first launch offline; C3 replaces it with the full fetched lists. Loaded via
  `Bundle.module` (added `resources: [.process(...)]` to the ChordEngine SPM
  target). `bundledSeedList()` is `nonisolated` so it can be the default provider.
- **Flag-gated:** `FeatureFlags.contentBlockingEnabled` (default off). With it
  off, `AppEnvironment` builds no blocker and attaches nothing — the engine is
  exactly what it was. On, it builds the blocker and, in a `Task`, compiles then
  `engine.applyContentRuleList(await blocker.prepare())`. The blocker is retained
  on `AppEnvironment`.
- **Verified against real WebKit** (4 tests, temp on-disk stores so the app's
  real cache is untouched): the **bundled seed converts + compiles**; a second
  `prepare()` returns the list **from cache even when the seed would fail**;
  inline rules compile; a comments-only seed compiles to an empty list without
  trapping. 295 total, prepush green (app build bundles the resource).
- **NOT yet driven live** — the decisive "a real ad/tracker request is actually
  blocked" check is folded into **C4**, which runs ad-heavy mainstream sites with
  the flag on and screenshots the effect; that run also confirms `Bundle.module`
  resolves the seed in the packaged app (a graceful nil-and-log if not).

**Known flake (pre-existing, not C2):** `ExtensionArchiveTests
.reinstallOverwritesInPlace` failed once under full parallel `swift test`
("not a recognised extension archive") and passed in isolation and on retry —
a test-isolation race in the installer's temp-dir handling, worth a fixture
fix sometime.

### Phase C3 — weekly refresh + fetch (2026-07-25)

- **`ContentBlockRefresh.isDue`** (Core, pure) is the schedule: due when never
  refreshed or a week elapsed. Unit-tested without a clock.
- **`ContentBlocker.refreshIfDue()`** fetches EasyList + EasyPrivacy
  (`network.client` is already entitled), converts, compiles under a
  **content-hashed identifier** (`blocklist-<sha256 prefix>`), swaps it in, and
  records the date in `UserDefaults`. The hash makes an unchanged list a cache
  hit; old `blocklist-` identifiers are pruned from the store. A **fetch failure
  leaves the date untouched**, so it retries next launch rather than waiting a
  week. All of fetch / defaults / clock / list-URLs are injectable, so the logic
  is tested with canned lists — no live network in the suite.
- `AppEnvironment` runs seed→attach first (fast, offline), then
  `refreshIfDue()`→attach in the same `Task` (off-main). On first launch the
  refresh is immediately due, so the full lists load in the background shortly
  after the seed.
- **VERIFIED against the real lists** (throwaway test, since removed): EasyList
  (2.1 MB) + EasyPrivacy (1.5 MB) fetched and converted to **137,687 rules from
  138,632 lines — only 945 skipped, 99.3% coverage**. That is the payoff of the
  in-house converter: nearly the whole of both lists is expressible.
- **Bug the C2 test caught:** the C3 refactor extracted the compile into helpers
  and dropped `compiledList = list` from `prepare()`, so the public property went
  nil (the app still worked off the return value). Fixed; the surviving C2 test
  is why it surfaced.
- **The rule cap is load-bearing, learned the hard way.** A first pass compiled
  the full 137k-rule set at a 50k cap **inside a diagnostic that fetched and
  converted twice** and the process **aborted (signal 6)** — a hard,
  _uncatchable_ abort under transient memory pressure, not an `NSError`. Isolated
  compiles of 25k/40k/**50k all succeed** in ~1.3–1.4 s, and the real
  **single-pass `refreshIfDue()` flow at 50k is stable**. So the abort was the
  diagnostic's redundant double-work, not the compile — but it proves the app
  must **never** attempt the whole set: `maxRules = 50_000`, EasyList being
  roughly most-important-first. Chunking into several lists to capture the tail
  is a possible later enhancement; measure memory in C4 first.
- 6 new tests (3 refresh behaviour, 3 schedule). 301 total, prepush green.

### Phase C4 — soak + live verification (2026-07-25)

The §8/§4.8 gate. Ran the mainstream-SPA soak with `contentBlockingEnabled` on
(temporary scaffold, reverted).

- **Verified live, decisively (A/B).** Blocking **on**: navigating to a blocked
  tracker (`googletagmanager.com/gtm.js`) was stopped before the network — the
  page stayed on the previously loaded `example.com`. Blocking **off** (a rebuild
  with the flag reverted): the identical navigation reached the server (Google's
  own 404). `example.com` loaded fine with blocking on. So the attached list is
  enforced at runtime, and normal browsing is unaffected.
- **Soak: pass, no leak, no added steady-state cost.** App process
  **32→58–60 MB, flat** (≪ 150 MB); total peaked ~747 MB then settled to
  **~464–487 MB and held** (≪ 1.2 GB); idle CPU 0.56% (under the 1% ceiling).
  Within noise of the M7 soak — the compiled list is shared/immutable, so
  attaching it costs almost nothing.
- **Compile spike is transient and off-main (§6.6).** ~103 MB _during_ the
  launch-time full 50k-rule compile, released to **32 MB** once done; the window
  was interactive at t+3 s, so the compile never blocked launch.
- **`Bundle.module` resolves the seed in the packaged app** (blocking worked from
  first launch before the refresh landed), closing the C2 open question.
- Numbers/method in [SMOKE.md](SMOKE.md) ("30-minute soak — content blocking");
  samples in `/tmp/soak-052928.tsv`.

### Post-milestone — full-list chunking + a day-2 fix (2026-07-25)

An optional follow-up that both widened coverage and fixed a real bug found
while doing it.

- **Chunking.** The 50k cap dropped ~87k of the 137k rules. WebKit attaches
  several `WKContentRuleList`s to a view and matches across all of them, so the
  full converted set is now split into `maxRulesPerList` (50k) chunks and each
  compiled under `<base>-<index>`; the engine holds `[WKContentRuleList]` and
  `applyContentRuleLists` attaches them all. Verified against the real lists:
  **all ~137k rules compile as 3 chunks in ~3.7 s**, off-main, no abort — so
  coverage went from the 50k head to the whole of EasyList + EasyPrivacy.
- **Bug fixed: blocking silently shrank to the seed between weekly refreshes.**
  C3 only attached the refresh result when a refresh was _due_; on any launch
  within the week `refreshIfDue()` returned nothing, so only the tiny bundled
  seed stayed attached and the full cached list was ignored. New `activeLists()`
  re-attaches the cached full set every launch (keyed by a persisted
  `currentIdentifier`), falling back to the seed only on the very first launch.
  A regression test (`reattachesCachedFullList`) covers it.
- API changes: `ContentBlocker.compiledList` → `compiledLists`, `prepare()` →
  `activeLists()`, both `refreshIfDue()` and `activeLists()` return
  `[WKContentRuleList]`; `WebKitEngine.applyContentRuleList` →
  `applyContentRuleLists([…])`. 302 tests, prepush green.

## Content blocking is complete — ready for review

C1–C4 have landed on `main` behind `FeatureFlags.contentBlockingEnabled`
(default **off**). Verified live, `./scripts/prepush.sh` green, and the §6.1
budgets pass with the blocker on. This is the milestone stop point (§8).

**Optional follow-ups (none blocking):**

- **Chunk the rule list to capture EasyList's tail.** The 50k cap keeps the
  high-value head (EasyList is roughly most-important-first); WebKit supports
  multiple attached lists, so several ≤50k lists would raise coverage. Measure
  memory first (the compile is the heavy part).
- **A settings toggle** for the flag, instead of the launch-time constant.
- **Whitelist / per-site disable** (an `ignore-previous-rules` rule keyed to the
  current host) — the machinery is already there.
- **Leaks pass (§6.7) — done 2026-07-25, clean.** `leaks <pid>` on the running
  app after browsing reported 282 leaks / 14 KB, **all macOS framework noise**
  (AppIntents / Shortcuts `linkd` XPC cycles that every app gets) — **none of our
  types, and none of §6.7's WebKit delegate/script-handler leaks**. Combined with
  the flat soak footprint (Allocations-growth proxy), the app is leak-clean. The
  full Instruments GUI trace (SwiftUI body counts, Energy Log) is not automatable
  here and remains the only untouched part.
- ~~Pre-existing `ExtensionArchiveTests.reinstallOverwritesInPlace` parallel
  flake.~~ **Fixed 2026-07-25:** `writeTemp` wrote sources to a fixed name in the
  shared temp dir, and three tests used `ext.xpi`; Swift Testing runs them in
  parallel, so one truncated the file while another read it ("not a recognised
  extension archive"). Each source now gets a unique directory. 5 consecutive
  full runs clean.

## Next steps, in order

**M7 is complete (7.1–7.6).** 7.3b and all of 7.5–7.6 are verified live (above).
This is the review stop point. After review: either flip `extensionsEnabled` on
for daily use, or start content blocking (§4.8), which was deferred to its own
later milestone.

### M7 phase 7.5 — action popover + permission UI (DONE, verified live 2026-07-24)

The original four-sub-phase plan is kept below for the record; all four shipped
(see the 7.5a–7.5d sections above), one commit each. Two design decisions made
2026-07-24 held up:

- **§6.6 memory: defer.** No WKWebExtension API exposes process/memory (checked
  every `WKWebExtension*.h` on the macOS 26.5 SDK). 7.5d surfaces _presence/count_
  of background-worker extensions per Space; real memory is a later follow-up —
  proc sampling is fragile/SPI-adjacent, do NOT reach for it.
- **Permission grants persist in a new SQLite table, schema v5.** Not left to
  WebKit's own persistence.

- **7.5a — WK-free action model + `didUpdateAction:` wiring.** New
  `ExtensionActionSnapshot` (WK-free: slug, spaceID, label, badgeText,
  `presentsPopup`, `enabled`, icon as PNG `Data?`). Host implements
  `webExtensionController(_:didUpdate:forExtensionContext:)`, maps
  `WKWebExtensionAction` → snapshot, caches per (Space, slug), fires a change
  observer the Store/UI reads. Extend `ExtensionHost` + `ExtensionsService` with
  `actions(in:)`. Default action via `context.action(for: nil)` / `action(for:)`.
- **7.5b — popover + sidebar-header buttons.** `WKWebExtensionAction.popupPopover`
  is a ready-made `NSPopover` (macOS) — host takes an anchor `NSView` from UI and
  calls `popover.show(relativeTo:of:preferredEdge:)`, keeping WebKit in the host
  (ADR 011). Implement delegate
  `webExtensionController(_:presentActionPopup:for:completionHandler:)` for
  extension-initiated popups. SwiftUI action buttons in the sidebar header, behind
  `extensionsEnabled`.
- **7.5c — permission-grant UI + schema v5 (load-bearing).** Content scripts stay
  inert until host permissions are granted. Implement the three delegate prompts:
  `promptForPermissionMatchPatterns` / `promptForPermissionToAccess` (URLs) /
  `promptForPermissions`. Surface a WK-free `PermissionRequest` to the Store → a
  SwiftUI grant/deny sheet; the completion handler returns the allowed set.
  Persist grants in a new `grantedPermissions` table (migration **v5**); on
  `load`, re-apply via `context.setPermissionStatus(.grantedExplicitly,
for: matchPattern)`. All permission API is `macos(15.4)` — clears our floor.
  Only Denied/Unknown/GrantedExplicitly may be _set_.
- **7.5d — per-Space background-worker presence (§6.6).** Count/flag extensions
  with a background worker per Space in the extensions UI. Memory deferred.

**Verified API (checked against the SDK headers 2026-07-24 — safe to use):**

- `WKWebExtensionAction`: `.popupPopover` (`NSPopover?`, macOS), `.popupWebView`,
  `.presentsPopup`, `.label`, `.badgeText`, `.isEnabled`, `iconForSize(_:)`
  (`NSImage?`), `closePopup()`.
- `WKWebExtensionContext`: `action(for:)`, `setPermissionStatus(_:for:)` (for
  permission / URL / matchPattern; `.grantedExplicitly`), `hasPermission(_:in:)`,
  `permissionStatus(for:in:)`.
- Delegate Swift names: `webExtensionController(_:didUpdate:forExtensionContext:)`,
  `webExtensionController(_:presentActionPopup:for:completionHandler:)`,
  `webExtensionController(_:promptForPermissions:in:for:completionHandler:)`,
  `webExtensionController(_:promptForPermissionToAccess:in:for:completionHandler:)`,
  `webExtensionController(_:promptForPermissionMatchPatterns:in:for:completionHandler:)`.

**Verifying 7.5 live (when ready):** add a temporary DEBUG hook in `AppDelegate`
to flip the flag on + load a dev extension (an unpacked MV3 dir works as
`resourceBaseURL`), grant all-hosts, open a **fresh** tab, screenshot. A
content-script banner appearing = injection works; absent in another Space =
per-Space isolation. Content scripts only inject on page load — a
restored/already-loaded page won't get them retroactively. Revert the scaffolding
after; `os.Logger` logs are NOT retrievable via `log show`/`log stream` on this
host, so `screencapture -x -o out.png` + Read the image is the reliable signal.

The agreed plan below still holds for the remaining phases. **M6 is complete**;
its 30-minute soak passed (2026-07-24).

The **M7 (Extensions)** plan below is agreed with the user; **the open decision
is settled: extension contexts are per-Space** (now ADR 011, and 7.1 built the
wiring for it). Read §4.7 first, and verify every `WKWebExtension*` symbol
against the SDK headers before use — they were spot-checked on 2026-07-24 (macOS
26.5 SDK) and all exist, but re-verify signatures.

**M7 — Extensions, per-Space (agreed plan)**

- **Decision: per-Space contexts.** Each Space loads its own copy of an enabled
  extension — isolated storage, permissions, background workers. Fits Spaces'
  existing cookie/storage isolation. Cost: a background service worker is one
  process _per Space it's enabled in_; surface per-Space extension memory in the
  UI (§6.6). Supersedes the §12 open decision → **ADR 009**.
- **Per-Space isolation is first-class:**
  `WKWebExtensionController.Configuration.configurationWithIdentifier:(NSUUID)`
  gives persistent per-identifier on-disk storage — the analogue of
  `WKWebsiteDataStore(forIdentifier:)`. So **one `WKWebExtensionController` per
  Space**, config keyed by the Space id, its `defaultWebsiteDataStore` = the
  Space's store, wired via `WKWebViewConfiguration.webExtensionController`.
- **Loading:** `WKWebExtension.extension(resourceBaseURL:)` (an unpacked dir) →
  `WKWebExtensionContext(for:)` → `controller.load(context)`. `.crx` (Chrome) and
  `.xpi` (Firefox) are both ZIPs to unpack into
  `~/Library/Application Support/Chord/Extensions/`; MV3 only.
- **The bulk of the work is the tab/window model:** implement the
  `WKWebExtensionTab` / `WKWebExtensionWindow` protocols over `Tab`/`Pane`/main
  window and feed each controller via its delegate
  (`openWindowsForExtensionContext:`, `focusedWindowFor…`, `didOpenTab:` /
  `didCloseTab:` / `didActivateTab:`). The `WKWebExtensionTab` methods map almost
  one-to-one onto `Tab`/`Pane` + engine calls.
- **Toolbar UI (§4.7):** `context.action(for: tab)` → `WKWebExtensionAction`
  (icon/badge/popover); delegate `presentPopupForAction:` surfaces the popover in
  the sidebar header; `didUpdateAction:` for badge changes. Permissions via
  `grantedPermissions` + delegate prompts.
- **Layering call for the user:** §7.1 says `ChordEngine` is the only WebKit
  importer, but the host needs WebKit too. Recommendation: a `ChordExtensions`
  target that imports WebKit + Engine, behind an `ExtensionHost` protocol (no
  `WK*` type reaches Store/UI), and amend §7.1 to "the **engine layer** is the
  WebKit boundary." Confirm before building 7.1.
- **Phases (each a commit, done-when):** 7.1 seam + package + per-Space controller
  wiring · 7.2 `.crx`/`.xpi` unpack helper · 7.3 tab/window model · 7.4 per-Space
  enable/disable (needs a schema decision — enablement table vs per-Space prefs) ·
  7.5 action popover + permission UI · 7.6 soak with N extensions across 3 Spaces,
  then stop for review. Content blocking (§4.8) is independent and can ride along
  or be its own milestone — **ask the user**.
- **Reminder:** **do not reimplement the WebExtensions API** (Orion's ~70% after
  six years). Coverage = Apple's framework = Safari's. Entitlements may need
  additions for extension processes — `swift test` runs unsandboxed and cannot
  catch that, so verify against the real app (as with print/downloads).

Two hands-on checks are still owed on M6 work, neither blocking: the swipe
gesture on a real trackpad (only its logic and shared render path are covered),
and Reduce Motion toggled in System Settings.

Not blocking, and worth doing whenever: the Instruments pass §6.7 wants
(Allocations/Leaks, never run), and sidebar-scroll fps now that screen recording
is available. `ChordUITests` now exists (it did not, which is why panel sizing
broke twice with a green suite), but it holds only the drag payload — panel
sizing is still uncovered.

## Carried debt

- ~~Drag a tab into a split does not work yet.~~ **Done 2026-07-23**, described
  under "How drag-to-split works" below.
- **`cliclick` is installed** and is how the divider drag was finally verified.
  Use `dm:` (not `m:`) between `dd:` and `du:` — `m:` sends _mouseMoved_, which
  a SwiftUI `DragGesture` tolerates but an AppKit drag session ignores.

- ~~Double-click on the top strip no longer zooms the window.~~ **Fixed
  2026-07-24.** `TitlebarDoubleClickMonitor` — a local `.leftMouseDown` monitor,
  not an overlay view, so it intercepts only the double-click in the top
  `titlebarInset` strip (past the traffic lights, main window only) and never
  blocks an ordinary click on the page beneath. It honours the system
  "double-click title bar to" preference, defaulting to zoom. Verified live with
  `cliclick dc:` — the window fills the screen and a second double-click
  restores it.

- ~~No 30-minute soak has been run, for any milestone.~~ **Cleared 2026-07-23.**
  Soak run and every §6.1 budget measured; all pass, with the numbers and their
  caveats in [SMOKE.md](SMOKE.md). No leak: app footprint 70 MB → 62 MB over 30
  minutes, total flat at ~720 MB. Headroom is large — the app process is using
  under half its 150 MB target with 12 live views.
- **Instruments passes (§6.7) are still not done** for M1/M3. The numbers above
  come from `footprint`, CPU-time deltas, `sample`, and signposts, which is
  enough to clear the §8 gate but does not give first-_painted_-frame timings or
  an Allocations/Leaks trace.
- **Sidebar scroll (120 fps) is still unmeasured**, but no longer known to be
  unmeasurable: screen recording is granted now, so a capture-based approach is
  worth trying before declaring it impossible.
- ~~Nobody has logged into two real Google accounts by hand.~~ **Done
  2026-07-23** — verified by hand against real Google auth, M2's done-when.
- ~~The command bar's _appearance_ is unverified.~~ **Verified 2026-07-23** by
  screenshot, which is how the clipped result list below was found. A full
  visual sweep followed (sidebar, favicon fallback, progress bar, Space
  gradients, command bar navigation) — results in [SMOKE.md](SMOKE.md).
- **`FuzzyMatch` accepts any subsequence**, so `goo` matches "WKDownloadDelegate
  | Apple Developer Documentation". Weak matches rank last and are noise rather
  than wrong answers, but the bar fills with rows a user would not call
  matches. Wants a quality floor, not just a score. Found in the visual sweep.

### From the swipe session (2026-07-24)

- ~~The swipe monitor can hijack a page's horizontal scroll.~~ **Fixed
  2026-07-24.** The Space-switch swipe now engages only over the sidebar
  (`engageMaxX` in `SpaceSwipeMonitor`, kept at the sidebar's right edge by
  `RootView`), so a swipe over the page reaches `WKWebView` — both its horizontal
  scroll and its back/forward navigation gesture, which the Space swipe used to
  steal. Reported by the user: a two-finger swipe to go back/forward switched
  Space instead. See "Swipe-driven Space switching".
- **A phased two-finger swipe is not scriptable** — verify the release spring,
  rubber-band feel, and gradient tracking by hand on a trackpad. Everything
  around it is covered (unit tests + the shared discrete-switch render path).

### From the M6 session (2026-07-23)

- **Reduce Motion routing is complete, but never toggled live.** Every animation
  goes through `Motion.respectingReduceMotion` (audited), and the sidebar reveal
  now fades rather than slides under the setting. Nobody has turned the setting on
  in System Settings and watched — see "Animation and Reduce Motion pass".
- **The reveal strip's click pass-through is untested in practice.** `hitTest`
  returns nil so clicks _cannot_ hit it, but as laid out today the 6-point strip
  overlaps only the content card's 8-point inset, not the web view — so the
  mechanism has never actually been exercised. It will matter the moment that
  inset changes.
- **`Cmd+Shift+D` on a tab that already has four panes** opens the command bar,
  and the store then declines the split. Nobody has checked what that looks
  like; the bar most likely just dismisses with no feedback, which reads as the
  command being broken.
- **`Cmd+Enter` from split mode** is unit-tested (forces a new tab, not a pane)
  but unconfirmed by hand.
- **An archived-tab result in split mode reopens as a tab, not a pane.**
  Deliberate — `restoreArchived` builds a tab — but it is the one destination
  the mode does not honour, and the row label does not say so.
- **The favicon loader is `URLSession`**, so it sends CFNetwork's User-Agent
  rather than the browser's. Harmless today; worth knowing if a site ever serves
  us a favicon it would not serve Safari.
- **One launch came up with the sidebar expanded** when the stored preference
  said collapsed, and it has not reproduced in 5 consecutive launches since. If
  it returns, suspect `WindowAccessor` reporting a window before the scene has
  one.
- **History records challenge pages** — a Cloudflare "Just a moment…" entry is
  in there. `recordVisit` skips blank and error pages, but not interstitials.

## Deviations from the spec

Each has an ADR; the spec text was updated in the same commit.

- `WKProcessPool` unused — Apple deprecated it to a no-op (ADR 004)
- `ChordStore` is a package the §3.5 list omitted (ADR 005)
- Audio playback detected by user script, not the SPI everyone else uses (ADR 008)
- `Cmd+T` opens the command bar per §4.4; plain new tab moved to `Cmd+N`
- **Every way of making a tab or a pane opens the command bar first**, not a
  blank page: `Cmd+T`, the sidebar's New Tab button, and `Cmd+Shift+D`. The bar
  is a three-mode thing now (`CommandBarMode`), and where a result lands is an
  `ActivationDestination` rather than a `forceNewTab` flag — a Bool cannot say
  which of three places a result belongs in. A plain blank tab is still one
  keystroke away — the escape hatch when you genuinely want one — though it moved
  from `Cmd+N` to **`Cmd+Shift+N`** when multi-window took `Cmd+N` for New Window
  (the platform's binding, and Arc's).
  In `.newPane` mode, choosing an _already-open tab_ moves it into the split
  exactly as dragging it there would (4.5) rather than duplicating it, and the
  row says "Move to Split" instead of "Switch to Tab" — §4.4 requires a row to
  announce what Return does before it happens.
- `Cmd+T` opens results in a _new_ tab, `Cmd+L` navigates the _current_ one.
  §4.4 originally had Return always navigate the current tab, which meant
  `Cmd+T` replaced the tab you were on — the one thing nobody expects it to do.
  Spec text updated in the same commit.

## Open decisions (BROWSER_SPEC §12)

- ~~Extension contexts per-Space or global (M7)~~ Resolved: per-Space, one
  `WKWebExtensionController` per Space (ADR 011).
- ~~Open for 7.4: how per-Space enablement is stored — an enablement table vs
  per-Space prefs.~~ Resolved: SQLite table, migration `v4_extension_enablement`
  (it is behaviour-affecting user state, so it earns §7.2's discipline).
- Open for the user: whether content blocking (§4.8) rides M7 or is its own
  milestone. **Answered 2026-07-24: its own later milestone.**

Resolved: GRDB over Core Data (ADR 001); history is title/URL only (ADR 007);
archive keeps the last 100, no time limit.

## How M4 works

- **Capture** happens on tab deactivation (`TabStore.select`), on occlusion, and
  on quit. Eviction still captures too. A force-quit loses only what changed
  since the last switch — that is the reason capture is not left to quit alone.
- **Quit is awaited.** `applicationShouldTerminate` returns `.terminateLater` and
  replies once the writes land. `applicationWillTerminate` cannot do this: it
  cannot wait, and a detached task never runs before the process dies.
- **Resolution is lazy.** A restored pane starts with no blob; it is read the
  first time the pane is shown. `surface(for:)` returns nil while that read is in
  flight, which is why the content view renders its card and nothing else for a
  frame. Building the view first would load the bare URL and then have to throw
  it away.
- **Pruning** happens after every save, because `paneInteractionState` has no
  foreign key to `pane` and nothing else would reclaim a closed tab's blob.
- ~~Known latent bug, will bite in M5.~~ **Fixed in M5.** `surface(for:)` gated
  on `tab.focusedPaneID` while capture and resolution iterated every pane —
  identical with one pane per tab, wrong the moment split view renders a second.
  Now `surface(for:in:)` per pane. Worth knowing how it was caught: the _e2e_
  regression test for it **passed against the buggy code**, because it polled
  until resolution finished and both panes always resolved together. Only a
  unit test that forces the two panes to disagree
  (`pendingPaneWithholdsItsOwnSurface`) actually fails against the old gate.
  Verify a regression test fails before trusting it.
- Brand-new tabs are marked resolved at creation — nothing is stored for them, so
  a disk read would only cost a frame of withheld surface.

### Downloads — verified against the SDK headers, then against the real app

- Required: `download(_:decideDestinationUsing:suggestedFilename:completionHandler:)`.
  Hand back a file URL that does **not** exist, in a directory that does.
- Optional: `downloadDidFinish(_:)`,
  `download(_:didFailWithError:resumeData:)`, redirect and auth-challenge
  callbacks.
- `WKDownload` conforms to `NSProgressReporting` — progress UI reads
  `download.progress`, it does not count bytes by hand.
- Downloads arrive via `WKNavigationDelegate`'s
  `webView(_:navigationAction:didBecomeDownload:)` /
  `webView(_:navigationResponse:didBecomeDownload:)` after returning the
  `.download` policy, or from `startDownloadUsingRequest`. **The delegate must
  be set inside those callbacks** or progress is never reported.
- `decidePlaceholderPolicy` / `didReceivePlaceholderURL` / `didReceiveFinalURL`
  are **iOS and visionOS only — they do not exist on macOS.** There is no
  placeholder-file path available to us.
- **The sandbox now grants `com.apple.security.files.downloads.read-write`**, so
  downloads go straight to `~/Downloads` with no save panel. Chosen deliberately
  over an `NSSavePanel` per download, which the existing user-selected
  entitlement would have covered without widening the sandbox.
- **`swift test` runs unsandboxed, so the e2e download test cannot prove the
  entitlement works.** That was verified by hand against the real app instead:
  a 200 KB file downloaded to `~/Downloads` byte-for-byte identical to source.
  Re-verify by hand after touching entitlements; no automated test covers it.
- The archive deliberately drops `interactionState` (§4.3, ADR 007); restoring an
  archived tab reloads. Intended, not an oversight to "fix".
- `E2EHarness.relaunch()` makes a second store over the same directory, which is
  how "quit and relaunch" is tested. Use `flushSaveAndWait()` before relaunching
  — plain `flushSave()` is fire-and-forget and the write will not have landed.

### Pinned tabs — the third tier (post-M7, 2026-07-26)

Arc's three tab tiers, finally all present (§4.1a):

- The existing `TabPlacement.pinned` is **Favourites** (the icon grid) — the name
  predates Arc's "Pinned" and was too costly to rename across ~90 sites, so the
  new tier is `.bookmarked` in code and "Pinned" in the UI. `isBookmarked`,
  `isEphemeral`, and `homeURL` were added; `isPinned` still means Favourites
  only. If this naming bites, that is why.
- **Both** non-ephemeral tiers now carry a `homeURL`. It is optional on `.pinned`
  so favourites made before this change decode as "no home" rather than being
  dropped — the `pinnedHomeURL` column (migration **v8**, additive, nullable)
  backs both tiers, and `TabMapping` writes `placement.homeURL` for whichever has
  one. A `.bookmarked` row that decodes with no recoverable URL is demoted to
  `.ephemeral`, never dropped.
- The sweep now exempts on `!isEphemeral`, not `isPinned` — otherwise Pinned tabs
  would be swept. One-line change in `SweepPolicy`, easy to miss.
- **Close keeps the entry** (`unloadTab`): a favourite or Pinned tab is unloaded,
  not removed. A favourite's state is captured first (reopen restores it); a
  Pinned tab is reset to `homeURL` by **replacing its pane with a fresh one** —
  the new pane id orphans the stale interaction blob (pruned on next save), which
  is what actually clears the drifted back/forward history so it lands on home
  rather than restoring the drifted page. The favicon is carried onto the reset
  pane **only when host matches** the home origin (favicons are per-origin).
- Return-to-home: double-click a favourite tile (`TabDragSource` gained an
  `onDoubleClick`; the tile click path is AppKit, so a SwiftUI `.onTapGesture`
  would not fire), or click an already-selected Pinned row.
- `reorderTab` was generalised from a `toPinned: Bool` to a three-way
  `PlacementSection`; the old boolean call is a back-compat wrapper so existing
  tests and the favourites/ephemeral drag are unchanged.
- The Pinned section header collapses the list. State is **per-Space**, in
  `collapsedPinnedSpaces` (a `Set<UUID>` in `UserDefaults`, like the sidebar
  width) — not the schema. `addSpace` makes the new Space active, which the first
  collapse test got wrong; select the Space you mean before toggling.

### `WindowState` — window state split out of `TabStore` (2026-07-27)

Step 1 of making a second browser window possible. **No behaviour change**: still
one `Window`, still one of everything. What moved is *ownership*.

- **The dividing line is ownership, not layer.** `TabStore` owns the world —
  tabs, Spaces, folders, persistence, the sweep — and every window shows the same
  one. `WindowState` owns how a window is *looking* at it: sidebar collapse and
  width, `collapsedPinnedSpaces`, and the four sheet flags (`editingSpaceID`,
  `deletingSpaceID`, `isSettingsPresented`, `isHistoryPresented`).
- **Checked against Arc first, rather than guessed.** Two Arc windows share one
  Space *list* (a Space made in one appears in the other) but each has its own
  active Space, its own sidebar, and Cmd+1…9 switches only the focused window.
  So the Space collection is session-level and selection is window-level. That
  is why `WindowState` is thin and `TabStore` keeps the repository wiring.
- **Selection did NOT move**, deliberately. `selectedTabID` / `activeSpaceID` are
  maintained as invariants by the store's own mutations (`closeTab`, the sweep,
  `closePane`, `moveTab`), and moving them needs a reconciliation rule for what
  window B does when window A closes the tab B was showing. Separate change.
- **`isPinnedSectionCollapsed` took a parameter** — `(inSpace:)` — because the
  active Space still lives on the store. It loses the parameter again when
  selection moves.
- **Menu commands now use `@FocusedValue`, not `NSApp.mainWindow`.** Settings,
  Toggle Sidebar, and Show History used to ask AppKit which window was "main",
  which is a guess that is only right while there is one. `FocusedWindowState`
  carries the focused window's state to `Commands`, which is built once for the
  whole app and so cannot capture a particular window. Not a §3.6 violation — no
  *service* travels through the environment, only scene-scoped view state.
- **The `UserDefaults` keys are unchanged** (`sidebar.collapsed`, `sidebar.width`,
  `prefs.collapsedPinnedSpaces`), so an existing profile does not reset. The two
  sidebar keys moved into `Preferences` but kept their unprefixed names.
- **A new window seeds from the persisted values, then owns its copy.** Windows
  have no durable identity to key on until layout persistence exists (that would
  be v9), and inheriting is what Arc appears to do.
- **`RootView.body` had to be split.** Adding one modifier tipped it past what
  the type-checker would solve in reasonable time — the error points at whatever
  line it gave up on (`swipeMonitor = nil`), not at the cause. The five sheets
  moved to a `RootSheets` ViewModifier. Worth knowing that body was already at
  the limit before this change.
- **Verification.** 373 tests pass (371 + 2 new: collapse is per-window, and a
  new window inherits the sidebar then diverges). `prepush.sh` green. Then
  against the real app, because none of the above proves the `@FocusedValue`
  wiring: Cmd+S, Cmd+Y, Cmd+, all fire, History's Done dismisses, and
  `sidebar.collapsed` wrote through to the container plist. Note AppleScript
  reports `enabled` as false for a menu item until its menu has been opened
  once — query it after clicking the menu, or you will chase a phantom.
- **Tests do not touch `UserDefaults` at all**, via a two-method
  `PreferenceStore` protocol (`UserDefaults` conforms as-is) and an
  `InMemoryPreferenceStore`. The first attempt — `UserDefaults(suiteName:)` per
  test — is a trap worth recording: registering a suite creates a *persistent*
  domain, and `cfprefsd` recreates the plist at process exit no matter how
  carefully you call `removePersistentDomain` and `synchronize` first. It left
  three `chord.tests.*` files in `~/Library/Preferences` per run. Only not
  registering a domain in the first place actually works.
- The old `PinnedTests` collapse test was writing to the **real** `UserDefaults`,
  which is how the leak was noticed at all.

### Multiple windows (2026-07-27)

`Window` → `WindowGroup`. Cmd+N opens a real second window; each has its own
Space, selection, sidebar, and find bar, over one shared store.

**The model checked against Arc first, not guessed.** Two Arc windows share one
Space *list* — a Space made in one appears in the other — but each has its own
active Space, its own sidebar collapse/width, and Cmd+1…9 moves only the focused
window. Dragging a tab between windows warns "you might get logged out", i.e. it
is a Space change, not a window primitive. So:

- `TabStore` owns the world: tabs, Spaces, folders, persistence, the sweep.
- `WindowState` owns the view onto it: `activeSpaceID`, `selectedTabID`, sidebar,
  sheets, find, swipe progress.

**Selection reconciliation — the rule worth remembering.** The window performing
a mutation fixes its own selection *with intent* (closing tab 3 selects tab 4).
Every other window has no intent to honour and only needs to stop pointing at
something gone, which `reconcileWindows(excluding:)` does after the mutations
that *remove* things. Adding never invalidates a selection and does not call it.

- `isSelectedByAnyWindow` is what keeps the **sweep** honest: a tab on screen in
  window B is not idle however long ago window A last touched it. Without this
  the sweep archives a page the user is reading. Covered by a test.
- `unloadTab` bails out when another window still shows the tab — tearing the
  view down would blank *that* window.
- `select` no longer captures interaction state for the outgoing tab when another
  window still shows it; the pane is still live there.

**Migration shape.** `TabStore` keeps `primaryWindow` and proxies the old
no-argument API (`selectedTabID`, `activeSpace`, `visibleTabs`, …) onto it, so
~150 existing test call sites and every "the one window there is" caller stayed
untouched. The window-scoped forms take `in window: WindowState? = nil`
defaulting to the primary. **These proxies are scaffolding, not the design** — new
code should pass the window explicitly, and the proxies should go once nothing
outside tests uses them.

- `claimWindow()` is how a scene gets its state: the primary for the first
  window, a fresh registered one after. `WindowGroup` builds content for every
  window and gives no say in which is first, so the scene asks rather than
  decides. Held in the scene's `@State` so it is stable for the window's life.
- Windows are held **weakly** (`WeakWindow`) — a window belongs to its scene, and
  a closed one must not be kept alive by the store's list.
- **`restore()` is a session concern**: only the scene holding the primary calls
  it. The `hasRestored` guard still exists, but a second window should not be
  asking — that exact ambiguity is what kept this app on a single `Window`.
- The command bar panel is built once and reused, so it cannot store a window.
  `CommandBarTarget` is a small observable box set on every presentation;
  without it a bar opened from window 2 opened tabs in window 1.
- Menu commands moved off `NSApp.mainWindow` to `@FocusedValue`, and `NSApp
  .mainWindow` → `NSApp.keyWindow` for panel parenting.
- **Cmd+N is now New Window** (Arc's binding, and the platform's). "New Blank
  Tab" moved to Cmd+Shift+N. It was only ever on Cmd+N because there was no
  window to open.
- `RootView.body` blew the type-checker budget *again*; the three sidebar-hold
  `onChange`s collapsed into one `isSidebarHeldOpen`. Same rule three times, so
  this is smaller and clearer as well as compilable. If you add a modifier to
  that body and get an error pointing at an unrelated line, this is why.

**Verification.** 381 tests (373 + 8, seven of them multi-window: distinct claims,
different Spaces at once, per-window Cmd+1…9, per-window new tab, close
re-pointing another window, sweep skipping a tab visible elsewhere, Space delete
re-homing, per-window find). `prepush.sh` green. Against the real app: File ▸ New
Window produces a genuine second window (2 on-screen windows via
`CGWindowListCopyWindowInfo`), and both menu items carry the right key
equivalents (⌘N / ⌘⇧N read back from `AXMenuItemCmdChar`).

**Not verified, worth a manual minute:** the ⌘N *keystroke* end-to-end — the menu
item works and the key equivalent is registered, but a synthetic AppleScript
keystroke did not fire it (⌘S/⌘Y do, so it may be `openWindow` and synthetic
events). Also unverified visually: that the second window paints its content
rather than the `Color.clear` shown while `claimWindow()` resolves — clicking
into it does hit a real element, but no screenshot was taken. Note
`System Events`' `every window` reports **0** for this app while CoreGraphics
reports the real count; use the latter, and `AXFocusedWindow` for the former.

### Proxies deleted — the window is now required (2026-07-27)

The `primaryWindow`-backed conveniences on `TabStore` are gone from the shipping
targets. `in window: WindowState` has no default any more, so "which window did
you mean" is a compile error rather than a silent answer.

- **The scaffolding moved to `ChordTestSupport`**
  (`TabStore+SingleWindow.swift`), which only the *test* targets link. A headless
  test genuinely has one window, so `store.selectedTab` stays readable there;
  the same expression in `ChordUI` or the app does not compile. All 381 tests
  needed **zero** edits. `ChordTestSupport` gained a `ChordStore`
  dependency — no cycle, because nothing in `Sources` links it.
- **Verify the enforcement with a concrete type, not `Any`.** A first probe of
  `-> Any? { s.selectedTab }` compiled and looked like a leak — it was binding
  the *unapplied method* `(WindowState) -> Tab?`. Only `-> ChordCore.Tab?`
  proved the property is genuinely invisible.
- **Removing the properties was not enough**, which the probe also caught:
  `closeTab(id)` still compiled because the `in window:` *defaults* were still
  there. Both had to go.
- Sites that legitimately have no originating window now say so out loud rather
  than defaulting: `restore()` and `application(_:open:)` and Little Chord's
  promote/surface all name `primaryWindow` with the reason. Little Chord promoting
  into the primary while a second window is focused is a **known limitation**,
  commented at the call site.
- Two `WindowState? = nil` remain and are correct:
  `reconcileWindows(excluding:)` (nil = no acting window, i.e. the sweep) and
  `TabStore.init(primaryWindow:)` (nil = make one).
- Engine callbacks now carry their origin: `paneRequestedNewTab` gained
  `fromPane:`, so `window.open()` opens its tab in the window showing the page
  that called it rather than the first one. `extensionActiveTab(inSpace:)` and
  the extension activate/close paths resolve through `window(inSpace:)`.
- Menu actions funnel through one `withFocusedWindow` helper, so the focused-
  window question is answered in a single place.

### `prepush.sh` was reporting OK on a failed app build

Found while running the above. The app step was
`xcodebuild ... | grep -E "error:|warning:|BUILD" || true`: under `set -e` the
pipeline's status is *grep's*, and `|| true` discarded even that, so a failing
`xcodebuild` still fell through to `echo "==> OK"`. The package and test steps
were always fine — only the app build was unguarded, and it is the step most
likely to break on its own (project file, entitlements, Xcode version).

Now it captures to a temp log and propagates xcodebuild's own status. Verified in
both directions: a deliberate syntax error in `AppDelegate.swift` exits 1, and a
clean tree exits 0. Worth knowing if you ever trusted a green prepush that
predates this.

### Cross-window tab drag (2026-07-27)

The gesture itself needed no new plumbing: the drag is already AppKit
(`TabDragSource` writes a real `NSPasteboardItem`, `SidebarDropTarget` reads it),
and an `NSDraggingSession` crosses windows within an app for free. `draggingTabID`
lives on the store, so the destination window shows its drop targets while a drag
started in another window is in flight.

What was missing was the *model* side.

- **A drop is no longer "within this tab's own Space".** `reorderTab` reads
  `moving.spaceID`, so a tab dropped into a window showing a different Space
  renumbered itself invisibly in the Space it came from — a silent no-op from the
  user's side. The sidebar now calls `dropTab(_:into:at:in:)`, which compares the
  tab's Space against the *destination window's*.
- **Crossing Spaces is a profile change, so it asks first.** Each Space has its
  own `WKWebsiteDataStore`; the page is rebuilt against different cookies and a
  signed-in session does not survive. `PendingTabMove` on the destination
  `WindowState` puts the dialog up; Arc prompts for the same reason and says the
  same thing.
- **Same Space, two windows** shows the same list in both, so a drop between them
  is an ordinary reorder plus selecting what was dragged. No prompt.

**The hole this closed was one multi-window opened.** Dragging into another
window's *content area* (drag-to-split, 4.5) was previously unreachable across
Spaces — one window meant the sidebar only ever showed one Space, so no drag
could carry a tab across one. With two windows it can, and
`split(_:byMoving:)` would have closed the source tab and rebuilt its URL as a
pane in the target's Space, changing the data store with no warning at all. It
now routes through the same prompt, hence `PendingTabMove.Destination`
(`.section` vs `.splitInto`) rather than a bare section + index.

**Deliberately left alone:** dragging a tab onto a *Space button* in the switcher
still moves it with no prompt. Same hazard, but it is a targeted gesture onto a
Space the user named, it predates this change, and adding a dialog there is a
behaviour change to an existing feature rather than part of this one. Worth
revisiting if the inconsistency grates.

Nine new tests: same-Space reorder without prompt, cross-Space prompt-then-move,
confirm, cancel, section preserved across the move, and the four split-drop
cases. 390 total, `prepush.sh` green.

### Blank-window bug, found by manual testing (2026-07-27)

Driving the multi-window smoke checklist with `cliclick` turned up two of three
windows rendering **blank** — empty content area, working sidebar, no crash and
no log. `WindowState`'s own doc comment had it backwards: a `WKWebView` is an
`NSView` with exactly **one** superview, so a tab selected in two windows shows
in whichever drew last and leaves the other empty. A tab is on screen in at most
one window; the model has to guarantee it.

Three defects fed it, all in selection assignment, all fixed in
`fix: one tab is shown in at most one window`:

1. `restore()` never reconciled the other windows. macOS restores a second scene
   at launch, which calls `claimWindow()` *before* the async restore has loaded
   any Spaces — so it held nil/nil and nothing ever fixed it.
2. `reconcile` read its Space through `?? spaces.first` without writing it back,
   and `nil` slipped past the "is my Space valid" check — which is why the
   restored window stayed unrepaired.
3. Every selection-assigning path could pick a tab another window already had.
   `claimWindow` adopted the primary's tab outright.

Now: `claimWindow` reconciles rather than adopting, `reconcile` prefers a tab no
other window holds and opens a fresh one when none is free, and `select` hands a
contested tab over and re-points the window that lost it. Invariant:
`windowShowing(_:excluding:)` is nil for every window's own selection.

The DEBUG overlay (⌃⌘P) now shows, per window, its identity / Space / selection /
**`also showing it`**. That last count made this diagnosable and must stay **0** —
screenshots could not, because windows shuffle z-order between captures and a
blank window is indistinguishable from an unloaded one.

### Current state — where multi-window stands

Milestones M1–M7 are done (see earlier entries). Multi-window is functional and
manually verified through the checklist's §A–§D:

- **Verified working:** ⌘N (keystroke included), second-window rendering,
  per-window sidebar / Space / find independence, cross-window tab drag with the
  cross-Space profile prompt (confirm + cancel), the split-drop variant of that
  prompt, and ⌘Y routing to the focused window.
- **Re-run after the blank-window fix (2026-07-27):** the §D ⌘D / ⌘⇧D menu
  items and SMOKE §E now pass in the live app. ⌘D/⌘⇧D act on the focused
  window's selection and leave the other window's selection alone. §E: closing
  the second window leaves the first working; quit+relaunch brings both windows
  back **painting** (the blank-window bug's exact scenario) with `also showing
  it 0` in each; deleting the Space a window sits in re-homes it to a surviving
  Space instead of blanking. Per-Space login isolation holds with two windows
  visible at once (same site, one logged in, one signed out).
- **Still unverified in the live app:** the two-*distinct*-Google-accounts form
  of the isolation check (needs a second real sign-in — credentials) and the
  extensions-under-two-windows check (this profile has **no** extensions
  installed — `extensionEnablement` empty, no manifests — so there is nothing to
  load; install one first). Both are unit-tested.

**Known gaps and deferrals**, in rough priority. **Read the next section before
acting on any of these — #1–#5 were all closed by the batch that follows;** the
list is kept because it is what the batch was aimed at.

1. **Empty area below the tab list is not a drop target** — a drop there is
   silently ignored, which reads as a broken drag. Most browsers accept a drop
   anywhere in the list. Small papercut, worth closing.
2. **Little Chord and app-opened URLs land in the primary window**, never the
   focused one — the panel does not track a window. Commented at the call sites.
3. **Dragging a tab onto a Space button does not prompt** on a cross-Space move,
   unlike every other cross-Space drag. Inconsistent; deliberately left.
4. **Window layout is not persisted** (which Space/tab each window had). macOS
   restores the *scenes*, but each comes back reconciled to a default selection.
   Real persistence would be a v9 migration.
5. **`SMOKE.md` note corrected**: relaunch restores *two* windows via macOS scene
   restoration, not one — Chord persists no layout of its own. Earlier entries
   here that imply single-window-on-relaunch are stale.

### Post-multi-window feature batch (2026-07-27)

Six items off the multi-window backlog, in one session. All packages build with
warnings-as-errors, the app builds, and `./scripts/prepush.sh` is green (407
tests). Not yet committed.

- **#2 Sidebar drop-target papercut** — a drop in the empty area below the tab
  list was silently ignored. `ephemeralList` (a greedy `ScrollView`) split the
  leftover height with a trailing `Spacer`, leaving that gap outside the
  overlaid `SidebarDropTarget`. The ScrollView now fills the region
  (`.frame(maxHeight: .infinity)`, Spacer removed) so the drop target covers it;
  `insertionIndex(forY:)` already clamps to the end, so a drop there appends.

- **#3 Little Chord / app-opened URLs → focused window** — the store now tracks
  the last-focused `WindowState` (`focusedWindow` / `windowDidBecomeFocused`,
  fed by RootView on `didBecomeKey`); `WindowRegistry` (ChordUI) maps a
  `WindowState` to its `NSWindow` for bring-forward. `LittleChordController.promote`
  and `AppDelegate.application(_:open:)` target `focusedWindow`, not the primary.
  Tested in `MultiWindowTests` (tracks last-focused; weak fallback to primary).

- **#4 Space-button cross-Space drag prompts** — dropping a tab on a Space button
  went straight to `moveTab` with no confirm. New `PendingTabMove.Destination`
  case `.space` + `dropTab(_:ontoSpace:in:)` routes it through the same prompt as
  the sidebar/split paths (own-Space drop is a no-op). Tested.

- **#5 Window layout persistence (v9)** — new `windowLayout` table (ordinal,
  activeSpaceId, selectedTabId), `WindowLayout` model, `WindowLayoutRepository`
  + `SQLiteWindowLayoutRepository`. Restore applies layouts to already-registered
  windows in order and queues the rest; `claimWindow` pops the queue for scenes
  that claim after restore; both paths guard the one-tab-one-window invariant
  (`applyLayout` falls back to `reconcile` on a contested/stale tab or missing
  Space). Saved via the debounced `performSave`; `selectSpace`/open/close now
  schedule a save. Migration fixture test + restore tests. Schema is now **v9**.

- **#7 Camera + microphone** — `NavigationCoordinator` implements
  `requestMediaCapturePermissionForOrigin…` returning `.grant`; entitlements
  gain `device.camera`/`device.microphone` and Info.plist gains
  `NSCamera/NSMicrophoneUsageDescription`. Meet's camera/mic now reach the OS TCC
  prompt. **Screen sharing is infeasible**: `WKMediaCaptureType` has only
  camera/microphone and public WKWebView exposes no display-capture hook
  (verified against WKUIDelegate.h) — "Present now" cannot be supported without
  private API. Not faked.

- **#6 Web notifications** — public WKWebView has no notification hook, so
  `NotificationBridge` shims `window.Notification` and bridges over message
  handlers (show = plain handler; `requestPermission` = with-reply handler) to
  `NotificationController` (app layer), which posts via `UNUserNotificationCenter`
  and routes a click back to focus the tab and fire the page's `onclick`
  (`TabStore.handleNotificationClick`). This is notifications while the app is
  running and the page is open — **not** background Web Push (that needs
  Safari-gated APNs). Needs the user's macOS notification permission at runtime.

**Live-verification gaps** (need OS-permission grants only the user can give, so
left to the operator): #6 notifications end-to-end (grant notification
permission, observe a banner + click routing) and #7 camera/mic on a real site
(Google Meet). The app launches cleanly with the new per-web-view script/handler
registration and media delegate — the regression that mattered.

**Xcode project note:** `NotificationController.swift` was added to
`Chord.xcodeproj/project.pbxproj` (the app target lists files explicitly — not
a synchronized group — so a new file must be referenced there to build). The
repo's git rule excludes the pbxproj from commits; this addition needs to ride
along (or be re-added in Xcode) or the app target won't compile the file.

### Site permissions, notifications, UA, and media (2026-07-27 → 2026-07-31)

Everything below shipped after the multi-window batch and was **not** in this
file until 2026-07-31, when the docs were brought back in step with `main`. Order
follows the commits.

- **Web notifications (`d58787a`, `a161b42`, `084fd84`) — ADR 015.** Public
  `WKWebView` has no notification hook (checked against `WKUIDelegate.h`), so
  `NotificationBridge` shims `window.Notification` at document start in all
  frames and bridges to `NotificationController` →
  `UNUserNotificationCenter`; a click routes back through
  `TabStore.handleNotificationClick` to focus the tab and fire the page's
  `onclick`. Two handlers, deliberately different: `chordNotifyShow` is one-way,
  `chordNotifyPermission` is **with-reply** (the page is awaiting an answer) and
  carries an `op` — `query` reads the remembered decision without prompting,
  `request` may prompt. **Not Web Push**: the page must be open. The first cut
  seeded permission from the OS grant, which is app-wide — Slack re-asked on
  every visit and one grant spoke for every site; that is what the per-site model
  below replaced.
- **Per-site camera/mic/notification permissions (`9270bcc`, `084fd84`) — ADR
  014, schema v10 → v11.** The previous behaviour was a blanket `.grant` in
  `NavigationCoordinator` — every site could open the camera unasked. Now one
  model covers all three kinds: `SitePermissionKind` / `SitePermissionPrompt` /
  `SitePermissionRecord` in `ChordCore` (WebKit-free), suspended requests
  resolved through `TabStore.requestSitePermission` / `resolveSitePermission` and
  a single `SitePermissionSheet`, decisions keyed on **(Space, origin, kind)**.
  `v10_site_permissions` adds the table; `v11_site_permissions_per_space`
  re-scopes it, adopting existing rows into the first Space rather than dropping
  them (same shape as v6 — §7.2 forbids deleting user data in a migration).
  Settings → Privacy & Data lists and revokes them. Verified live: Google Meet
  prompted once, granted, joined; relaunch joined with no prompt.
- **Microphone in Release (`0fe71b7`).** Worth remembering, because the shape
  recurs: **Hardened Runtime and App Sandbox use different keys for the mic.**
  Release (Hardened Runtime on) needs `com.apple.security.device.audio-input`;
  the sandbox key is `com.apple.security.device.microphone`. Camera shares one
  key across both, so camera worked while mic did not. Both are declared now.
  Neither `swift test` (unsandboxed) nor a Debug build could catch this class of
  bug; only a production build could. **(Updated 2026-08-20:** Debug and Release
  now share all three device keys + Hardened Runtime, so a Debug build catches it
  too.**)**
- **User-Agent setting (`f5e05b7`, `ef38189`).** Settings → General: Default /
  Chrome / Firefox / Safari-iPhone / Custom, the custom field pre-filled with the
  current UA so it is edited rather than invented. Global and applied on the next
  load, **plus the §9.6 per-domain override map** (`UserAgentOverride`,
  add/remove rules in Settings → General, matching in
  `WebKitEngine.setUserAgent`). Related, and already
  a memory the user hit twice: **Google Meet breaks under the Firefox UA**
  ("Couldn't start video call") — that is UA sniffing, not permissions.
- **YouTube ad skipping (`2620f4e`, `ec24bee`) — ADR 013.** A page-side script,
  not the content blocker, which cannot reach first-party video ads. Skips when a
  Skip button exists, and for unskippable ads both seeks to the end **and** runs
  playback at 10× — the seek alone does not work, because the ad module runs its
  own timer off media playback rather than `currentTime`. Rate is restored to 1×
  on the first non-ad tick and on `ended`, since ad and content share one
  `<video>`. Hardened since (intermittent "ads not skipped / not fast-forwarded"
  reports): the rate is **re-asserted on every tick** (YouTube syncs its own rate
  back to 1×, killing a once-only bump), every `<video>` is blasted (YouTube
  A/B-tests a separate ad element; the watch page also carries an ambient
  background video), skip-click no longer early-returns before the fallback, and
  the seek only runs when `0 < duration ≤ 60` so stitched/SSAI ads can't jump the
  content. Recurring upkeep lives in the **`chord-browser-youtube-ads` skill**
  (`.agents/skills/`) — YouTube changes selectors constantly, so it's on the
  ~2-week maintenance cadence.
- **Rename + version (`8d07cae`, `e7f0a2e`).** `PRODUCT_NAME`/marketing version
  set for the Chord identity; bundle id deliberately unchanged (see
  `docs/branding/BRANDING.md` — it keys the on-disk profile).
- **Per-codec decode diagnostics (`c41cc9a`)** — see the AV1 note near the top of
  this file. `WebEngine.codecSupport` → `TabStore+Diagnostics` → the `Cmd+Ctrl+P`
  overlay, DEBUG-only.
- **`managedMediaSourceEnabled` (`2108474`).** One line in
  `WebKitEngine.makeConfigurationTemplate`, set on `config.preferences` **by KVC
  string key**. There is no typed accessor in any SDK header, which makes it the
  single place the project reaches past §11's "never invent WebKit API". Flagged
  rather than buried: if WebKit ever removes the key, KVC raises
  `NSUnknownKeyException` while building the configuration template — i.e. it
  would present as a crash at first web view, and no test covers it, because
  `swift test` never builds this template. If the app starts dying on launch
  after an OS update, suspect this line first.

### Self-signed code signing: tried, reverted (2026-07-31)

Aimed at the keychain prompt V6 uncovered — a rebuilt ad-hoc app is a *different*
code identity, so the vault item's ACL no longer matches and macOS asks for the
login-keychain password.

The mechanism worked: a self-signed certificate produces
`designated => identifier "com.rizal.chord" and certificate root = H"…"`,
identical across rebuilds. **The Debug bundle killed it.** It ships a nested
`Chord.debug.dylib`, and re-signing the app alone leaves that dylib on its old
signature; dyld then refuses to load it — *"mapping process and mapped file
(non-platform) have different Team IDs"* — which the user sees only as "Chord
cannot be opened because of a problem". The real reason is in
`~/Library/Logs/DiagnosticReports/Chord-*.ips`, and that file is the only way to
diagnose this class of failure.

Signing the nested dylibs first did not fix it, and neither did re-signing
ad-hoc by hand: the bundle stayed unlaunchable until a full
`xcodebuild clean build`. **If a broken bundle needs recovering, clean-build it —
do not try to repair the signature.**

Doing it properly means changing signing in `project.pbxproj` so Xcode signs the
whole bundle consistently, which this repo's git workflow deliberately keeps out
of commits. Reverted entirely: script deleted, certificate removed from the
keychain, app clean-rebuilt and verified running.

**Superseded 2026-08-20:** the project now signs with a real Apple Development
identity (`DEVELOPMENT_TEAM = 74XUPW85K2`), giving a stable designated
requirement without the nested-dylib problem. The earlier attempt's real mistake
was hand-signing the bundle instead of removing `project.pbxproj`'s
`CODE_SIGN_IDENTITY[sdk=macosx*] = "-"` override — with that gone, Xcode signs
app and nested dylibs consistently and dyld is happy. No "Always Allow" ritual
anymore. An allow-any-application ACL stays refused.

### File-backed logging — os.Logger mirrored to a rotating file (2026-08-06)

`os.Logger` has been write-only on this machine since day one (`log show` /
`log stream` unreadable), so every debug read went through screenshots. Now every
log line is mirrored to a file the agent can read back:
`Application Support/Chord/Logs/chord.log`, rotating at 5 MB (keeps
`chord.log.1`).

**One new bottom-layer package, `ChordLogging`** (Foundation + `os` only, sits
beside Core; Core stays Foundation-only). `AppLog.category(name)` returns a
value-typed `Category` with `.debug/.info/.notice/.error/.fault`; each package's
`enum Log` is now just `static let store = AppLog.category("store")`, so call
sites keep the `Log.store.error("…")` shape. The write path is a single
nonisolated `write(level:category:message:)` that logs the whole line to
`os.Logger` at `.public` (unified log stays readable on healthy machines) and
hands the formatted line to `FileSink` — a `DispatchQueue`-confined singleton
that appends on a background queue and swallows all I/O errors (a log failure
must never affect the browser). Installed once in `AppEnvironment.live()`.

**The `\(x, privacy: .public)` qualifiers were stripped** (~32 call sites). They
only compile in os-logging contexts — verified empirically — and the file mirror
wants the raw text anyway; logging the whole line at `.public` preserves unified-log
readability. This is why call sites now look like `Log.store.error("pane \(id)")`.

`OSSignposter`s are untouched (they were never the problem). 4 tests
(`ChordLoggingTests`: sink off until installed, file write, rotation at cap).
`swift test` 562, prepush green.

### Collapsed sidebar keeps a loading indicator (2026-08-06)

The only loading bar lived in `NavigationBar`, which is inside `SidebarView` —
so collapsing the sidebar took the loading feedback away with it. Fix: the web
card now owns its own top-edge progress bar (`ContentProgressBar`), visible only
while `isSidebarCollapsed && !isRevealed` — exactly the states where the
sidebar's bar is off screen. One indicator on screen at a time: revealed or
docked sidebar → the sidebar's bar; collapsed-and-hidden → the card's bar.
Same data and §6.4 rule as the sidebar's bar (observes the focused pane's
`PaneRuntime`, redraws only itself), same Space tint, 2 pt, Reduce-Motion
aware; clipped to the card so it doesn't overhang the rounded corners, and
`allowsHitTesting(false)` so it never eats a click. Gated by a bool passed from
`RootView`, so the UI logic stays where the collapse state lives. No new tests
(views are verified live in this project); prepush green at 562.

### Command bar: `Cmd+L` pre-fills the URL, and re-present can no longer lose focus (2026-08-13)

Two user-reported command bar bugs, both driven live via accessibility
automation (`AXTextField` value + selection, keystrokes landing in the field):

- **`Cmd+L` opened an empty bar.** The menu item called `toggle` without a query;
  only the toolbar address button passed one. The menu path now computes the
  focused tab's URL (`ChordCommands.currentURLString`, the same expression the
  address button uses) and hands it to `toggle(initialQuery:)`, which gained the
  parameter. `Cmd+L` now opens with the current URL **selected** — first keystroke
  replaces it, matching the address button.
- **The bar stopped taking focus when the sidebar New Tab button re-presented
  over an already-open, focused bar.** The button calls `present` (not `toggle`),
  and `CommandBarPanel.present` does `makeFirstResponder(content)`, which steals
  first responder from the field editor. Because `@FocusState` was already `true`,
  re-requesting focus in `reset()` was a no-op — SwiftUI never re-applied it, and
  the editor never regained first responder (verified: 10/10 retry iterations
  logged `isFocused=true` but `firstResponder=NSHostingView`). `reset()` now checks
  the **actual** AppKit first responder and, when `@FocusState` cannot move it,
  routes focus straight to the field's `NSTextField` (`findTextField` walks the
  hosting view) via `makeFirstResponder` — deterministic, timing-independent.

The `reset()` focus loop now retries until the field **editor** (`NSText`) is
really the panel's first responder, then runs `selectAll` — so pre-fill selection
also no longer races focus. `Cmd+T`, `Cmd+L`, and the sidebar New Tab button all
land keyboard focus and accept typing on every open, including rapid re-presents.
601 tests, prepush green.

### YouTube fullscreen video was black until relaunch — and is now not (2026-08-11)

User-reported: sometimes the YouTube player went **fully black** in video
fullscreen (the player's own fullscreen button). Esc/F restored the page, but
re-entering fullscreen was black again, and only **quitting Chord** fixed it —
reloading the tab did nothing. Root cause, and the reason reload could not help:
it is a WebKit compositing bug, not a page bug.

- **Mechanism (documented in `WKWebView.fullscreenState`'s header):** when an
  element goes fullscreen, WebKit replaces the `WKWebView` in the host hierarchy
  with a placeholder, moves the web view into a WebKit-owned fullscreen window,
  and moves it back on exit. The view must survive that reparenting with its
  layout intact.
- **Why it broke here:** the web view was AutoLayout-governed. `_saveConstraintsOf:`
  preserves only the *immediate* superview's constraints, so a view whose size is
  owned by constraints from a higher ancestor — exactly what SwiftUI's hosting
  view sets up — comes back at a collapsed `0×0` frame. The `:fullscreen`
  element then sizes against a zero viewport and the video renders black,
  persistently, until the process restarts. Upstream bug **webkit.org/b/313802**
  (NEW, macOS 26), which documents this exact workaround.
- **Fix (ADR 019):**
  - `WebSurfaceContainerView.install` no longer pins the web view with Auto
    Layout. It uses **frame + autoresizing `[.width, .height]`** — a full-bleed
    fill identical in result, and the documented survival mechanism for the
    placeholder dance. The rounded-corner clip stays on the container, so the
    card look is unchanged.
  - `LiveWebView` now **KVO-observes `fullscreenState`**; on `.notInFullscreen`
    it re-anchors the view to the container's bounds and forces a repaint (the
    "adjust/restore your native UI" the header asks for), and logs every
    transition so a recurrence is diagnosable.
- 3 tests (`WebSurfaceContainerTests`) assert the autoresizing install, the
  re-anchor, and the no-op-when-unsized guard. Prepush green at 601. **Verified
  live by the user 2026-08-11** — the black fullscreen no longer reproduces.
  If it ever recurs after an OS/WebKit update, the log line
  `re-anchoring web view for pane …` marks the same failure; the workaround
  remains harmless even after Apple fixes the bug upstream.

### Release 1.3.0 (build 11) — tagged `v1.3.0` (2026-08-22)

**Web geolocation release.** `navigator.geolocation` now works for Google Maps,
Apple Maps web, and any other geolocation-using site. The route to it was
non-obvious and is worth remembering.

- **The native hook does not exist on macOS.** `WKUIDelegate`'s geolocation
  permission delegate (`requestGeolocationPermissionFor`) was private SPI for
  years and only public since Feb 2026 (WebKit PR #58447, bug 140208) — absent
  from this SDK's public *and* private headers. Wired the SPI by declaring the
  selector ourselves, but a live test failed hard: **"Google Maps does not have
  permission to use your location", no TCC prompt, no delegate call.** Root
  cause: WebKit's built-in CoreLocation provider is iOS-only
  (`WKGeolocationProviderIOS`), so on macOS the UIProcess never routes a
  geolocation request to the delegate. Orion's approach is not portable to the
  system WebKit.
- **The shim is the only supported route.** `navigator.geolocation` is replaced
  in the page (`GeolocationBridge` user script) and answers from the host's own
  `CLLocationManager` (`ChordLocationProvider`) over a with-reply message
  handler — the Electron-on-macOS approach applied to WKWebView. Three ops:
  `query` (remembered per-origin decision, seeds
  `navigator.permissions.query({name:'geolocation'})`, no prompt), `request`
  (the existing ask-once per-(Space, origin) site-permission path, now with a
  `.geolocation` kind — ADR 014 shape), and `position` (one fix; the first call
  surfaces the OS TCC prompt, waited on before the fix is requested so the first
  attempt succeeds). `watchPosition` polls in-page, so leaving the page stops it.
- **Platform plumbing.** `NSLocationWhenInUseUsageDescription` in Info.plist
  (the TCC string) and `com.apple.security.personal-information.location` in
  the entitlements so WebKit's WebContent child can reach CoreLocation — the
  same unsandboxed-child derivation the camera/mic keys use. The SPI stays wired
  as belt-and-suspenders for a WebKit build that does route geolocation
  natively.
- **Verified live by the user** — Google Maps prompts once, the OS TCC prompt
  follows, and the blue dot lands. 4 store tests
  (`GeolocationPermissionTests`: ask-once grant/deny, state query, no-repo
  fallback).

`MARKETING_VERSION`/`CFBundleShortVersionString` `1.2.0` → `1.3.0`,
`CURRENT_PROJECT_VERSION`/`CFBundleVersion` `10` → `11` in
`Chord.xcodeproj/project.pbxproj` and `ChordApp/Info.plist`. **638 tests, 95
suites, prepush green.**

### Release 1.2.0 (build 10) — tagged `v1.2.0` (2026-08-21)

**Arc-style split closing + engine state hygiene release.** Three commits land
before this tag: `feat: Arc-style split close + pane-level undo, engine state
hygiene` (836ae66), `feat: debug overlay shows interaction-state cache; fix soak
script` (2c45a6b), and this version bump.

- **Arc-style split close.** Cmd+W / the close button / a swipe on a split tab
  close only the **focused pane**, leaving the rest — Arc behaviour. The
  whole-tab close was extracted as `closeTabRemovingEveryPane`, which
  drag-to-split still uses for its source tab (ADR 020).
- **Pane-level Cmd+Shift+T undo.** `recentlyClosed` is a unified `.tab`/`.pane`
  stack; reopening a closed pane re-inserts it at its previous position and
  re-focuses it. The pane is captured *before* eviction — the `about:blank`
  teardown navigation was overwriting the recorded URL (found via a real-engine
  E2E test). Private panes are never recorded.
- **Engine state hygiene.** `engine.forget` clears a truly-closed pane's cached
  state (interaction state, last-known URL, mute, sleep timer); the
  `interactionStates` cache is LRU-capped at 20; `LiveWebView.tearDown()` calls
  `closeAllMediaPresentations()` so a closed media tab releases its buffers.
- **Observability.** The Cmd+Ctrl+P debug overlay now shows `interaction blobs`
  (cached vs. cap) and `forgotten panes`.
- **Soak script fixes.** `scripts/soak.sh` pointed at the old sandbox container
  (empty since the app went unsandboxed) — now reads the real
  `~/Library/Application Support/Chord`; `restore()` uses `.backup` instead of
  `cp` (the WAL-corruption trap).
- **Soak re-run (30 min).** App process flat at 65 MB — the state-hygiene fixes
  hold. WebKit-helper total grows only during active Space switching and
  plateaus idle (process-reuse cache, not an app leak).

`MARKETING_VERSION`/`CFBundleShortVersionString` `1.1.5` → `1.2.0`,
`CURRENT_PROJECT_VERSION`/`CFBundleVersion` `9` → `10` in
`Chord.xcodeproj/project.pbxproj` and `ChordApp/Info.plist`. **634 tests, 94
suites, prepush green.**

### Release 1.1.5 (build 9) — tagged `v1.1.5` (2026-08-20)

**Unsandboxing release.** Chord is distributed direct/notarized (Developer ID),
not through the Mac App Store (which requires sandboxing), so the App Sandbox
is dropped — the same trade Chrome/Firefox/Edge make. `com.apple.security.app-sandbox`
and the now-moot sandbox-scoped keys (`network.client`,
`files.user-selected.read-write`, `files.downloads.read-write`, `print`,
`device.camera/microphone/audio-input`) are removed from
`ChordApp/Chord.entitlements`; camera/mic/print/downloads still work via TCC and
the Info.plist usage strings. Because the browser can now spawn child processes
and write anywhere, an unsandboxed host is also the prerequisite for any future
native-messaging integration (e.g. a password-manager bridge).

On-disk data moves out of the sandbox container: a one-time in-app migration
(`AppEnvironment.live()` → `migrateOutOfSandboxContainerIfNeeded`) moves the
Application Support contents, WebKit store, and preferences from
`~/Library/Containers/com.rizal.chord/Data/...` to the real `~/Library/...` on
first launch. Idempotent and non-fatal per item. `scripts/reset-data.sh` now
clears the real unsandboxed paths (and any leftover container).
`MARKETING_VERSION`/`CFBundleShortVersionString` `1.1.4` → `1.1.5`,
`CURRENT_PROJECT_VERSION`/`CFBundleVersion` `8` → `9` in
`Chord.xcodeproj/project.pbxproj` and `ChordApp/Info.plist`. 626 tests, 94
suites, prepush green.

### Release 1.1.4 (build 8) — tagged `v1.1.4` (2026-08-20)

Rebrand + identity release. Two prior commits land before this tag:
**`refactor: rename Little Arc to Little Chord`** — the floating-panel feature
drops the Arc-era name for the app's own brand (identifiers `LittleArc` →
`LittleChord`, display text, files; stored `prefs.littleArcPanelWidth/Height`
keys kept so the saved panel size survives). **`refactor: rename internal code
name Browser to Chord`** — the codebase's internal identity moves to the
user-facing brand in one pass: the 10 Swift modules (`BrowserCore` →
`ChordCore`, etc.), the app target (`BrowserApp` → `ChordApp`, `ChordApp.swift`,
`struct ChordApp`, `Chord.entitlements`, `Chord.xcodeproj`), the Xcode
target/scheme/product and package links, and the data identity —
`PRODUCT_BUNDLE_IDENTIFIER` `com.rizal.browser` → `com.rizal.chord`, the
Application Support folder (`applicationName` "Browser" → "Chord"),
`browser.sqlite` → `chord.sqlite`, `browser.log` → `chord.log`. Proper noun
"Chord Browser" and third-party "KeePassXC-Browser" preserved. A one-time
migration (`scripts/migrate-bundle-id.sh`) moves the sandbox container,
UserDefaults, and unsandboxed dev path from the old bundle id to the new; vault
passwords migrate in-app at launch via `KeychainSecretStore.migrateVault`
(secrets are Keychain-service-scoped, unlike the sandbox container).
`MARKETING_VERSION`/`CFBundleShortVersionString` `1.1.3` → `1.1.4`,
`CURRENT_PROJECT_VERSION`/`CFBundleVersion` `7` → `8` in
`Chord.xcodeproj/project.pbxproj` and `ChordApp/Info.plist`. 626 tests, 94
suites, prepush green.

### Release 1.1.3 (build 7) — tagged `v1.1.3` (2026-08-20)

Bugfix release: **closing a tab now keeps the selection within the tab's own
section** (favourites grid / Pinned list / loose tabs) instead of hopping into
another tier. Root cause: `visibleTabs` sorts every section by one shared
`order`, but each section renumbers independently from 0, so ties made the
"neighbour in the closed slot" / "last remaining" fallback land on a tab from a
different section — e.g. closing a loose tab with a favourite at an equal order
focused the favourite rather than the adjacent loose tab. `closeTab` (the loose
removal path) and `unloadTab` (the favourite/Pinned close path) both now prefer a
same-section successor, falling back to the flat order only when the section
empties. `MARKETING_VERSION`/`CFBundleShortVersionString` `1.1.2` → `1.1.3`,
`CURRENT_PROJECT_VERSION`/`CFBundleVersion` `6` → `7` in
`Chord.xcodeproj/project.pbxproj` and `ChordApp/Info.plist`. Regression tests
added to `PinnedTests`. 624 tests, 94 suites, prepush green.

### Release 1.1.2 (build 6) — tagged `v1.1.2` (2026-08-20)

Bugfix release: **the command bar's search fallback now pins to the top of the
results** instead of sorting last, matching the typed-address fallback — typing
a search query and pressing Return no longer means scrolling to the bottom of
the list first. Both `navigate` and `search` fallbacks insert at index 0 in
`CommandBarRanking.suggestions`; open tabs/history still follow, ranked by
score. `MARKETING_VERSION`/`CFBundleShortVersionString` `1.1.1` → `1.1.2`,
`CURRENT_PROJECT_VERSION`/`CFBundleVersion` `5` → `6` in
`Chord.xcodeproj/project.pbxproj` and `ChordApp/Info.plist`. Ranking tests
updated to assert the new slot. 621 tests, 94 suites, prepush green.

### Release 1.1.1 (build 5) — tagged `v1.1.1` (2026-08-18)

Feature release: **swipe-to-close** — a rightward swipe on a pane with no back
history closes the tab or Little Chord panel (WebKit's native back-swipe
untouched), with a disable flag in Settings → General → Gestures
(`prefs.swipeToCloseEnabled`, default on). `MARKETING_VERSION`/
`CFBundleShortVersionString` `1.1.0` → `1.1.1`, `CURRENT_PROJECT_VERSION`/
`CFBundleVersion` `4` → `5` in `Chord.xcodeproj/project.pbxproj` and
`ChordApp/Info.plist`. Build verified against the built app's Info.plist.
621 tests, 94 suites, prepush green.

### Release 1.1.0 (build 4) — 2026-08-18

Feature release: **user-renamed tabs** (schema v14). `MARKETING_VERSION`/
`CFBundleShortVersionString` `1.0.1` → `1.1.0`,
`CURRENT_PROJECT_VERSION`/`CFBundleVersion` `3` → `4` in
`Chord.xcodeproj/project.pbxproj` and `ChordApp/Info.plist`. Build verified
against the built app's Info.plist. 614 tests, 93 suites, prepush green.

### Release 1.0.1 (build 3) — tagged `v1.0.1` (2026-08-14)

Version bump only: `MARKETING_VERSION`/`CFBundleShortVersionString` `1.0` →
`1.0.1`, `CURRENT_PROJECT_VERSION`/`CFBundleVersion` `2` → `3` in
`Chord.xcodeproj/project.pbxproj` and `ChordApp/Info.plist`. Build verified
against the built app's Info.plist. First tag since `v1.0.0`.

### YouTube page freeze after an ad is dismantled — the anti-adblock wall is now removed, not hidden (2026-08-14)

User report: after an ad was skipped/fast-forwarded on first load, the whole
watch page went dead once the ad ended — no scroll, no click — until the tab was
closed. The cause was **not** the ad path: skipping/blasting an ad made YouTube
raise its "ad blockers are not allowed" **enforcement wall**, a *modal
iron-overlay*. Our CSS only hid the wall's dialog
(`tp-yt-paper-dialog:has(ytd-enforcement-message-view-model)`), but hiding its
element leaves the overlay open underneath — YouTube pins a full-screen
`tp-yt-iron-overlay-backdrop` (swallows every pointer event) and sets `body`
`overflow:hidden` (locks scroll). The overlay's close path never runs for a
CSS-hidden element, so the page stayed frozen after the ad.

The wall is now **dismantled, not hidden** (`dismantleEnforcementWall`, watched
by a `MutationObserver` on `document.documentElement`, `childList`+`subtree`):
- Removes `ytd-enforcement-message-view-model`, climbing to its
  `TP-YT-PAPER-DIALOG` host so the overlay stack isn't left holding an orphan.
- Drops a *visible* `tp-yt-iron-overlay-backdrop` (it's a singleton the overlay
  manager re-creates, so later dialogs like Share/Settings still work).
- Restores `documentElement`/`body` `overflow` by hand (the overlay's close
  handler never fires for a removed element).
- Best-effort resumes the paused player (`video.play()` behind autoplay rules).

The CSS hide stays as a fallback. Test anchor added
(`dismantlesEnforcementWall`), skill `chord-browser-youtube-ads` updated (wall
row, failure-mode table, probe `wall` field, post-ad interactivity smoke check).
**Verified live 2026-08-14**: page scrolls/clicks normally after a skipped ad,
no regression in ad skipping or mute. Prepush green at 602.

### YouTube ads are now muted while they fast-forward (2026-08-11)

At 10× the ad's audio blasted through for the ~1.5 s it took an unskippable ad
to die — loud enough to be the thing people complained about. ADR 013's "does
not mute" was a deliberate earlier choice; this reverses it. The video is
force-muted while an ad is up (`muteForAd`, re-asserted every tick like the
rate), and the **previous** `muted` value is saved at ad start and restored with
the rate (`restoreRate`). That saved value is exactly `AudioMuteController`'s
applied state on the element — both scripts set `<video>.muted` page-side — so
the user's own per-tab mute always survives: a muted tab stays muted, an unmuted
tab is audible again the instant the ad clears. The only corner case is a mute
toggle during the ~1.5 s blast, whose saved value is then stale and needs one
more toggle; accepted as negligible. Test anchor added (`mutesAdsAndRestores`),
and **verified live 2026-08-11**: an ad is silent while it blasts, and the tab's
own mute state is unchanged afterward. Prepush green at 598.

### Link context menu: Open in New Tab / New Private Window (2026-07-31)

Right-clicking a link offered only WebKit's own menu plus "Open in Little Chord".
**"Open Link in New Tab" is Safari's item, not WebKit's** — tabs are the app's
concept, so the engine never provides one. Both new items follow the seam that
was already there for Little Chord (`ContextLinkMonitor` posts the href from a
capture-phase listener, `ChordWebView.willOpenMenu` decides visibility from
WebKit's own menu-item identifiers, the URL is read at click time).

- **Open Link in New Tab** → `paneRequestedBackgroundTab(url:fromPane:)` →
  `newTab(…, selecting: false)`. Background, and in the window showing the page
  the link came from — so in a private window it stays private. `newTab` gained
  a `selecting:` parameter (default true, so nothing else changed); the extension
  host is told the tab opened but not that it activated, because it did not.
- **Open Link in New Private Window** → `paneRequestedPrivateWindow(url:)` →
  `markNextWindowPrivate(opening:)` + a new `privateWindowPresenter`, set by
  `AppRootView` because SwiftUI's `openWindow` exists only in a scene's
  environment. Same shape as `littleChordPresenter`.

**The URL rides on the enum case** — `WindowKind.private(url:)` — rather than in
a second stored property beside the latch. The first cut had both cleared by one
`defer`, so `claimWindow` read the URL *after* it had been wiped and the window
opened on the new-tab page. A test caught it; carrying the payload on the case
makes the pair impossible to separate.

2 tests (543 total, prepush green), the background-tab one verified red against
sending it to the primary window in the foreground.

**NOT verified live — the one thing this project insists on.** The Mac locked
mid-session before the menu could be right-clicked on screen. Owed: right-click a
link and confirm the three items appear in order, that New Tab opens in the
background in the same window, and that New Private Window opens the *link*
rather than the new-tab page.

### The Space switch now moves (2026-08-01)

Switching Space only ever cross-faded the sidebar *gradient* — nothing travelled,
including during a swipe, where the finger dragged a colour blend and no content.
All three ways of switching now slide horizontally.

**One mechanism, deliberately.** `SpaceSwitchAnimator` drives the same
`spaceSwipeProgress` the trackpad gesture already drives, so a keyboard switch, a
click in the switcher, and a swipe are the *same* movement and cannot drift apart
as any of them is tuned. `SidebarView` turns that value into an offset and a
fade; nothing else knows how it is drawn.

**A switch is two phases**, because one does not read as travel: spring the
outgoing Space out to `±1`, commit, then *jump* the progress to the far side
(unanimated, off screen) and spring back to rest. Without the second phase the
new Space is simply present rather than arriving — a cut. The jump is invisible
because it happens to content already outside the sidebar. The swipe's release
path calls the same second phase, which it never had: a committed swipe used to
stop at "gone" and let the next Space appear.

**Only the sidebar moves.** The web content card hosts a live `WKWebView`, and §5
is explicit that layer transforms there cost the compositor fast path — so it
swaps as before. Arc slides its sidebar too. The travelling sections are
`.clipped()`, or they paint over the page for the length of the animation.

Reduce Motion collapses both phases to near-instant through the existing
`Motion.respectingReduceMotion`, so the setting still means what it says.

**Verified by the user by hand** — the honest form of verification for an
animation. Worth recording for the next attempt: `screencapture` cannot catch a
0.32 s spring (each still takes ~0.4 s, so the first frame already shows the
destination at rest). Slowing `Motion.spaceSwitch` to ~2.4 s, capturing, and
restoring it is the way to photograph one — and the restore is the step to not
forget.

### Downloads land in the real ~/Downloads again (2026-08-01)

Found while probing Peek. Every downloaded file was going to
`~/Library/Containers/com.rizal.chord/Data/Downloads/` — a path Finder's
Downloads never shows — so a download looked like it had silently failed.

**The entitlement was never the problem; the path lookup was.**
`FileManager.urls(for: .downloadsDirectory, in: .userDomainMask)` is rewritten by
the sandbox to the container, while `files.downloads.read-write` grants the real
folder. `DownloadCoordinator.userDownloadsDirectory()` now reads the home
directory from `getpwuid`, which the sandbox does not rewrite, and falls back to
the old lookup if that ever fails — a wrong directory beats no downloads.

M4's checklist recorded a live download to `~/Downloads`; either that check
looked at the container path too, or the behaviour changed under it. Worth
knowing that a green checklist line does not always mean what it says.

**`swift test` cannot catch this class of bug** — it runs unsandboxed, where the
old lookup returns the right answer. The 2 unit tests assert what is checkable
without a sandbox (the resolution names no `Library/Containers` path, and an
explicit directory still wins, which is what `E2EHarness` relies on); the proof
is the live run: an 8 KB file downloaded in the real app landed in `~/Downloads`,
byte-identical by `shasum`, with nothing in the container.

**"Completed — Zero kB", fixed the same day.** `updateBytes` ignores anything
arriving once the item is no longer active, and a download finishing inside one
chunk may deliver no KVO tick at all — so the row reported nothing for a file
plainly on disk. `recordFinalSize` now takes the count from the download's
progress at `downloadDidFinish`, falling back to the **file on disk**, which is
the ground truth. Live: a 65,536-byte file reads "Completed — 66 kB". The e2e
download test now asserts `bytesReceived`, and was verified red (0 vs 3500).

**A rebuild re-asks for Downloads access, and an unanswered prompt fails the
download.** Writing to the real `~/Downloads` is TCC-gated, and an ad-hoc
signature changes every build, so macOS treats each rebuild as a new app and
prompts again — the same mechanism as the keychain dialog. While the prompt sits
unanswered the destination callback is blocked and the download ends as "The
request timed out". Click Allow, then retry; it is not a code fault.

### Peek: a hover was downloading files, and firing on links you passed over (2026-08-01)

Two fixes to the ⌘-hover preview, both from a probe rather than a hunch: a local
page with a link to a 4 KB `application/octet-stream` file, a logging server, and
`CGEvent` mouse moves that actually carry the Command flag (a plain `cliclick`
move does not, so the page sees `metaKey == false` and Peek never fires — that
cost the first attempt).

**1. A ⌘-hover downloaded the file.** No click anywhere. Three hovers produced
three files — `peek-probe.bin`, `-1`, `-2` — and three entries in the Downloads
popover. The peek pane is an ordinary pane, so its navigation hit the response
policy, which turns anything WebKit cannot render into a `WKDownload`.

Fixed with a pane-level flag: `WebEngine.setPreviewOnly(_:paneID:)`, set by a new
`TabStore.peekSurface(for:)` and cleared in `discardLittleChord`. The response
policy cancels instead of downloading for those panes. **Little Chord keeps the
ordinary behaviour** — you clicked a link to get there, and can click one inside
it; a hover cannot consent to anything.

The fetch itself still happens, and cannot not happen: WebKit has to make the
request to learn the MIME type. So a peek is a real visit — worth remembering
next to "glance".

**2. No dwell delay.** `PeekLinkMonitor` posted on the *first* `mousemove` over a
link with ⌘ down, so sweeping across a list of links opened a preview per link,
each a real web view and a real page load. Now a 250 ms settle, cancelled if the
pointer moves on, and a twitch inside the link being previewed does not restart
it.

**Verified live after the fix**: the hover still previews on a deliberate rest;
the binary link fetches but writes nothing and creates no download entry; three
fast sweeps across both links open nothing at all.

2 e2e tests (556 total, prepush green) — the preview pane cancels, and a *normal*
pane still downloads, so the guard cannot quietly become a blanket ban. The first
was verified red against the original bug.

**Found while probing, since fixed (below):** downloads were landing in the
sandbox container, not `~/Downloads`.

### 30-minute soak re-run — the §6.1 gate means something again (2026-08-01)

The last soak was 2026-07-25. Since then: web notifications, per-site
permissions, the entire password vault (V1–V7), private windows, and per-domain
UA rules. Numbers in [SMOKE.md](SMOKE.md); the short version is **pass, with no
leak and no new steady-state cost**.

- App process **42 MB at start, 51–72 MB during, 51 MB at end** (target 150 MB).
- Total footprint **~694–716 MB, flat**, ending within 1 MB of its minute-1
  value (target 1.2 GB).
- Idle CPU **0.78%** over a 120-second cputime delta — under the 1% ceiling,
  above the 0.5% target, which is where the M7 and content-blocking soaks also
  landed. That target is a no-animation baseline and this fixture holds live
  pages.
- The 51/72 MB oscillation is which Space is on screen, not drift: the fixture's
  Spaces differ in live panes and one tab is a 4-pane split. Both values recur
  throughout and the run ends on the lower one.

Fixture was 3 Spaces / 21 tabs / 40 panes via `scripts/soak.sh seed`; the real
session was backed up to `chord.sqlite.presoak` and restored afterwards
(`integrity_check` ok, 2 Spaces / 10 tabs back, and a favourite that had been
navigated during the UA check was returned to its pinned URL).

### Per-domain User-Agent rules — §9.6, at last (2026-08-01)

The spec asked for this in §9.6 ("add a per-domain user-agent override map
**rather than a global spoof**") and what shipped first was the global spoof. It
fixes one site and breaks another — Google Meet refusing to start a call under
the Firefox UA is the standing example, and it has cost this project time twice.

- **`UserAgentRules`** (Core, pure): `normalise` accepts a pasted URL or a bare
  domain; `match` covers subdomains but **only on a dot boundary**, so
  `google.com` never matches `evil-google.com`; **the most specific rule wins**,
  so `meet.google.com → Default` carves an exception out of `google.com →
  Chrome`. `resolve` falls back to the global setting.
- **Applied per navigation**, in a new `decidePolicyFor navigationAction` on
  `NavigationCoordinator`. `customUserAgent` is read when the request is built,
  so setting it in the policy is too late for *that* request: when the UA
  changes, the navigation is cancelled and re-issued. Only for **GET** in the
  **main frame** — re-issuing a POST would silently drop the body.
- Settings → General → **Per-Site Rules**: domain field, preset picker, add and
  delete.

**Two bugs found while building it, both worth remembering:**

- **`customUserAgent` reads back as `""`, not `nil`, when unset.** So "did the UA
  change?" was always true, and the policy cancelled and re-issued *every*
  navigation forever. It presents as a page that never arrives, with no error.
  The e2e UA test caught it; a `print` in the policy showed the same URL being
  decided seven times. `applyUserAgent` now normalises empty to nil.
- **The settings sheet was silently clipping its own content.** `GeneralSettings`
  ended in `Spacer(minLength: 0)`, which inside the sheet's `ScrollView` absorbs
  the overflow instead of letting it scroll — the new section was rendered and
  unreachable. Removed. The other three sections still have that spacer and are
  short enough not to notice; they are a papercut waiting for the next addition.
- **An e2e test wrote to the developer's real `UserDefaults`.** `E2EHarness` now
  swaps in an `InMemoryPreferenceStore` *and* clears what the property
  initialisers already loaded from the real one — the initialisers run before any
  injection can happen. The symptom was a UA test failing on a rule it never set,
  left behind by a different test in an earlier run.

**Verified live (2026-08-01)** against `postman-echo.com/get`, which echoes the
request headers, with the global setting left on Default throughout:
a rule of **Chrome** → the echo reports Chrome; switching the same rule to
**Safari — iPhone** → the echo reports the iPhone UA on the next load; **deleting**
the rule → back to the browser's own `Version/26.5 Safari/605.1.15`.

12 tests (554 total, prepush green): 10 in `UserAgentRulesTests` (normalising,
the near-miss table, most-specific-wins, per-domain Default beating a global
spoof), 1 store test, and 1 **e2e** test asserting the header on the wire — the
only layer that can prove the resolved UA survives the navigation policy. The
matcher was verified red against both a bare `hasSuffix` and a first-match-wins,
and the e2e test against the empty-string bug.

### Private (incognito) windows — ⌘⇧N (2026-07-31)

**A private window is a window locked to a throwaway private `Space`.** That one
decision is the whole design: everything durable here is already Space-scoped —
`Tab.spaceID`, history, site permissions, the extension host's window-per-Space
model, and the data store itself, which `DataStoreRegistry` has built as
`.nonPersistent()` for an `isPrivate` Space since M2 (§3.3, ADR 006). The engine
half was already there; **nothing had ever set the flag.** So this was wiring a
switch that was already installed, plus suppressing every write path.

The Space is created in `claimWindow()`, appended to `spaces` (deliberately, so
the dozens of "resolve a Space by id" call sites keep working), and destroyed in
`unregister()`. `visibleSpaces` is what display and persistence enumerate.

**Decisions, made with the user before building:** ⌘⇧N takes the conventional
binding and "New Blank Tab" moves to ⌘⌥N; the window is locked to its own Space
(no switcher, no ⌘1…9, no pinned tiers, fresh cookies); the vault **fills but
never offers to save**.

**The channel is a one-shot latch** (`markNextWindowPrivate()`), not
`WindowGroup(id:for:)`. Two reasons, both about how this app already opens
windows: SwiftUI *dedupes* value-based windows, so a second private window with
an equal value would front the first; and a presentation value participates in
**scene restoration**, so macOS would hand "private" back at launch — the one
thing that must never resurrect a private session. The primary window is never
private, and `restore()` clears the latch.

**Suppression, one guard per funnel:** `persistSpaces` (→ `visibleSpaces`),
`performSave` (tab filter — both repository writes are delete-all-then-insert, so
filtering the input is complete), `captureWindowLayouts` (skip + renumber
ordinals), `captureLiveState`/`persistInteractionState` (a blob carries URL,
scroll, and form contents), `recordVisit`, the sweep's *candidate* list (not just
the archive write — `isSelectedByAnyWindow` protects only the selected tab),
`handleSubmittedLogin`, `recentlyClosed`, `resolveSitePermission`, `setPinned` /
`setBookmarked`, and a restore-side filter that drops a private Space found on
disk. Downloads are deliberately **not** suppressed — a saved file is a file.

**`reconcile`'s Space fallback is the most dangerous line in the change.** It was
a bare `spaces.first`, so a normal window whose Space vanished could adopt the
private one. Scoped now, and `applyLayout` too.

**`WebKitEngine.removeData(for:)` had a real bug for this feature**: it returned
early for a private Space *before* `dataStores.forget`, so a closed private
session's `.nonPersistent()` store stayed cached for the life of the process. The
forget moved above the guard.

**Two leaks the live drive found that the tests did not:**
- The private Space appeared in **every other window's Space switcher** — the UI
  enumerated `store.spaces`. Caught by looking at a screenshot of the normal
  window while the private one was open.
- The **command bar ranks open tabs from every Space**, so a normal window could
  have jumped straight into a private tab. `suggestions(for:in:)` is now scoped
  by the window's kind, and a private window sees no history or archive.

**Verified live** (screenshots, `sqlite3`, and the AX menu attributes):
1. File ▸ New Private Window, with the key equivalents read back — New Window ⌘N,
   New Private Window ⌘⇧N, New Blank Tab ⌘⌥N. The ⌘⇧N *keystroke* is not
   synthesizable, exactly as recorded for ⌘N; the menu item is.
2. The private window opens **signed out of Google** while a normal window is
   signed into the same account — the isolation, in one screenshot.
3. Its sidebar has no switcher, no favourites, and carries the honest footer.
4. While it was open: `space where isPrivate=1` → **0**, no `pane` row for its
   page, no `historyEntry` for it, and `windowLayout` counted only the normal
   windows.
5. Closing it left both normal windows painting, with a clean switcher.

Not re-driven by hand: quit-with-a-private-window-open (nothing private is on
disk, and the restore filter is unit-tested) and the save-bar suppression.

17 tests in `PrivateWindowTests` (541 total, prepush green). Eight were confirmed
red against deliberate breaks — the latch, the reconcile scoping, the layout
filter, and the space/tab/history/sweep/vault/command-bar guards. Two of them
were **found to be passing for the wrong reason** while doing it: the layout test
discarded its window (windows are held weakly, so there was nothing to filter),
and the first isolation test never reached the fallback line it claimed to cover.
Both were rewritten until the break actually turned them red.

### Password vault V7 — the lock (2026-07-31)

The last phase. The vault now locks, and a locked vault will not fill.

**Three ways it locks, and only the first is configurable.** An idle timeout
(`VaultLockTimeout` in Core, Settings → Passwords, default 15 minutes, with an
honest "Only on sleep or screen lock" instead of a "Never"), plus sleep, screen
lock, and fast user switching — those three are not settings, because they are
the cases where the user has demonstrably walked away. The event locks are wired
in `AppDelegate.attachVaultLockObservers` (`NSWorkspace.willSleep` /
`screensDidSleep` / `sessionDidResignActive`, plus the distributed
`com.apple.screenIsLocked`), which is where they belong: `ChordStore` imports
no AppKit.

**Nothing polls.** `isVaultLocked` is recomputed at each vault touchpoint and
when a view asks (`refreshVaultLock()`), never on a timer — a repeating timer
writing observable state would redraw the chrome forever for a value that only
matters at the moment someone uses the vault (§6.4).

**The one judgement call worth not reversing by accident: `.unavailable` fills.**
With no biometry *and* no device passcode there is nothing to authenticate
against, so the fill proceeds rather than the vault becoming permanently
unusable — the attacker such a gate would stop already has the machine. `reveal`
still refuses in that case, because it is the one place a password becomes text
on screen. Both halves have a test.

`fillCredential` now returns **`CredentialFillResult`** (Store) rather than the
engine's `LoginFillOutcome`: a locked vault is not something the engine knows
about, and "the lock stopped this" needs saying differently to "the fields are
gone". Its `.filled(username:password:)` and `.originMismatch` cases keep the old
shapes, so the V4 e2e tests were untouched.

**A V6 bug the live drive found:** after saving a password, the fill key stayed
hidden until the tab navigated again — the per-pane refresh is driven by the page
*reporting* something new, and saving changes the answer with the page unchanged.
`refreshFillableCredentialsEverywhere()` now runs after a save and after a
delete. Verified red against the bug.

**Verified live in the real app**, each step screenshotted, using a throwaway
credential saved on `the-internet.herokuapp.com` (a public test login page with
published dummy credentials; deleted afterwards, `credential` back to 0 rows):

1. The vault is **locked at launch**; the toolbar key renders as `key.slash`.
2. Clicking it raises the real prompt — *"Chord is trying to unlock your saved
   passwords"*, with **Use Password…** beside Touch ID, which is the passcode
   fallback the done-when asks for.
3. Authenticating fills the form and the key turns unlocked.
4. **Cancelling fills nothing and says so** — the popover reads "Chord did not
   fill anything — the vault stayed locked because authentication was cancelled."
   It shipped clipped to one truncated line first: a popover sizes to its
   content, and `Text` given only a `maxWidth` collapses to the 24 pt anchor. It
   needs a fixed `frame(width:)`. Only visible on screen.
5. **Lock Now**, the **idle timeout** (a 1-minute setting locked it while a
   dialog sat on screen), **screen lock**, and **display sleep** each flipped an
   unlocked vault to locked, watched in Settings. Screen lock was driven by
   posting `com.apple.screenIsLocked` from a separate process — it *does* reach
   this sandboxed app — and sleep by `pmset displaysleepnow`.
6. The timeout preference survives a rebuild (`prefs.vaultLockTimeout`).

Steps 3 and 5 need an *unlocked* vault, which needs a real fingerprint, so they
were driven with a temporary auto-approving `VaultAuthenticator` in
`AppEnvironment` — **since reverted and clean-rebuilt** (the same scaffold-then-
revert shape as 7.5c). The keychain dialog appeared on each rebuild exactly as
documented; it was **denied**, not answered with a password, which is why the
fill in that run wrote nothing — the lock state is decided before the Keychain is
ever read, so the check still held.

11 new tests (524 total, prepush green), and three of them were confirmed red
against deliberate breaks: the fill gate removed, the idle clock frozen, and
`lockVault()` made a no-op.

### Password vault V6 — fill affordance, multi-step logins, and management (2026-07-31)

Three things, and the vault is now usable end to end in the real browser.

**The fill button** (`CredentialFillButton`, in the navigation bar) appears only
when the page shows a login *and* something is saved for that exact origin. One
account fills on click; several offer a menu first. Clicking it **is** the user
gesture threat-model rule 4 requires — there is still no automatic path to
`fillCredential` anywhere in the app.

**Multi-step logins now save a username** (the Google case V5 got wrong). The
collector reports a username-only submission too, and the store remembers the
last username per origin so the password step pairs with it. Kept in memory only:
a half-finished sign-in is not user data. A remembered username never crosses to
another origin, which has its own test.

**Settings → Passwords** lists every saved credential with its host, username, and
last use; **Reveal** is gated behind Touch ID (`VaultAuthenticator`), delete
removes both halves behind a confirmation, and silenced sites can be un-silenced.
Revealing deliberately does *not* count as a use — looking at a password is not
signing in with it, and counting it would make the picker's ordering meaningless.

**A live bug the tests could not have caught.** The fill button did not appear on
a real page, though its two conditions were both true — proved by temporarily
rendering the state on screen, since `os.Logger` is unreadable here. Cause: the
view computed its matches in a `.task(id:)`, and the page's URL and login report
arrive as **separate snapshots**, so the keyed task could settle before either was
final and leave the button hidden on a page that had a saved password. The fix
moves the computation into `TabStore.refreshFillableCredentials`, published on
`PaneRuntime` — the button is now a pure function of observable state with no
async race. **Verified live** afterwards: key appears, click fills.

**Ad-hoc signing costs a Keychain prompt after a rebuild (new finding, 2026-07-31).**
Reading a password saved by an *earlier build* raises the system "Chord wants to
use your confidential information…" dialog asking for the login-keychain password,
because the item's ACL trusts the creating code identity and an ad-hoc signature
changes every build. **The V1 probe missed this** — it tested exactly one rebuild
and got away with it. It does not affect a stable installed build. **Superseded
2026-08-20:** the app now signs with a stable Apple Development identity, so the
designated requirement survives rebuilds and the dialog no longer appears.

9 unit tests (512 total, prepush green), with the carry-over and the auth gate
both verified failing when removed.

### Password vault V5 — capture, the save bar, and the app wiring (2026-07-31)

The first phase you can see. Signing in on a page offers to save the password;
answering saves it; a relaunch offers it back. **`AppEnvironment.live()` now
builds the vault** (`SQLiteCredentialRepository` + `KeychainSecretStore`,
`.strict` origins) and reconciles orphan secrets at launch, so the subsystem is
finally real rather than test-only.

**Capture is page-side and fires on three cues**, because one is not enough:
a real `submit`, a click on a plausible submit control, and Enter in a password
field. Single-page apps often never submit a form — the button posts with
`fetch()` and the fields vanish — and losing the credential on exactly the sites
most likely to have one is not acceptable. Duplicates are expected and collapsed
in the store.

**Two suppressions decide whether the bar is tolerable**, and both are tested by
deliberately removing them:

- **Nothing is offered when the stored password is unchanged.** Asking every
  single time you sign in to a site you already saved is the behaviour that makes
  people switch a password manager off.
- **"Never" is remembered** (`credentialNeverSave`, schema **v13**) and silences
  the origin. A one-time "Not Now" does not — that distinction has its own test.

An existing login with a *different* password offers **Update**, not Save, and
updates in place rather than growing a second entry. The bar's wording differs
too: overwriting a working password by accident is worse than declining to save a
new one.

**The password is deliberately kept out of `@Observable` state.**
`CredentialSavePrompt` carries origin, host, username, and `isUpdate` only; the
secret sits in a private side table on `TabStore` keyed by prompt id, and is
dropped in *every* branch of the answer including the ones that do not save. A
`print(store)` or a crash log therefore cannot contain it.

`credentialNeverSave` is global rather than per-Space, unlike ADR 014's camera and
microphone grants: "do not offer to save here" is a statement about the *site*,
not about which identity you are using.

5 e2e tests (503 total, schema v13, prepush green), including V5's literal
done-when — sign in, offer, save, relaunch, offered back with the password intact.

**Not verified live.** The e2e server is HTTP and the vault is HTTPS-only in the
app, so the save bar has never been seen on screen. It needs a real sign-in on a
real site to confirm it appears and reads well. Also still missing: **any way to
fill from the UI** — V4's mechanism has no affordance, so a saved password cannot
yet be used. V6 should carry that.

### Password vault V4 — filling (2026-07-31)

`LoginFormFiller` + `WebEngine.fillLogin` + `TabStore.fillCredential`. The
mechanism is proven end to end; **nothing is wired into `AppEnvironment` yet**, so
none of it is reachable in the app until V5–V6 add UI.

**The whole difficulty is that `input.value = x` does not work on a modern page.**
React (and anything with a value tracker) installs an *instance* property
override that caches the last value it saw, and ignores an `input` event whose
value matches the cache. A direct assignment goes through that override, updates
the cache, and the framework concludes nothing happened — the field *looks*
filled and the app submits an empty string. The fix is to call the **prototype**
setter, which bypasses the instance override and leaves the tracker stale, then
dispatch `input` and `change` by hand because a programmatic change fires
nothing.

The e2e page reproduces that tracker exactly. **Verified failing against both
bugs**, and the shape of the failure is the point:

- naive `el.value = x` → the plain form still **passes**, the tracked form fails.
  That is precisely how this bug behaves in the wild: fine on simple sites,
  silently broken on React.
- no events dispatched → both fail.

**The origin is re-checked inside the engine, against the live `WKWebView`, at
the moment of writing** — not trusted from the offer. A page can navigate between
the two, and trusting the earlier decision is how a manager fills a bank password
into whatever loaded next. Rule 5 is re-checked in the page too: a field hidden
since the report is not filled.

**Threat-model rule 2 versus the test server.** The e2e server is plain HTTP on
loopback, and the vault refuses non-HTTPS origins. Rather than weaken the rule or
hide a `#if DEBUG` inside it, there is now an explicit `CredentialOrigin.Policy`:
`.strict` everywhere (the default argument, and what the app constructs) and
`.allowingInsecureLoopback` set in exactly one place, `E2EHarness`. Two unit tests
exist solely to stop that opt-in becoming the default, and to keep it narrow —
`http://localhost.evil.com` is still refused.

**Snag worth knowing:** a second `ChordDatabase` over the same file fails with
"database is locked" (WAL contention). `E2EHarness` now exposes its `database` so
a test needing its own repository shares the one connection.

6 new tests (498 total, prepush green).

### Password vault V3b — the page-side collector (2026-07-31)

`PasswordFormMonitor`: a user script that collects a descriptor per input and
posts it, plus the wiring through `PaneSnapshot.loginForm` →
`PaneRuntime.loginForm`. **The script decides nothing** — `LoginFormClassifier`
(V3a) judges, which is what keeps the hard part testable without a browser.

Same family as `MediaActivityMonitor` (ADR 008) and `NotificationBridge`
(ADR 015): per-view content controller, handler removed in `tearDown()`, and a
`window.__chordLoginForms` singleton so re-injection at `atDocumentStart` is
idempotent. **Main frame only** (threat-model rule 3 — a credential is never
filled in an iframe, so there is no reason to look in one).

Three things the corpus forced, none of which a spec-reading implementation would
have:

- **Walks open shadow roots.** Reddit's login has zero inputs in the light DOM.
- **Live visibility** from rects + computed style, not attributes.
- **`MutationObserver`, debounced 150ms.** Every site in the corpus is an SPA
  whose form does not exist at `DOMContentLoaded`. Reports are deduplicated by
  signature, or a mutating page would post a message per animation frame.

The element handle is an **expando on the node** (`el.__chordFieldID`), not an
`id` attribute: writing an id into the page is a visible side effect that can
collide with the site's own CSS or JS.

5 e2e tests against real WebKit and real HTTP (492 total, prepush green), and
both risky features were **verified failing when removed**: deleting the shadow
traversal turns the Reddit-shaped test red, and stubbing out the MutationObserver
turns the late-rendering test red. Unit tests could not have caught either.

**V4 (fill) is next and is where the remaining risk sits** — setting a value that
React and friends actually notice needs the native-setter dance, which is why it
is an e2e concern rather than a unit-test one.

### Password vault V3a — the classifier, and what real login pages look like (2026-07-31)

The risky half of V3, done first and deliberately: **decide** which fields are a
login, validated against a corpus captured from the sites the user actually logs
into. The page-side collector is still to come.

**A spike loaded eight real login pages in a real `WKWebView` and dumped a
descriptor per input.** Every rule in `LoginFormClassifier` traces to one of these
findings — none of it is from reading the HTML spec:

| Site | What it actually does |
|---|---|
| **Reddit** | **0 inputs in the light DOM.** 46 shadow hosts; the fields exist only inside open shadow roots. Without shadow traversal the page is invisible to us. |
| **Google** | Renders a **hidden decoy** password field (`hiddenPassword`) on the username step. |
| **GitHub** | Ships three invisible `required_field_*` **honeypots**. Filling one is how a password manager gets its user flagged as a bot. |
| **Instagram / Facebook** | `autocomplete="username webauthn"` — multi-token, so `autocomplete == "username"` finds nothing. |
| **Mixpanel** | Password field is in the DOM from the start but invisible until the email step passes. |
| **npm** | **No `autocomplete` attributes at all** — name and label are the only signals. |
| **GitLab** | Served no login form to an automated WKWebView at all (bot wall). Not in the corpus. |

**The load-bearing rule is one line: invisible fields are ignored entirely.** That
single filter defeats Google's decoy, GitHub's honeypots, and Mixpanel's
not-yet-revealed field at once, and it is threat-model rule 5.

Also handled: multi-step logins (a username-only step and a password-only step are
both fillable, `isMultiStep`), signup/change-password forms (`new-password`, or two
visible password boxes — never filled from the vault), and one-time-code fields,
which must never be treated as a password even when rendered as `type=password`.

13 tests, 487 total, prepush green.

**Worth recording, because it is the working agreement earning its keep:** breaking
the classifier two ways showed the visibility filter was properly covered but
**tokenising was not** — the Instagram fixture passed even with `autocomplete`
compared as one string, because that field is *also* called `email` and keyword
fallback rescued it. A test whose only signal is the multi-token attribute was
added, and *that* one goes red. Without deliberately breaking the code, the suite
would have looked complete while proving less than it claimed.

**For the collector (V3b):** it must walk open shadow roots (Reddit), report live
visibility from rects + computed style, and re-run on DOM mutation (every SPA
here). Main frame only.

### Password vault V2 — metadata schema and the join (2026-07-31)

Schema **v12** (`v12_credentials`), the repository, and `CredentialVault` — the
one thing allowed to write both halves. Still no UI and nothing wired into the
app; V3 (form detection) stops for review first.

**Two schema decisions worth not re-litigating later:**

- `lastUsedSpaceId` **nulls** on Space deletion (`onDelete: .setNull`), it does
  not cascade. The vault is global by design, so the Space is a *hint* for
  ordering the picker, never ownership — deleting a Space must never delete a
  password. There is a migration test that deletes a Space and asserts the
  credential survives with a null hint.
- `(origin, username)` is unique, and `upsert` **keeps the existing id** on
  collision. That is not tidiness: a new id on re-save would leave the old
  Keychain item behind as a password the user can no longer see or delete.

**`CredentialVault` writes in a deliberate order in each direction.** Save writes
metadata *then* the secret; delete removes the secret *then* the metadata. Both
orders are chosen so an interruption leaves the *recoverable* state — a visible
credential the user can fix by saving again — rather than an invisible secret
nothing in the UI can reach. `reconcile()` drops secrets with no row, and
deliberately keeps rows whose secret has gone: which account you had on a site is
worth keeping even when the password is not.

A failed secret write rolls the metadata back **only for a newly created
credential**. Rolling back an update would delete a credential the user already
had because a re-save failed — the one rollback that must not happen, and it has
its own test.

25 new tests (474 total, prepush green). **Verified failing against the bug:**
making `upsert` mint a fresh id turns both orphan guards red.

**Snag worth knowing:** the schema version is asserted literally in *two* test
files (`ExtensionEnablementTests`, `GrantedPermissionsTests`), so every migration
has to update both or prepush goes red after everything else looks done.

### Password vault V1 — the secret half (2026-07-31)

Scope and reasoning: [docs/design/password-vault.md](docs/design/password-vault.md).
**V1 only** — storage, models, and the origin rule. No UI, no schema, no fill, and
nothing wired into the app yet; V2 (metadata schema v12) waits for review.

**Two pre-V1 checks, measured against a Release build** (sandbox + Hardened
Runtime + ad-hoc signature, `TeamIdentifier=not set`) with a temporary probe that
was then removed. `swift test` runs unsandboxed and could prove neither:

- **Plain Keychain items work with no entitlement**, and survive relaunch *and* a
  rebuild that changes the code signature. A vault will not be lost on every
  build, which for a project rebuilt several times a day was the real risk.
- **`SecAccessControl(.userPresence)` is unavailable**: `SecItemAdd` →
  `-34018 errSecMissingEntitlement`. Biometry itself is fine
  (`canEvaluatePolicy` true, Touch ID present) — it is the *protected item* that
  needs the data-protection keychain and an application-identifier entitlement,
  i.e. a real signing identity.

That second result **overturned the design's own recommendation**. The plan called
for an OS-enforced gate (the Keychain refusing to release an item without
biometry) precisely because it survives our own bugs. Not available here, so the
Touch ID gate is app-level: `VaultLock` evaluates `LAContext`, then reads an
ordinary item. **It is a UI lock, not a cryptographic one** — it stops a person at
your unlocked Mac, not code running as you — and that sentence belongs anywhere
the feature is described to the user. Moving to access-control items if a paid
identity ever exists is a re-write of every item, not a redesign; the note is in
`KeychainSecretStore`.

**What landed:**

- **`ChordSecrets`**, a new package and the only importer of Security /
  LocalAuthentication — the same one-target-per-OS-boundary rule that gave
  `ChordExtensions` its own target (ADR 011). `SecretStore` protocol,
  `KeychainSecretStore`, `VaultLockPolicy` (pure idle arithmetic),
  `VaultAuthenticator` + `BiometricAuthenticator`.
- **`Credential`** and **`CredentialOrigin`** in `ChordCore` — metadata only,
  Foundation only. The secret never appears on the model, which is what keeps a
  password out of `chord.sqlite`, backups, and `.recover` dumps.
- **Matching is exact origin equality** (scheme + host + port), and the test table
  of near-misses is longer than the happy path: subdomains, suffix attacks
  (`example.com.evil.com`), scheme downgrade, port changes, punycode. **Verified
  failing against the bug** — swapping in the classic suffix match turns the
  subdomain cases red.
- 25 new tests (453 total, prepush green). The Keychain tests hit the **real**
  Keychain under a per-run unique service name, so they never touch the real
  vault and cannot collide between runs.

### Extension popups pin the sidebar open (2026-07-31)

**Bug, found by driving a real password-manager extension.** With the sidebar
collapsed, opening an extension popup and moving the pointer into it closed the
popup instantly. Mechanism: the popup is `WKWebExtension.Action.popupPopover`
shown against the sidebar-header button's `NSView`, and moving the pointer into
the popup *ends the hover that was revealing the sidebar* — the sidebar retracts,
the anchor leaves the window, and AppKit tears the popover down with it. Latent
since 7.5b; it hits **every** extension popup, not one extension.

The fix is the rule `RootView` already had for resize drags and Space sheets, with
a fourth condition: `WindowState.isSidebarHeldOpen` now includes
`isExtensionPopupOpen`. Both moved from the view into `WindowState` — a popup
belongs to one window (invariant 7b), and the move is what makes the rule
unit-testable at all.

Wiring, and why it is a broadcast: `WebKitExtensionHost` becomes the popover's
`NSPopoverDelegate`, reporting open at `show` and close from `popoverDidClose`
(AppKit is the only thing that knows about click-outside and Esc). It fires
`onPopupVisibilityChanged(window, isVisible)`, which `AppEnvironment` turns into a
`.extensionPopupVisibilityChanged` notification; each window's `RootView` filters
on identity against its own window. A plain closure would be **last-writer-wins
across windows** — the second window to open would silently steal the first's.
The window crosses the seam as an opaque `AnyObject` because `ChordStore`
imports no AppKit and must not start.

5 tests in `ExtensionPopupSidebarTests`; **verified failing against the bug** by
deleting the condition (2 of the 5 go red on exactly the popup case), then
restored. 428 tests, prepush green. **Verified live** by the user: popup stays put
with the pointer inside it.

### Bitwarden does not work here — `chrome.offscreen` is unimplemented (2026-07-31)

The second extension-compatibility wall, and worth recording beside the AdBlock
one because the cause is **different** and the reflex "it's the rule limit" is
wrong here.

- AMO ships Bitwarden as **MV2** (persistent background page, `webRequestBlocking`)
  → rejected by our MV3 guard. The Chrome Web Store `.crx` is MV3 and is the only
  one worth testing.
- Loaded into a real `WKWebExtensionController`, the MV3 build reports
  `WKWebExtensionContextErrorDomain` **code 6 — "The background content failed to
  load due to an error"** about 2s after `load`, and its popup then spins forever,
  because every Bitwarden popup waits on the service worker to answer.
- **Root cause: `chrome.offscreen`.** Bitwarden's background bundle calls it 29
  times (plus `sidePanel`, `nativeMessaging`); WebKit does not implement
  `offscreen` and silently drops it from `requestedPermissions`, so the object is
  `undefined`, the worker throws while starting, and background content never
  loads.
- Established by control extensions rather than inference: a minimal MV3
  extension with a service worker loads **clean** (so service workers do work
  here), while one that touches `chrome.offscreen` and one that simply throws at
  top level both produce the *identical* code-6 error.
- **No code fix.** This is Apple's runtime being a subset, the same fact ADR 013
  and the AdBlock note record from other angles. Password managers that use
  `offscreen` for clipboard/crypto (most MV3 ones) will fail the same way; ones
  needing `nativeMessaging` (KeePassXC-Browser) fail too — also unimplemented.
- The probe script that produced this is worth rebuilding when the next extension
  misbehaves; the procedure is in the maintenance skill under "An extension loads
  but does nothing".

**Verification gaps carried out of this batch** (all need a human, not a test):
notifications end-to-end after an OS permission grant was confirmed on
`bennish.net`; the two-*distinct*-Google-accounts form of the isolation check and
the extensions-under-two-windows check remain unrun (no second credential set, no
extensions installed in this profile). No soak has been re-run since the content
blocking one (2026-07-25) — the batch added per-view scripts (notifications) and
a permission path, so a fresh 30-minute soak is the honest next measurement if
anyone wants the §6.1 gate to still mean something.

### Peek was the wrong feature; now it is Arc's Peek (2026-08-08)

The shipped "Peek" was a ⌘-hover preview — hold ⌘ and rest on a link for an inert
popover. It turned out to be what the user did **not** want, and the rework
replaced it with Arc's actual Peek: **a plain left-click on a link inside a
Favourite or Pinned tab lifts the click into a floating panel** instead of
navigating the protected page away. The panel is the same one Little Chord uses —
fully interactive, ⌘O promotes to a real tab, Esc dismisses.

What changed:

- **Trigger moves from hover to click.** The old `PeekLinkMonitor` (mousemove +
  dwell user script), `PeekController`/`PeekPanel`/`PeekView`, and the
  preview-only machinery (`setPreviewOnly` / `isPreviewOnly` / `peekSurface` /
  the hover-cannot-consent download guard) are all **deleted**. A peek is now
  initiated by a click, so it consents to downloads like any panel — the
  `previewPaneNeverDownloads` e2e test is gone with it.
- **Interception is in `NavigationCoordinator`, in both click paths.** A plain
  left-click (no ⌘/⌥/⌃/⇧, not the middle button, GET, http/s) calls
  `delegate.paneRequestedPeek(url:fromPane:)`:
  - same-page navigations in `decidePolicyFor`, and
  - `target="_blank"` / `window.open` in `createWebViewWith`.
  The store decides from the owning tab's **placement**: `.pinned`/`.bookmarked`
  → present the panel and return `true` (cancel the navigation); anything else →
  `false`, click-through as before.
- **Three real-world WebKit quirks, learned in the field** (a user clicking
  LinkedIn/GitHub links inside Gmail):
  1. Gmail renders email-body links with `target="_blank"`, so they arrive via
     `createWebViewWith`, not `decidePolicyFor` — the first interception missed
     them.
  2. Gmail's JS opens those links through `window.open`, which WebKit reports as
     `navigationType == .other` with **no** click/modifier info — so
     `createWebViewWith` accepts `.other` too, with only the store's placement
     check as the gate.
  3. For a synthesized click, WebKit can report `buttonNumber == 1` even though
     the user left-clicked — the gate excludes only the **middle** button
     (`buttonNumber != 2`) rather than requiring `buttonNumber == 0`.
- **The panel remembers its size.** `Preferences.loadLittleChordPanelSize` /
  `save` (two `UserDefaults` doubles, like the sidebar width), exposed on
  `TabStore.littleChordPanelSize`; the controller opens the panel at the saved size
  and saves on `NSWindow.didEndLiveResizeNotification`. Listened on
  `didResize` first and the scale-and-fade entry animation shrank the panel a
  little on every open (each animation frame was persisted) — `didEndLiveResize`
  fires only for a real user drag. `LittleChordPanel.minimumSize` was also raised
  from 420×320 to **560×400**, and the panel clamps any remembered size to it so
  a stale value cannot shrink the panel.
- **Space-aware panel surface.** `littleChordSurface(for:in:)` now takes the Space
  the click came from, so a Peek from a favourite in Space B is already logged in
  to Space B, not whatever the primary window is on. The controller passes the
  source tab's `spaceID` through `present(url:inSpace:)`.

SMOKE section "Peek (link click in a favourite/pinned tab) — 2026-08-08" has the
manual checklist; the store tests are `LittleChordRequestTests`
(`paneRequestedPeek` forwards url+space for a favourite, click-through for an
ephemeral) and `LittleChordTests` (space-aware surface). Verified live by the user:
LinkedIn job links and Gmail/Braincup GitHub links both peek now, and the panel
holds its resized size across opens.

### `window.open()` popups are real web views (2026-08-08)

**Bug, reported live: logging into Shopee Indonesia with Google did nothing.**
The Google tab opened, the user logged in, and then — nothing: Shopee stayed on
the login page and the Google tab lingered. Root cause: `createWebViewWith`
returned `nil` and the store opened a **plain** tab at the URL. That tab had no
relationship to the page that asked, so two OAuth requirements were both
missing:

- `window.close()` is ignored on a normal tab (only script-created windows may
  close themselves), so the popup could never tidy itself up.
- The page's `window.open()` call got no live reference to poll or read the
  auth result from.

**Fix (ADR 018):** `createWebViewWith` now returns a **real `WKWebView`** built
from the opener's configuration (same cookies/session, extension controller),
registered in the pool under a fresh pane id before the store opens the tab —
so the tab surfaces that exact view. `window.close()` reaches
`webViewDidClose` → `panePopupDidClose`, which closes the popup's tab. A
`target="_blank"` anchor and a JS `window.open` are unified onto this one path;
the Peek gate still runs first.

What changed:

- `WebKitEngine.makeAndAdoptPopup` — build, register, adopt, and hand back the
  popup view; UA resolved at creation so the popup's first navigation is not
  cancel-and-re-issued (that detaches the window reference).
- `NavigationCoordinator.webViewDidClose` — new; turns `window.close()` into
  "close the popup's tab". `createWebViewWith` no longer opens a plain tab.
- `TabStore.paneRequestedPopup` / `panePopupDidClose` — host the popup as a tab
  in the window showing the page that asked (private popups stay in the private
  session); `newTab(paneID:url:in:)` carries the popup pane id so the tab shows
  the pooled popup view.
- `paneRequestedNewTab` **removed** — `createWebViewWith` was its only caller.

**WKWebView limitation discovered and documented:** `window.opener` stays `null`
even for these popups — WKWebView does not expose it. That is fine: OAuth flows
rely on the **`window.open()` return value** (`win.closed`, same-origin reads),
which the real popup preserves. ADR 018 and the comments say this out loud.

**Tests (598 passing, 90 suites, prepush green).** Store: `popupBecomesTab`
(hosts the popup pane id), `popupCloseClosesItsTab`,
`popupCloseForMissingPaneDoesNothing`, `popupStaysInItsPrivateWindow`. E2E
(`PopupE2ETests`, real engine + real HTTP): `window.open()` returns a live
reference, the popup loads its destination, `window.close()` closes its tab, and
the opener observes `win.closed === true`. SMOKE has the manual checklist;
verified live by the user — Shopee Google login completes and the popup tab
closes.

---

## Ctrl+Tab MRU tab switcher + page thumbnails (2026-08-23, 1.5.0)

Non-spec, user-requested, Arc-style most-recently-used tab switching, replacing
the old sidebar-order `Ctrl+Tab` cycling.

**Behavior.** A quick `Ctrl+Tab` tap — pressed and released before the ~250 ms
hold threshold — switches straight to the most recently used tab with **no
switcher overlay** (the toggle Arc/Chrome users expect). Hold `Ctrl` past the
threshold and a horizontal row of cards appears, centered on the window —
the tabs the user has actually **opened this session** (their web view was
created, tracked in `TabStore.openedPaneIDs`) in MRU order (most recent first,
**the current tab included at the front and highlighted**), with page thumbnails
and the favicon + web name below. Restored-but-never-shown sidebar tabs stay out
— 30 tabs with 3 opened shows 3 cards, like Arc. The first `Tab` press skips the
current tab; `Tab`/`Shift+Tab` step the row, releasing `Ctrl` commits; a bare
`Ctrl` hold (no Tab) selects nothing. `Ctrl+Shift+Tab` jumps to the
least-recent tab. The menu items stay as the
visible binding and a fallback — the stepping is handled by a key monitor, not
the menu's key equivalent, because a local monitor sees every keyDown before
AppKit's key-equivalent matching (the web view / a focused field / full-keyboard
access can swallow the menu shortcut; that was the "sometimes Ctrl+Tab does
nothing" bug). The monitor also resets its held-`Ctrl` state when the window
resigns key, so a stale release can't mis-fire.

**Keyboard focus on switch.** Tab switching only moved the model's selection —
nothing made the new page the window's first responder, so the spacebar/arrow
keys went nowhere after switching to YouTube. `PaneCard.onAppear` now calls
`focusWebView(for:)` → `WebEngine.focus(paneID:)` →
`window.makeFirstResponder(webView)`, with a one-shot retry when the view is
still attaching. Browsers focus the newly shown page; this is the same.

**Page thumbnails.** `WebEngine.captureThumbnail(for:)` snapshots a pane's page
via `WKWebView.takeSnapshot` at the card's display size (352×220) and reports a
downsampled PNG through `paneDidCaptureThumbnail`. Two hard-won constraints:
(1) only a pane whose view is actually *on screen* can be captured — a background
tab's view is detached from the window, and `takeSnapshot` on a detached view
returns a blank, so the engine refuses captures unless `webView.window != nil`;
(2) a capture taken before the first paint is blank, so captures are delayed
~300 ms after a pane appears, and the engine additionally rejects any image with
no visible content (transparent or single-colour — `hasVisibleContent`). The
store keeps the thumbnails in an observable, LRU-capped cache (40 entries);
a card swaps its favicon-tile placeholder for the real page the moment one
arrives. Thumbnails are in-memory only, captured on show (not periodically and
not for background tabs — both impossible with detached views).

**Performance.** No idle cost — the key monitor is a couple of guards per event
and holds no timer; the 300 ms capture tasks fire once and die. The overlay is
only on screen while `Ctrl` is held; cards resolve their tab from a precomputed
dictionary (O(1) per card, the switcher re-renders on every cursor step).
Capture work is off the tab-switch path.

**Files.** `MRUTabKeyMonitor.swift` + `MRUSwitcherOverlay.swift` (new, ChordUI);
`WindowState` (session state: `mruTabIDs`, `mruCursor`, `isMRUSessionPresented`);
`TabStore+Keyboard` (session commands); `WebEngine`/`WebKitEngine`
(`focus(paneID:)`, `captureThumbnail(for:)`, `hasVisibleContent`); `TabStore`
(thumbnail cache + delegate); `SplitContentView` (focus + refresh on show).

**Tests (672 passing, 100 suites, prepush green).** Store: MRU ordering, quick
tap, hold-and-step, wrap, previous, bare-tap-no-op, cancel, no-session fallback
(toggle), thumbnail capture/refresh/LRU-cap. Engine: `hasVisibleContent`
rejects solid/transparent, keeps real content. SMOKE has the manual checklist;
verified live by the user (thumbnails show page content, spacebar works on the
switched-to page, the switcher rows center).

**Release workflow made standard (this release).** `scripts/release.sh` is now
the one path from "push to GitHub" to a published release (AGENTS.md → "Push to
GitHub / release", the maintenance skill, and `.agents/AGENTS.md` all point at
it): commit feature + docs → `./scripts/prepush.sh` → `./scripts/release.sh
<version>` bumps `MARKETING_VERSION`/`CURRENT_PROJECT_VERSION` (project.pbxproj
+ `ChordApp/Info.plist`), re-runs prepush, commits `release: X (build Y)`, tags
`v<version>`, pushes `main` + the tag → reindex the code graph → `bd dolt push`.

---

## Closing a tab returns to the previously active tab (2026-08-26, 1.6.0)

Non-spec, user-requested. Closing the current tab hands focus to the **tab that
was active just before it** — Chrome/Firefox/Arc behaviour — instead of a
positional neighbour.

**Why.** Opening a new tab from a page and closing it used to land you on a
*positional* neighbour — the tab now sitting in the closed tab's slot (its own
section, same Space). That is Safari's rule, not the one the rest of the
browsers follow: Chrome returns to the most recently used tab, Firefox to the
*owner* tab (`browser.tabs.selectOwnerOnClose`), Arc to the last tab you were
on. The user expected the opener back, and the positional rule disagreed with
every reference browser but Safari.

**Behaviour.** `WindowState.selectionHistory` is an ephemeral, capped (20)
per-window recency stack, most recent first. It is written by `select`,
new-tab (`insertTab`), space switch, Cmd+Shift+T reopen, sweep restore, split
drop, and the close fallbacks (`recordSelection`), and pruned lazily on read.
On close, `previousActiveTab` returns the first entry that still exists, is
visible in the window's active Space, and is **not on screen in another window**
— the one-window-per-tab invariant, since a `WKWebView` is one `NSView` with
exactly one superview and two windows pointing at it leaves one blank. The old
positional rule survives as the fallback when the history has nothing usable
(right after launch, or when every candidate is another window's). It applies to
the whole-tab close (`closeTabRemovingEveryPane`) and the favourite/Pinned
unload (`unloadTab`) alike — the latter widens 1.1.3's "stay in the tab's own
section" rule, which now only guards the no-history case.

**Files.** `WindowState` (`selectionHistory`); `TabStore`
(`recordSelection`, `previousActiveTab`, `positionalNeighbourAfterClose`, and
the call sites in `select`/`insertTab`/`closeTabRemovingEveryPane`/`unloadTab`/
`moveTab`); `TabStore+Keyboard` (reopen), `TabStore+Spaces` (switch),
`TabStore+Sweep` (restore), `TabStore+Split` (drop, pane reopen).

**Tests (681 passing, 100 suites, prepush green).** Store:
`closingSelectedReturnsToPreviousActive`, `closingNewTabReturnsToOpener`,
`closingAChainOfNewTabsWalksBack`, `closingSelectedWithoutHistoryFallsBackToSlot`
(TabStoreTests); `closingLooseTabReturnsToPreviouslyActive` +
the no-history fallbacks kept as `closingLooseTabWithoutHistoryPicksItsRightNeighbour`
and `closingLastPinnedTabWithoutHistoryStaysInThePinnedSection` (PinnedTests —
1.1.3's section-safety is now the fallback, not the rule);
`closingSkipsATabAnotherWindowShows` (MultiWindowTests, the cross-window guard).
SMOKE has the manual checklist; verified live by the user.

## Developer mode, zoom, DRM diagnostics, and action toasts (2026-08-27, 1.7.0)

Non-spec, user-requested. Four features shipped together (they share the
developer-mode toggle):

**Developer Mode** (global, off by default, including release). A toggle in
Settings → General and the Develop menu. When on, the engine sets
`developerExtrasEnabled` on every web view — the private KVC key (no typed
accessor, same pattern as `managedMediaSourceEnabled`) that makes WebKit's
"Inspect Element" context menu appear and lets the inspector open. **Show Web
Inspector** (Cmd+Opt+I) reaches the detached inspector window through the
private `_inspector` object (KVC + `show`); there is no public API, and the
inspector is always a detached window in a WKWebView app. Off is the release
gate: no extras, no inspector, and the DRM error-capture script isn't even
installed.

**Page zoom** (View menu). Cmd+= / Cmd+- / Cmd+0, applied via `WKWebView.pageZoom`
(the layout/viewport level, not text size), on a discrete `PageZoom` ladder in
`ChordCore`. Global, persisted in Preferences, applied at view creation and
pushed to live views.

**DRM Diagnostics** (Develop → DRM Diagnostics, Cmd+Opt+D). A panel that answers
"does Chord's engine + this display chain support what Netflix serves" without
Netflix's removed secret menus. Probes the Netflix profile matrix (HEVC/HDR10
4K, Dolby Vision dvhe/dvh1, AC-3, E-AC-3, AAC) plus AV1/VP9/HEVC/H.264, an HDCP
display-chain probe (1.4/2.2/2.3 — a dock or non-HDCP adapter silently caps DRM
streams to 720p), and live media/EME errors via a new `DRMDiagnosticsMonitor`
user script. The codec/HDCP results are device + WebKit-build + display-chain
properties, so they're probed **once and cached**; the panel reads them from
memory on every subsequent open/tab-switch, only the per-pane error fields are
live. The monitor script + handler are only installed when developer mode is on.

**Action toasts** (top-right). `WindowState.showToast(_:icon:action:)` shows a
transient confirmation in a window's top right ("Zoom 125%", "Copied URL",
"Opened in new tab"). `Toast` is a small value type with an optional click
action; when actionable (e.g. "Opened in new tab") the banner is tappable and
runs the action — `newTab` now returns the new tab's id so the handler can
`select` it on tap. The capsule is the same `.ultraThinMaterial` + Space-tint as
the window border, with icon/text color chosen from the tint's luminance so it
stays readable. Auto-dismiss is a single cancellable `Task` per toast (no
accumulation).

**UA freshness** (from the audit). Bumped `UserAgentPreference.safariVersionToken`
to `Version/26.6 Safari/605.1.15` (shipping Safari is 26.6.2); the single source
of truth stays in `ChordCore/UserAgent.swift`, and the bump procedure is
documented in the maintenance skill.

**Tests (692 passing, 103 suites, prepush green).** `PageZoomTests` (ladder);
`DevModeZoomStoreTests` (dev-mode + zoom reach the engine, inspector gated by
dev mode); `ToastTests` (present/replace + the background-tab toast navigates to
the new tab).

## Close-MRU blank end + Liquid Glass (2026-09-08, 1.9.0)

Two non-spec, user-requested changes, both verified against Arc.

**Closing a favourite/Pinned tab with nothing left to focus leaves the window
blank.** 1.6.0's close-MRU already handed focus to the previously active tab;
the problem was the *fallback* when the recency stack ran dry. The old
section-neighbour rule picked the first remaining tile in the section — but for
a favourite/Pinned the tab is only *unloaded*, not removed, so a section
neighbour is a tile whose live view was just torn down. Worse, `select` on the
fallback instantly revived the just-closed tile, so closing favourites cycled
them forever (mail ↔ music) and never reached blank. The fix removes the section
fallback from the unload path entirely: `unloadTab` purges the closed tab from
`selectionHistory`, clears the selection before `select(_:)` (so the unloaded
tab cannot be re-recorded as "previously active"), and with an empty history
leaves `selectedTabID = nil` — the content area renders nothing, exactly like
Arc. `closeLeftBlankPresenter` (a store-level callback wired by the app to the
command bar) offers a destination, Cmd+T-style, on that blank window. Closing a
*loose* tab keeps the old slot-neighbour fallback (it is removed, so the slot
really moves).

**Liquid Glass on macOS 26.** The sidebar and the blank content card render with
SwiftUI's `.glassEffect(.regular, in: …)` — the system's current material —
under the Space gradient tint; macOS 15.4–25 keep the previous
`.ultraThinMaterial` over the same gradient (`#available(macOS 26, *)` gates).
The sidebar applies the glass as a **background only** — never as a modifier on
the whole card, which wraps the AppKit drag source and drop targets inside the
glass layer and stops AppKit delivering drag events (a drag-to-Pinned regression
found in 1.10.2 and fixed there). The blank content card was a hard
`textBackgroundColor` rectangle before; it now matches the chrome. A floating
sidebar overhangs the page again (reverted from a lane-reserve experiment) —
with the accepted tradeoff that WKWebView's geometry-based hover tracking still
reacts through the glass.

**CI runner bumped to `macos-26`.** `.github/workflows/release.yml` runs on
`macos-26`, because `glassEffect`/`Glass` only exist in the macOS 26 SDK — the
old `macos-15` runner (Xcode 16) cannot compile the Liquid Glass code, and the
release build would fail. The deployment target stays 15.4; the new APIs are
gated by `#available`.

**Files.** `TabStore.swift` (`unloadTab` selection, `closeLeftBlankPresenter`),
`ChordApp.swift` (wires the presenter to the command bar), `SidebarView.swift`
(`LiquidGlassSidebar` modifier + `sidebarTint`), `WebContentCard.swift` (blank
card glass), `release.yml`.

**Tests (716 passing, 103 suites, prepush green).** PinnedTests:
`closingFocusedFavouriteGoesToPreviousActive` (close c → b, b → a, a → blank +
presenter fires once), `closingLastPinnedTabWithoutHistoryLeavesBlank` (replaces
1.6.0's `…StaysInThePinnedSection`), both asserting no new tab is created.
Debugging aid: transient `closeTrace` logging was added to the close path and
removed once the loop was found — the log line shape is documented here so the
next investigation starts faster.

## Picture-in-Picture (2026-09-10, 1.10.0)

Non-spec, user-requested (user asked "why is YouTube's Enter-PiP menu item
disabled?" — the answer was a macOS `WKWebView` limit, and the fix is app-driven
PiP the way Orion ships it).

**Why the in-page API is unusable here.** On a native macOS `WKWebView`,
`document.pictureInPictureEnabled` is `false` and `requestPictureInPicture()`
does not exist: the knob that enables them,
`WKWebViewConfiguration.allowsPictureInPictureMediaPlayback`, is
iOS/Catalyst-only and *inert* on macOS (WebKit's `WKWebView.mm` only propagates
it under `#if PLATFORM(IOS_FAMILY)`). YouTube's right-click **Enter picture in
picture** item is the page's own and gates on that API, so it renders disabled.
Safari works because Safari is not a `WKWebView` — it runs the full presentation
layer and WebCore reports PiP support to the page.

**The app-driven route.** The legacy `webkitSetPresentationMode("picture-in-picture")`
path — the one Safari's own PiP machinery uses — *is* present in a macOS
`WKWebView`, but it silently no-ops unless WebKit's web process has PiP enabled
via the private `WKPreferences` KVC key `allowsPictureInPictureMediaPlayback`
(the typed `WKWebViewConfiguration` property is the iOS-only one; the flag
WebKit reads lives on preferences — the same fix Tauri's `wry` webview ships).
Set in `WebKitEngine.configurationTemplate` alongside `managedMediaSourceEnabled`.
Two landmines were found on the way:

- `WKWebView.callAsyncJavaScript` evaluates the script as a *function body*: a
  result wrapped in an IIFE whose `return` sits inside the IIFE is swallowed and
  the call resolves `undefined`. The first version returned `undefined` → the
  engine read `.unsupported` → a *silently* dead feature (no toast, no PiP).
  The toggle script uses a top-level `return`, like the existing codec probes.
- `webkitSetPresentationMode` can return without error and not engage (the
  missing KVC flag above). The script therefore verifies the mode actually
  flipped (a bounded ~1 s poll on `webkitPresentationMode`) before reporting
  `entered`/`exited`; a failure reports `.unsupported` (now toasted, never
  silent).

**Mechanics.** `PictureInPictureMonitor` (Engine) carries two scripts. The
*toggle* script runs once, on demand, in the page world: finds every
`<video>` (light DOM first; only when empty does it walk open shadow roots, for
players that hide their video behind a custom element), exits first if one is
already floating, else picks the best candidate by linear scan (playing beats
paused, largest surface wins, `readyState == 0` skipped) and flips the
presentation mode. The *watcher* script listens for
`webkitpresentationmodechanged` (capture phase, all frames) and posts
`{ active }` on the event's *composed target* — O(1) per event, and correct
through shadow roots where `event.target` would be retargeted. The engine caches
the per-pane flag (`WebEngine.isPictureInPictureActive`), cleared on evict /
forget / content-process death; the store mirrors it (`TabStore.pictureInPicturePanes`)
so the View menu's Enter/Exit label reacts. Command: **View menu `Cmd+Ctrl+P`**
(Orion's binding). The `CommandMenu("View")` that carried it was replaced with
`CommandGroup(after: .toolbar)` — `CommandMenu("View")` creates a *second* View
menu next to the system's, which is what the user reported as "two View menus".

**A note for future me:** PiP works, and the "Adding 'WebVideoViewContainer' as a
subview of NSHostingController.view is not supported" console warning that fires
when it engages is WebKit's own (its PiP inserts an internal container into the
SwiftUI hosting view — verified empirically by hosting a web view in a
`NSHostingController` and walking the hierarchy after PiP; our
`WebSurfaceContainerView` is never the target). Cosmetic, harmless, not fixable
in-app without abandoning SwiftUI hosting.

**Files.** `PictureInPictureMonitor.swift` (new), `WebKitEngine.swift` (KVC
flag, `togglePictureInPicture`, `isPictureInPictureActive`, wiring), `WebEngine.swift`
(result enum + protocol + defaults), `NavigationCoordinator.swift` /
`WebViewPool.swift` (message routing / teardown), `TabStore.swift` (observable
flag, toggle + toast), `ChordApp.swift` (menu item + icons, `.toolbar` group),
`DebugOverlay.swift` (debug hotkey moved `Cmd+Ctrl+P → Cmd+Ctrl+O` so the PiP
binding is free in DEBUG), `Fakes.swift` / `TestHTTPServer.swift` /
`E2EHarness.swift` (test support).

**Tests (726 passing, 106 suites, prepush green).** `PictureInPictureMonitorTests`
(parse + result mapping), `PictureInPictureTests` (store: routes to the focused
pane, toasts entered/exited/no-video/unavailable, watcher keeps the label
honest, no selection is a no-op), and `PictureInPictureE2ETests` against a real
`WKWebView`: a video-less page reports `.noVideo` (pins the
`callAsyncJavaScript` return-value fix) and a real AVFoundation-generated H.264
clip hosted in a window reports `.entered` *only after the mode actually
flipped* (pins the KVC flag + verification).

## Content blocker: one list per source, exceptions work (2026-09-10, 1.10.1)

**The bug.** Mixpanel's login page never showed its "Login with Google" button.
The page rendered but its JS never ran: the content blocker was blocking
`cdn.mxpnl.com` — Mixpanel's own CDN, which serves the Next.js `webpack-….js`
chunk every other script depends on. EasyPrivacy's `||mxpnl.com^$third-party`
tracker rule has an exception `@@||mxpnl.com^$domain=mixpanel.com` that should
re-allow it on mixpanel.com — but the exception silently did nothing.

**Why.** `ContentBlocker` split each list at 50k converted rules and compiled
each chunk as a *separate* `WKContentRuleList`. WebKit's
`ignore-previous-rules` (an `@@` exception) only undoes rules compiled into the
**same** list. EasyPrivacy is 55,965 converted rules → the `||mxpnl.com^`
block landed in chunk 0, its exception in chunk 1, so the exception could never
override anything. Verified with a live-WKWebView probe: block+exception in
separate lists = button gone; same list = button renders.

**The fix** (`ContentBlocker.swift`):
- `maxRulesPerList` 50k → **100k**, so each current list compiles whole into one
  `WKContentRuleList` (EasyList ~78k, EasyPrivacy ~56k; a 100k-rule single list
  compiles in well under a second with no abort — measured). Exceptions always
  share a list with the rules they override.
- The chunk boundary is now exception-aware as a last resort: a chunk never
  begins with an `ignore-previous-rules` rule — a leading exception is pulled
  back into the chunk holding the rules it protects.
- New **`blocklist-v2-`** identifier scheme. `activeLists()` detects a stored id
  under the old scheme and forces a one-time recompile on launch, so existing
  installs don't keep the broken 50k-split chunk files.

**Tests.** Two new `ContentBlockerTests` (a trailing exception is kept with the
rules it overrides, not orphaned into its own chunk; a legacy-scheme identifier
is recompiled under the current one) — 13 in the suite, **728 total, prepush
green**. Also documented the "site broken by content blocker" diagnosis in the
`chord-browser-maintenance` skill.

**Diagnosis playbook** for the future: works in Safari but not Chord → check the
DevTools console for `Content blocker prevented frame … from loading a resource
from <URL>` → if the blocked URL is the site's own CDN and the lists carry an
`@@` exception for it, the exception should now apply (single-list compile); if
there is no exception, the list is over-blocking and needs an allowlist entry.

## Swipe-to-close: yields to canvas apps and horizontal scroll (2026-09-17)

**The bug.** A two-finger rightward swipe closed the tab inside Google Sheets and
Figma. Both render into a `<canvas>` and pan themselves, so the native back
gesture does nothing there — but `BackSwipeMonitor` watches the raw
`.scrollWheel` stream and fired on *any* committed rightward swipe with no back
history. It never asked whether the page had consumed the gesture.

**The fix** (`BackSwipeMonitor.swift`). At `.began`, probe the page (async, gated
at `.ended`, deferred via `pendingClose` if the answer lands late). The swipe is
left to the page when, at the cursor:

1. any element in `document.elementsFromPoint` is a `<canvas>` (Sheets, Figma —
   the stack sees past a transparent overlay above the canvas), or
2. an ancestor has horizontal overflow (`scrollWidth > clientWidth`) **and**
   either declares scrollable overflow (`overflow-x: auto/scroll/overlay`) or has
   already been scrolled (`scrollLeft > 0`, reachable under `overflow: hidden`).

Plain overflow-visible wide elements (a `<pre>`, an image, a long URL) have
overflow but no scrollroom, so they do **not** suppress the close. Two earlier
heuristics each broke one side — `scrollWidth > clientWidth` alone broke ordinary
pages; `&& scrollLeft > 0` broke Sheets at A1 (`scrollLeft == 0`) — so the rule is
the union above, mirroring Arc.

**Tests.** `BackSwipeDecision.isPageScroll` pinned; `BackSwipeMonitorTests` green.

## Command bar: a matching open tab leads ("Switch to Tab"), Arc order (2026-09-17)

**The bug.** With a YouTube tab already open (pinned or favourite), `Cmd+T` →
type "youtube" → Return opened a *new* tab instead of switching. The URL/search
fallback was hard-pinned to slot 0 (`results.insert(fallback, at: 0)`), so the
highlighted row was always the fallback and an open tab could only be reached by
arrowing down.

**The fix** (`CommandBarRanking.swift`). The best matching open tabs are hoisted
to the front — **capped at two** (`maxLeadingOpenTabs`; Arc shows four, two keeps
the typed row near the top on a broad query) — the fallback is inserted directly
below them, and everything else keeps its ranked order. A third matching tab
falls back into its ranked place below the fallback. With **no** matching open tab
the fallback still holds slot 0, so Return acts on what was typed (the guarantee
the old rule protected). `Suggestion.isOpenTab` is the shared test for "this row
switches to a tab"; `actionLabel` already rendered the wording.

**Spec reversal.** §4.4 previously read "a complete typed address takes the top
slot, ahead of open tabs … the fallback always holds the top slot". That rule (and
its three tests) is replaced: only a tab you can switch to outranks the fallback.
`BROWSER_SPEC.md` §4.4, `docs/USER_GUIDE.md`, and `SMOKE.md` updated in the same
commit. Note this intentionally restores the "typing a typed address while that
page is open switches to the tab" behavior the earlier fix had removed — the
product decision (2026-09-17) is Arc parity.

**Tests.** `openTabLeadsTypedAddress`, `bareHostFollowsOpenTab`,
`searchFallbackFollowsOpenTab`, `leadingOpenTabsAreCapped`,
`noOpenTabFallbackLeads`. Shipped in 1.11.0 (uncapped lead); the two-tab cap is a
post-1.11.0 refinement.

## Command bar scoped to the active Space (2026-09-17)

**The bug.** `Cmd+T`, type nothing (or a term), and the list mixed Spaces: open
tabs came from *every* Space while top sites came from the active one, and
choosing a tab in another Space silently switched Space. Product decision
(2026-09-17): the whole bar is per-Space.

**The fix** (`TabStore+CommandBar.swift`, `CommandBarController.swift`):
- `suggestions(for:in:)` filters `tabs` to the window's `activeSpaceID` and
  filters `cachedArchive` to the same Space (archive carries `spaceID`; history
  is already loaded per Space).
- `prepareCommandBar(in:)` now takes the window, so history is read for **that**
  window's active Space — it previously always used `primaryWindow.activeSpaceID`,
  which was wrong for a second window. `CommandBarController.present` passes the
  target window it already set.
- `CommandBarRanking` stays pure and Space-agnostic; the store narrows before
  calling it (the ranker test now says so).

**Spec change.** §4.4's "open tabs (all Spaces)" becomes "the window's active
Space"; the old "a result that switches Space must announce that" bullet is moot
(nothing switches Space anymore). `docs/USER_GUIDE.md` and `SMOKE.md` updated in
the same commit.

**Tests.** `CommandBarScopingTests` (new suite): open tabs, empty query, history,
and archive each prove only the active Space shows. **735 total, green** (107
suites).

## Blank window persists across relaunch (2026-09-17)

**Behavior.** Arc keeps a window blank across a quit/relaunch when it was left
blank (the last live favourite/Pinned closed with nothing to focus) and
re-offers the command bar instead of reviving a tab. Chord used to reconcile the
empty selection back to the MRU tab on restore.

**The fix.**
- `TabStore+Windows.applyLayout`: a saved `selectedTabID == nil` is now
  honoured — the window stays blank — instead of falling through to `reconcile`.
  A *non-nil* id that no longer exists still reconciles, so the stale-tab case is
  unchanged.
- `applyRestoredLayouts` (primary/early windows) and `claimWindow` (scenes macOS
  restores after launch) call `closeLeftBlankPresenter` for a blank window, so
  the command bar appears on launch exactly as it does when the close happens
  live.
- `TabStore+Spaces.selectSpace`: a **blank** window stays blank when the Space
  changes — the old path revived `lastSelectedTabBySpace`/the MRU tab. The bar is
  re-offered, and `ChordApp`'s presenter now skips when the bar is already
  visible, so switching Space does not reset a query the user is typing.

**Tests.** `blankWindowRestoresBlank`, `blankSecondWindowRestoresBlank`
(MultiWindowTests), `blankWindowStaysBlankOnSpaceSwitch` (SpaceTests) — **738
total, green**.

## Command bar tinted with the Space gradient (2026-09-17)

The bar was a neutral `.regularMaterial` panel, so it read as system chrome while
everything around it (the sidebar, the blank content card) carried the active
Space's colour. It now paints `SpaceTheme.gradient(for:)` at
`spaceTintOpacity = 0.12` over the material, and strokes its border with
`SpaceTheme.accent(...).opacity(0.35)`. Near the sidebar's *floating* tint (0.1)
rather than its docked one (0.28): the bar floats over arbitrary page content, so
the Space colour is a wash, not a fill. The **highlighted row's pick colour** is
`SpaceTheme.accent(...).opacity(0.40)` — the exact fill the sidebar uses for a
selected tab (`TabRowView`), replacing the system `.selection` — so Return's
target matches the selected tab instead of a generic blue. No test — views are
verified live. `CommandBarView.swift`.

## Toast text contrast computed from the capsule (2026-09-17)

The toast label keyed off the **raw** Space accent with a fixed 0.5 luminance
cutoff, treating gamma-encoded hex as linear. On a mid-tone Space that picked the
*lower*-contrast of black/white, and dark mode with a light accent could go the
wrong way. It now composites the accent at 0.4 over the appearance's base (white
/ near-black), linearises before WCAG relative luminance, and takes the
higher-contrast side — the two cross at L ≈ 0.179, so the label always clears
≈4.58:1 (AA). White text also gets a dark shadow to separate it from a busy page.
Extracted to testable `SpaceTheme.prefersDarkText` / `toastLabelContrast`; used by
`RootView.toastText` and `ToastBanner`.

**Applied to every 0.40-tinted surface**, via `SpaceTheme.foregroundPair(on:…)`
which returns a `primary` + dimmer `secondary` pair: a **selected sidebar row**
(`TabRowView`, so ephemeral and Pinned rows both), a **selected favourite tile's**
fallback icon (`PinnedGrid`), and the **picked command-bar row**
(`CommandBarRow`). Weak-wash surfaces (the 0.1–0.28 sidebar/bar backgrounds) stay
on `.primary`/`.secondary`, which already adapt to light/dark. Tests:
`ToastTextContrastTests` — **745 total, green**.

## Blank is remembered per Space (2026-09-17)

**The bug.** Blank was only `selectedTabID == nil`, a **per-window** fact. Blank
both Spaces, open a tab in one, and switching to the other loaded its last tab;
with two windows, a tab opened in one revived the blank other through `reconcile`.

**The fix.**
- `WindowState.blankSpaceIDs`: the Spaces this window left blank (Arc's new-tab
  state is per-Space).
- `selectSpace` records the departing Space (its tab, or blank) and, on entry,
  stays blank **iff that Space is marked blank** — purely per-Space. A Space
  holding a tab always comes back to it. (An earlier cut also stayed blank when
  the *window* was blank, which leaked a blank Space's state onto the one being
  entered: leaving YouTube Music in Space 1, visiting a blank Space 2, then
  returning to Space 1 blanked it and forced a reload. Dropped.)
- `reconcile` returns early for a blank window whose active Space is marked blank,
  so another window acting cannot revive it.
- `closeLeftBlankDismisser` (app-wired): a Space that comes back to a tab dismisses
  the bar the blank state put up, so **Space 2's bar cannot linger over Space 1**.
  Fired from `selectSpace` (arriving at content), `select` and `insertTab` (picking
  or opening a tab while blank).
- `unloadTab` and `applyLayout` mark the Space blank; Space deletion and private
  teardown clear stale marks.
- Persisted (v15): `WindowLayout.blankSpaceIDs` rides in the `windowLayout`
  `blankSpaceIds` column (sorted UUID strings, comma-joined; NULL when empty), so
  blank survives a relaunch for **every** Space, not just the active one. Capture
  drops a Space's mark if it is showing a tab.

**Tests.** `blankIsPerSpaceOnSwitch`, `returningRestoresTab`,
`blankSpaceSurvivesActivityElsewhere` (SpaceTests),
`blankWindowSurvivesOtherWindowActivity` (MultiWindowTests),
`blankSpacesRoundTripThroughLayout` (MultiWindowTests), `v15AddsBlankSpaceIds`
(MigrationTests), and the repository round-trip — **751 total, green**.

## 30-minute soak with a mainstream-SPA fixture (2026-09-18)

The §6.1 gate re-run on the released **v1.13.0 (build 30)** (schema v15), and the
first soak driven with real daily-use sites via the `SOAK_URLS` override instead of
the curated cheap-site list. `scripts/soak.sh seed` → launch the **release** build →
`run` → `restore`. Fixture: 3 Spaces / 21 tabs / 20 mainstream SPAs (Google,
YouTube, Gmail, Facebook, Instagram, X, Reddit, Wikipedia, Amazon, GitHub,
WhatsApp Web, ChatGPT, Netflix, LinkedIn, TikTok, Yahoo, Bing, Stack Overflow,
NYT, Spotify), ⌘1–3 switching for 30 minutes.

**Result: every budget passes, wide margins, no leak.**

| Budget (§6.1) | Target | Ceiling | Measured |
|---|---|---|---|
| App process RSS | < 150 MB | 250 MB | 58 → 61 MB flat (min 0–13) → peak 122 MB → 99 MB idle |
| Total footprint | < 1.2 GB | 1.8 GB | 311 → 611 MB peak → 492 MB idle |
| Idle CPU, window visible | < 0.5% | 1% | 0.075% (0.09 s / 120 s) |

The app process growth (61 → 122 MB) begins only once the heavy SPAs are live,
**releases on idle** (126 → 99 MB within 2 min), and idle CPU settles near zero —
a load-driven cache, not monotonic drift. Headroom is smaller than the 2026-08-21
curated-list run (flat 59–65 MB) because mainstream JS-heavy sites retain more
state; still under the 150 MB target. The six resting WebKit helper processes are
WebKit's process-reuse cache, not an app leak. Samples: `/tmp/soak-175842.tsv`.
Full write-up in [SMOKE.md](SMOKE.md).

**Optimization review — declined.** An eight-item efficiency review followed:
occlusion-based view eviction, lower `liveViewCapacity`, lower/compressed
`interactionState` cap, fewer per-Space data stores, user-script consolidation,
content-blocker rule trimming, KVO-snapshot debouncing, smaller thumbnails.
**All deferred.** Occlusion eviction was rejected outright — it tears down
background audio / chat / uploads / calls the user depends on — and the rest are
unjustified while every budget clears with margin and usage already sits well
below comparable Chromium browsers. Re-open only if a new feature pushes a
ceiling. Relevant knobs: `WebKitEngine.swift:108` (`interactionStateCap`),
`WebKitEngine.swift:15` (`liveViewCapacity`), `WebKitEngine.swift:1251`
(`setOccluded`), `DataStoreRegistry.swift`.

## Little Chord panel draggable on macOS 27 (2026-10-05, 1.16.2)

**The bug.** The borderless Little Chord panel could no longer be dragged by its
header on macOS 27 ("why can't I drag the little Chord window from the title
bar?"). The panel never had a real titlebar; the drag came from
`isMovableByWindowBackground = true` (`LittleChordPanel`) — AppKit started a
window drag from a mouse-down the hosted SwiftUI view left unconsumed. macOS 27
changed `NSHostingView`'s event routing: it now consumes the mouse-down across
the whole hosted view, so the click never reaches `NSWindow` and the drag never
starts. No panel/view code had changed since 2026-08-20 (and the feature is
untouched across the whole git history), so this is an OS regression, not a code
regression — it worked through 26.x.

**The fix** (`LittleChordView.header`). The header now drags the window
explicitly:
- `.contentShape(Rectangle())` makes the whole 36 pt strip (including the
  `Spacer`) hit-testable for the gesture;
- `.gesture(WindowDragGesture())` (macOS 15+, so unconditionally available at the
  15.4 floor) performs the drag;
- `.allowsWindowActivationEvents()` lets the drag work while the panel is
  inactive — it is a `.nonactivatingPanel` and is often shown over another app.

Buttons keep their clicks (a tap is not a drag). `isMovableByWindowBackground`
is left in place. A future borderless/plain window with SwiftUI content should
reach for `WindowDragGesture` from the start rather than background drag.

**Tests.** UI-only — no unit test can drive a real drag. `prepush` green
(packages with warnings-as-errors, full suite, app build); verify by dragging the
panel header in the running app. Everything else (present/dismiss/promote) is
unchanged.

## Site permissions remembered for a pane in no tab — Peek / Little Chord (2026-10-15)

**The bug.** Opening Google Meet from an invite link in a pinned Gmail/Calendar
tab (Arc-style **Peek** → the floating Little Chord panel) asked for the camera
and microphone **every single time**, and allowing it never stuck:
`meet.google.com` never appeared in Settings → Privacy & Data. A panel page is a
real browsing surface, but it belongs to no `Tab`, and site permissions are keyed
per `(Space, origin, kind)` (ADR 014) — the Space was resolved by scanning `tabs`
alone, so for a panel pane `spaceID(forPane:)` was `nil`. That took the
"prompt without persist" fallback in `TabStore.requestSitePermission` **and** the
same guard in `resolveSitePermission`, so the decision was written nowhere. Field
evidence: the running app's `sitePermission` table had rows for
`www.transitions.com`/`optikmelawai.com` (camera, in a tab) and none for
`meet.google.com`, and no Meet visit logged / stored a decision. The panel path
was known and commented as unreachable ("it always is for a live `getUserMedia`")
— it is not: a Meet invite in a favourite is exactly this path.

**The fix.** The Space now has a second source, used only when the pane has no
tab:

- `WebEngine.spaceID(forPane:)` (new requirement) — the engine is handed the Space
  at `surface(for:in:)`, so it records it per pane (`WebKitEngine.paneSpaces`,
  set in `liveView(for:in:)`, inherited by `makeAndAdoptPopup` from the opener,
  dropped in `forget`). `FakeWebEngine` answers from the `spaceForPane` map it
  already kept.
- `TabStore.sitePermissionSpaceID(forPane:)` — the tab's Space when the pane is in
  one (authoritative: a tab moved between Spaces must key on where it is now),
  else the engine's answer. It replaces the bare `spaceID(forPane:)` in
  `requestSitePermission`, `resolveSitePermission`, and the two state queries
  (`paneNotificationPermissionState`, `paneGeolocationPermissionState`), so a
  panel page's `Notification.permission` also reads back a remembered grant.
- The write no longer fails silently: a `setDecision` error is logged as
  `[store] error` (a swallowed write is exactly what makes "ask once" become
  "ask every time").

**Tests.** New `ChordStoreTests/SitePermissionPanelTests.swift`: the media path
had no store test at all — camera+microphone prompt together, grant persists per
Space, denial blocks without re-prompting, a panel pane (no tab) remembers through
the engine's Space, the state query answers a panel pane, and the degraded
no-Space fallback still prompts each time. The private fake in
`GeolocationPermissionTests` moved to `ChordTestSupport.FakeSitePermissions`,
keyed on the whole `(Space, origin, kind)` tuple so a test can assert *where* a
decision landed. Verified live per SMOKE → Camera and microphone (open a Meet link
from a pinned tab twice).

---

## M8 — Chrome extension foundation (2026-10-26)

An in-between milestone toward Search-style extension compatibility. It does
**not** add the Chrome Web Store flow or the full API shim; it puts the parts
that later work depends on in place, and proves them against real WebKit.

**Chrome identity.** `ChordCrypto.ChromeExtensionID` spells Chrome's 32-letter
id from a public key or a path. `ExtensionSignatureVerifier` now reads CRX3
`crx_id` and requires the RSA proof key to hash to it — a signed payload can no
longer be paired with another extension's id. CRX2 derives the id from its
public key. `WebKitExtensionHost.load` sets `context.uniqueIdentifier` to that
id and `context.baseURL` to `chrome-extension://<id>/`; the host registers the
`chrome-extension` scheme once. Native-messaging origins therefore match what
hosts list in `allowed_origins`.

**Prepared bundle, raw ZIP kept.** `ExtensionInstaller` now writes the raw,
signature-verified `<slug>.zip` first, then unpacks it with `/usr/bin/ditto`
(no hand-rolled ZIP parser), rejects any symlink, reads `manifest.json`, derives
the id if the CRX did not carry one, runs `ExtensionShims.prepare`, and swaps the
prepared tree into `<slug>.prepared` with `RENAME_SWAP`. `InstalledExtension`
carries `identifier` and `version`; `installedExtensions()` reads sidecars and
prefers the prepared directory. A bundle that cannot unpack still installs as
before and fails at load, rather than disappearing.

**Narrow shim.** `ExtensionShims.prepare` injects `chord-shim.js` into the
service worker (classic prefix or module import), background scripts, content
scripts, and every HTML page. It adds `nativeMessaging` only when the manifest
did not ask for it and records that in `.chord-added`, so a real native host is
still gated by the extension's own permission. The first API is
`chrome.offscreen` (`createDocument`, `closeDocument`, `hasDocument`), answered
in-process by `ExtensionShimBroker`; the page is a hidden `WKWebView` built from
the extension's configuration, registered with the extension context as a tab
with no window. Message routing into the offscreen document is the next slice.

**Native messaging.** `ExtensionNative` reads Chrome/Chromium/Edge/Brave/Arc
host manifests, enforces `allowed_origins`, runs the host with Chrome's origin
argument, and speaks the 4-byte length + JSON protocol for both
`sendNativeMessage` and `connectNative`. A host requires the extension's own
`nativeMessaging` permission; the shim's `chord` endpoint is always in-process.
Hosts whose port died are stopped on unload.

**Worker recovery.** Extensions restore sequentially with a 400 ms gap after a
background worker, stale service-worker registrations are cleared once per Space
when the shim version changes, and a context whose worker fails to start is
unloaded/reloaded once a minute. `clearStaleWorkers` also clears website workers
in that Space; they re-register on the next visit.

**Tests.** New `ExtensionPreparedBundleTests` (valid ZIP → prepared tree, shim
in worker/content/popup, raw ZIP + sidecars, reinstall, remove),
`ExtensionNativeTests` (host allow-list, executable check, framed request
round-trip), `ExtensionOffscreenTests` (real hidden page, `typeof
chrome.offscreen`, `hasDocument()` through the bridge, close), plus CRX3
id-binding tests and a load test for `uniqueIdentifier`/`baseURL`. Existing
extension tests updated where the ID is now Chrome-shaped. `scripts/prepush.sh`
green; full package tests green.

**Still out of scope.** Chrome Web Store install/update, the full Chrome API
shim (bookmarks, history, downloads, side panel, tab groups, userScripts,
identity, DNR transforms, socket bridge, capture), offscreen message routing,
and real-extension compatibility sweeps. Those are the next milestone, not
claims of this one.

---

## M9 — Chrome compatibility, first slices (2026-10-26, in progress)

**Full shim is now vendored and active.** `ExtensionShimScript.swift` carries the
adapted Search MIT shim (3.3k lines of JS) with Chord's `chord` native endpoint
and `__chord` markers. `ExtensionShims.prepare` fills its event list, shipped
script list, Chrome version (156) and worker generation, and injects it into the
worker, content scripts and HTML pages. It is no longer the M8 eight-line
`chrome.offscreen` stub.

**Native bridge core.** `ExtensionShimBroker` answers the WebKit-adjacent calls:
`offscreen.*` (including message delivery through `__chordOffscreenDispatch`),
`clients.pages`, `scripting.file`, `permissions.granted`, `background.*`,
`tabs.describe`, `tabs.private`, `tabs.groups`, notifications, TTS,
management-self, fonts, idle/power, system info and i18n. Unknown calls go to a
new WebKit-free `ExtensionShimData` seam; `nil` is a refusal, not a silent
success.

**Data service.** `ExtensionShimService` (ChordStore) answers bookmarks,
history, downloads, side-panel fallback, folders-as-tabGroups, sessions,
topSites, search and browsing-data. It is injected by `AppEnvironment` into the
host. A new JSON-backed `BookmarksStore` gives `chrome.bookmarks` real data even
though Chord has no bookmarks UI yet. Side panel opens a tab until a docked panel
exists. Tab groups map to sidebar folders, with stable numbers per Space.

**Tab snapshots** now carry favicon, pin/audible/muted/loading, folder id/number
and private-ness, so the shim can mend WebKit's tab objects.

**Tests.** `ExtensionShimServiceTests` covers bookmark shape, folders-as-groups,
side-panel fallback and search; the full shim still passes the M8 prepared-bundle,
offscreen, native-messaging and worker tests. `scripts/prepush.sh` is the gate.

**Still to do (M9 tasks).** Chrome Web Store install/update and UI (M9c); custom
popup, capture, identity, externally_connectable, worker sockets, DNR redirects
(M9d); permission-request UI for Search-answered APIs; real-extension matrix
(M9e); bookmarks UI and a real docked side panel if those become user-facing.

### M9c — Chrome Web Store install/update (2026-10-26)

- `Crx` reads a store link/id, validates only the store's own https `/detail/`
  path, asks `clients2.google.com/service/update2/crx` for the CRX3 form with
  `prodversion=156`, and refuses a non-CRX response.
- `ExtensionInstaller.install(data:sourceName:fromStore:)` installs a downloaded
  bundle through the same signature check, prepared tree and Chrome id as a
  picked file. Store installs are marked with `<slug>.store`.
- `ExtensionsService.installFromStore(id:)` installs without enabling; Settings
  then enables it in the active Space. `updateStoreExtensions(in:)` asks the
  store's `updatecheck` endpoint once after restore, installs a newer version,
  and reloads it in every Space where it was loaded.
- Settings gains a **Chrome Web Store link or extension id** field beside the
  file picker. The in-page store "Add to Chord" relay is still a later UI
  slice (ADR 026).
- Policy: BROWSER_SPEC §4.7's blanket "no CWS" is superseded by ADR 026; the
  public CRX endpoint is supported, hosting/proxying the store is not.

### M9a tails — permissions, user scripts, worker socket (2026-10-26)

- `permissions.request`/`afterClick` now reuse the existing permission sheet
  through `WebKitExtensionHost.requestShimPermissions`, with grants remembered
  per extension in defaults. `permissions.remove` forgets them.
- `userScripts` file/list/save/worlds are implemented in
  `ExtensionShimFiles` under `_chord/`; `userScripts` adds `scripting` when the
  manifest did not already declare it, recorded in `.chord-added`.
- `ExtensionSocket` ports Search's worker WebSocket bridge; the host intercepts
  `chord.socket` before the native-host permission gate.
- `background.wake`/`revive` and `tabs.activate` are wired; `openNewTab` and
  options pages create tabs through `ExtensionTabModel.extensionCreateTab`.
- Tests: permission grant/deny/remove, user-script files/worlds, CRX URL/id
  parsing and store marker. 77 extension tests green.

### M9 real-app probe (2026-10-26)

Run in a throwaway home (`CFFIXED_USER_HOME`) so no real session was touched:

- Store install by id from Settings → Extensions worked: uBlock Origin Lite
  downloaded, CRX3-verified, prepared, listed, enabled, host-access prompt shown.
- uBlock Origin Lite: action button appeared in the sidebar header and its
  popup rendered correctly.
- Bitwarden: installed and loaded; its worker failed once and the revive path
  brought it back. The manager listed it, but its header action was not visible
  in this run — investigate in M9e.
- 1Password, Tampermonkey, uBlock Lite and Bitwarden were also loaded through
  the opt-in `RealExtensionProbeTests`; 1Password's native host is absent on
  this Mac, and uBlock Origin MV2 is no longer served by the store.
- The Settings sheet returned to General after the permission sheet. Fixed by
  keeping the section in `WindowState.settingsSection`; needs a live re-check.

The probe test is opt-in (`CHORD_REAL_EXTENSIONS=1`) and skipped in prepush.

Follow-up from that probe:

- `WindowState.settingsSection` now keeps the Settings tab selection across the
  permission sheet, so enabling an extension returns to Extensions rather than
  General.
- `WebKitExtensionHost.actions(in:)` now asks each context for the **active
  tab's** action, not only its default action. Bitwarden publishes no default
  header action in this setup, which is why its button was missing while the
  manager still listed it.
- The store field's Add button correctly stays disabled until SwiftUI sees a
  typed id; AppleScript `set value` bypasses the binding, so the live probe uses
  real keystrokes.

### M9e — real-extension matrix (2026-10-27)

Run against real Chrome Web Store bundles, first through the opt-in
`RealExtensionProbeTests` (`CHORD_REAL_EXTENSIONS=1`) and then live in a
throwaway `CFFIXED_USER_HOME` so no real session was touched. All six installed
from Settings by store id, enabled in the active Space, and showed a header
action.

| Extension | Install | Signature | Worker | Action | Popup | Content scripts | Native host | Offscreen | Side panel |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| uBlock Origin Lite | yes | verified | yes | yes | renders | dynamic only | declared, not used | declared | no |
| Bitwarden | yes | verified | yes | yes | spinner (parked) | 2 scripts / 4 matches | optional, absent | declared | declared |
| Tampermonkey | yes | verified | yes | yes | renders | dynamic only | absent | declared | no |
| 1Password | yes | verified | yes | yes | not opened | 8 scripts / 28 matches | absent on this Mac | no | no |
| Claude | yes | verified | yes | yes | click → side panel tab | 3 scripts / 4 matches | absent on this Mac | declared | declared |
| Figma | yes | verified | yes | yes | click only | 2 scripts / 6 matches | absent | no | no |

**Fixed from the matrix.**

- **CRX3 verification was checking a format Chrome does not use.** The old
  verifier wanted an archive SHA-256 inside `signed_header_data` and checked the
  RSA proof over the header alone; real store CRX3 has only `crx_id` there and
  signs `"CRX3 SignedData\0" + u32le(header length) + header + archive`. Every
  store install therefore read as `.unsupported`. The verifier now builds and
  verifies Chrome's signing payload, so all six report `.verified`. Tests build
  real signed payloads and still catch a tampered ZIP or header.
- **Worker messages addressed to `target: "offscreen"` never reached the
  offscreen document.** WebKit does not deliver extension messages to that
  hidden page. The shim now hands those messages to
  `ExtensionOffscreen.send`, rejects with Chrome's "Receiving end does not
  exist" when no document is open, and keeps WebKit's delivery for every other
  message. `ExtensionOffscreenTests` covers the dispatch round trip.
- **The manager listed 32-letter Chrome ids instead of names.** Store slugs are
  ids, and four bundles carry `"__MSG_extName__"` in their manifest. The row now
  shows the localized manifest `name` (resolved from `_locales/<default>`) and
  its version, with the Chrome id in the help text.

**Parked, with evidence.**

- Bitwarden's popup stays on its spinner. That is the `webkit-arc-like-browser-exn`
  worker/port failure; its recovery code is not in this worktree, so it was not
  duplicated here.
- Claude and Figma actions that open `sidepanel.html?tabId=…` land on a blank
  fallback tab. The page is a real side-panel page waiting for a worker port;
  the docked panel and the port work are separate slices.
- Tampermonkey's worker logs `unhandled: no response` once a second after about a
  minute. It sends to an offscreen document it only creates for downloads, and
  its own copied `lastError` descriptor does not see the shim's value. The
  routing above is correct; no Chrome-visible response exists to fake.
- Claude's `anthropic-client-platform` header rule is refused by WebKit and
  dropped one-by-one, so the rest of its rules load (M9d DNR transforms).
- 1Password's WASM core reports "not initialized" five times at startup; its
  manifest allows `wasm-unsafe-eval`, so this is a WebKit/engine gap, not a CSP
  one. Its native host is not installed on this Mac.
- 1Password and Claude cannot reach their native hosts here because those hosts
  are absent; uBlock Lite and Tampermonkey declare `nativeMessaging` but never
  call it at load.

`scripts/prepush.sh` remains the release gate; the probe stays opt-in.

### M9f — worker recovery for Bitwarden (2026-10-27)

Ported the `webkit-arc-like-browser-exn` design from the local backup branch
(`71c25b8`) and the working Search reference. The full shim already carried the
JavaScript half (`runtime.connect`/`onConnect` tracking, `background.observe`,
`chordWorkerRecovery`); the native half was missing from this worktree.

- **`ExtensionWorkerRecovery`** keeps one generation per (Space, slug). It
  registers the extension's context *before* `controller.load`, listens for
  WebKit's private
  `_webExtensionController:didCreateBackgroundWebView:forExtensionContext:`,
  and records each background view's lifetime. A replaced context raises the
  generation; an idle wake/crash retry keeps it and reports the new lifetime.
  `background.observe` answers a stale shim immediately, otherwise holds the
  request until the worker is replaced; `background.unobserve` cancels it.
- **Content scripts** ask through `chordWorkerRecovery`, a with-reply handler in
  the extension's isolated world. The engine now carries the attach closure on
  `ExtensionControllerHandle` and installs it on every page controller,
  including `window.open()` popups.
- **Host lifecycle.** Reloading a live slug unloads the old context and raises
  the generation; `unload` raises it and detaches the bridge; the existing
  failed-worker revive now marks the background replaced (same context), so
  ports disconnect and reconnect Chrome-style.
- No `loadBackgroundContent` call is added: the previous attempt blanked
  Bitwarden's popup. Recovery only observes; `connect()` wakes the worker.

**Verified live** in a fresh `CFFIXED_USER_HOME`: install Bitwarden from the
store, grant host access, open its header action. The popup renders its
onboarding screen ("Security, prioritised", Log in) instead of the spinner, and
the log has no `No runtime.onConnect listeners found` or disconnected-port
errors.

The account holder then logged in with the master password. Autofill worked on
Google's sign-in page, confirming the content script and the live worker port.
Bitwarden's passkey prompt does not work in Chord: this build is not signed with
`com.apple.developer.web-browser.public-key-credential`, and Chord does not yet
carry Search's browser passkey subsystem (`Sources/Search/Passkeys.swift`, which
uses `ASAuthorizationWebBrowserPublicKeyCredentialManager`). The Search build is
entitled and its passkeys work, so this is a missing feature, not a WebKit
limit — tracked by `40q`. The password path is the supported one today. One
pre-login line, "Cannot refresh access token, no refresh token or api keys are
stored", was logged by Bitwarden itself and did not block the session.

`exn`'s worker/port acceptance is met; the passkey limitation is tracked
separately.

**Tests.** `ExtensionWorkerRecoveryTests` covers the generation state machine
(8 cases) and loads a real MV3 background to prove the private delegate records
its lifetime and that `background.observe` answers through the broker.

### Passkeys — Search parity finding (2026-10-27)

Bitwarden's passkey prompt fails in Chord while the Search build completes the
same Google sign-in. This is a missing feature in Chord, not a WebKit limit and
not "by design":

- Search signs with `com.apple.developer.web-browser.public-key-credential`
  (`Search.passkeys.entitlements`) and carries
  `Sources/Search/Passkeys.swift` (1,189 lines), which takes
  `navigator.credentials` public-key requests, checks the caller against
  WebKit's frame origin, and runs the ceremony through
  `ASAuthorizationWebBrowserPublicKeyCredentialManager`. It also implements
  conditional mediation — passkeys offered under the account field — and a
  settings toggle.
- Chord's `Chord.entitlements` has no such key, and the app carries no
  `navigator.credentials` bridge. Its `DEVELOPMENT_TEAM` is `74XUPW85K2`, the
  same team Search uses, so the first step is an entitlement/provisioning
  spike, not an account purchase.
- ADR 016's "passkeys are unavailable" paragraph described the unentitled
  WebKit default. It is superseded by this finding; the built-in vault remains
  the supported password path until the Search subsystem is ported.

Tracked in `40q`. Do not claim passkey support until the entitlement is present
in `codesign -d --entitlements` and a real Bitwarden Google sign-in completes.

### M9d — OAuth window, first slice (2026-10-27)

`chrome.identity.launchWebAuthFlow` now opens a real sign-in window instead of
failing with "isn't available in Chord yet":

- `ExtensionAuthWindow` uses the Space's website data store (so the provider
  sees the same cookies as the tabs), gives the page the browser's completed
  Safari UA token, and closes the moment it navigates to
  `https://<extension-id>.chromiumapp.org/…`. That redirect URL is the answer;
  nothing is ever loaded from chromiumapp.org. `interactive: false` runs the
  same view with no window and a one-minute limit, as Claude restores its
  sign-in at launch.
- HTTP(S) and `about:` only. Closing the window, a crashed web process, a new
  flow for the same extension, or ten minutes with no redirect fails the flow
  Chrome-style ("The user did not approve access.").
- `identity.getProfileUserInfo` returns the empty profile; cached-token removal
  is a no-op; `getAuthToken` refuses and points at launchWebAuthFlow. The
  gateway requires the manifest's `identity` permission (required or optional).
- Tests: redirect boundary (own host only, https only, no credentials) and the
  permission/invalid-URL refusals through the shim broker. A live provider flow
  has not been run yet; that needs an extension that uses this API.

Still M9d: custom popup fallback, capture bridge, `externally_connectable`,
DNR redirect/return-navigation, `windows.create`, `tabs.move`.

### M9d — windows and tab moves (2026-10-28)

The second M9d slice covers the two calls password managers and OAuth flows use
after `launchWebAuthFlow`:

- **`chrome.windows.create`** is answered by WebKit's
  `openNewWindowUsing` delegate. Chord's WebExtension "window" is a Space
  (ADR 011), so the requested URLs become tabs in the extension's active Space
  and the Space's window adapter is returned. A `tabId`/`tabs` request moves
  those tabs into the Space. Private windows are refused (an extension must not
  believe pages are private while they land in the normal store). Callers get a
  real window id and working tabs; they do not get a second OS window on the
  same Space, which the current adapters cannot distinguish.
- **`chrome.tabs.move`** now reaches `TabStore`. Within a Space it reorders in
  the tab's own section (favourites/Pinned/ephemeral), clamped to that section;
  a different `windowId` is the same Space move the sidebar already supports,
  with no prompt because the extension asked. `WKWebExtensionController.didMoveTab`
  fires afterwards so `tabs.onMoved` reaches the extension.
- Tests: a real MV3 background that calls `chrome.windows.create` lands the URL
  in the fake tab model; `tabs.move` reaches the model by place; and a store
  reorder test covers the section order.

Still M9d: custom popup fallback, capture bridge, `externally_connectable`,
DNR redirect/return-navigation.

### M9d — externally_connectable (2026-10-28)

A page an extension names in its manifest's `externally_connectable.matches`
now gets `chrome.runtime` in its own world:

- WebKit already provides `browser.runtime` to every page and routes a listed
  page's message to `runtime.onMessageExternal`. Chord injects an at-document-
  start page script that names it `chrome` only for pages a loaded extension
  lists, and only when the page has no `chrome` of its own.
- Chrome's pattern rules apply: HTTP(S), a host with a dot for `*.`, no
  every-site pattern, no Google sites (a partial `chrome` there is what their
  sign-in treats as a fake browser).
- `sendMessage` supports both promise and callback forms; an id the page may
  not reach fails with Chrome's "Receiving end does not exist" instead of
  silence. `connect` passes through to WebKit.
- The engine refreshes the listing when extensions load/unload; an already-open
  page picks it up on its next navigation.

Tests: pattern filter, listing JSON, script content, and a loaded extension's
listing through the host.

### M9b — downloads.download/open (2026-10-28)

- `chrome.downloads.download` starts an HTTP(S) URL through
  `DownloadCoordinator.start`, which uses `URLSession` because a `WKDownload`
  only exists for a navigation. The item appears in the same list, with the
  same destination naming, progress observation, cancel/clear behavior.
- `downloads.open` hands the finished file to the system; `downloads.show`
  reveals it in Finder. Both resolve the integer ids `downloads.search`
  reports.
- Tests cover the refusal of non-web addresses and an empty list. A live
  extension download is still manual.

### M9b/M9c — reading list, store feedback, old signatures (2026-10-28)

- **Reading list.** `chrome.readingList` now has a real JSON store beside
  bookmarks (`reading-list.json`): query by url/title/hasBeenRead, add, remove,
  update. Times are Chrome's milliseconds, entries are id-stable UUIDs, and a
  re-add of the same URL updates rather than duplicates.
- **Store update feedback.** A store update (or the same-version reinstall used
  to repair an old `.unsupported` CRX3 verdict) now raises a toast through the
  focused window, not just a log line. An old sidecar is refreshed on launch
  when the store answers, without waiting for a version bump.
- **Store page furniture.** The Chrome Web Store's "Switch to Chrome" banner,
  card and disabled install button are hidden/relabelled on
  `chromewebstore.google.com`; the real path is Settings → “Add to Chord”.
  This quiets the page only — it is not yet an in-page install relay.

Tests: reading-list add/query/update, Chrome Web Store script shape. The live
store page and a real extension download remain manual.

### M9b — docked side panel (2026-10-28)

The side panel is now a docked column in the window, not a tab fallback:

- `chrome.sidePanel.open` reaches `ExtensionShimService.onSidePanel`, which
  sets a per-window `WindowState.extensionSidePanel` (slug, Chrome id, URL,
  Space). RootView shows `ExtensionSidePanelView` on the right; the page is the
  extension's own `WKWebView`, built from its context configuration so runtime,
  storage and cookies are the extension's. `sidePanel.setOptions` still supplies
  the path; the tab fallback remains for hosts that cannot dock (tests, no
  page).
- Closing the panel releases the web view; disabling/uninstalling the
  extension closes it too. The panel is per-window and volatile, like the
  sidebar.
- Tests: service prefers the docked callback and still falls back to a tab when
  none is installed; the panel view is not unit-testable without a window.
- Live check: Figma's action still opens its own tab because Figma uses
  `tabs.create` for its side panel, not `sidePanel.open`. A real
  `sidePanel.open` extension still needs a manual click-through.

Still M9b: bookmarks UI, Store-API permission gating, persisted panel options.

### M9b — Store-API permission gate (2026-10-28)

APIs answered by `ExtensionShimService` now require the manifest permission
Chrome requires: bookmarks, history, downloads, readingList, tabGroups,
sidePanel, sessions, topSites, browsingData, search, privacy and
contentSettings. A missing (required or optional) declaration is refused before
the service is reached, so an extension cannot read Chord's bookmarks or
history merely by calling the namespace. Test covers `downloads.search` without
`downloads`.

Still M9b: bookmarks UI, persisted side-panel options.

### M9d — custom action popup (2026-10-28)

Action popups no longer use WebKit's `action.popupPopover`. The page is loaded
in a `WKWebView` built from the extension's own configuration, inside an
`NSPopover` hung from the header button:

- Same reason as Search: for some extensions WebKit's popup never reaches its
  worker, while the identical page in an extension-configured view does.
- Chrome-style auto-size (25–800 wide, up to 600 tall) measured from the page,
  clamped to what the popover actually shows. `window.close()` closes it; a
  link asking for a new window opens as a tab and closes the popup.
- The extension sees the page through a `PopupPage` tab adapter in the Space's
  window, as Chrome gives a popup the browser's window. A second press on the
  same header button closes it without reopening.
- Live check: uBlock Origin Lite installs and its popup renders in the custom
  popover with the filter controls; Bitwarden's popup still needs a recheck.

Still M9d: capture bridge, DNR redirect/return-navigation.

### M9e — prepush gate (2026-10-28)

`scripts/prepush.sh` now runs `swift test --no-parallel` (the parallel run can
wedge in ChordStoreTests on testmanagerd), and `CHORD_REAL_EXTENSIONS=1` opts
into the real-store probe during the same gate. The probe is still skipped by
default because it needs the network and real bundles.

### M9b/M9c — bookmarks UI, store Add relay (2026-10-28)

- **Bookmarks UI.** Settings has a **Bookmarks** section: add a title/address,
  open one in the focused window, or delete it. It reads and writes the same
  `BookmarksStore` that `chrome.bookmarks` uses, so an extension's writes appear
  there and a user's edits reach the extension.
- **In-page “Add to Chord”.** On `chromewebstore.google.com/detail/<id>` the
  store's disabled Chrome button is replaced by an **Add to Chord** button
  (same shape, store markup only). The click posts through the engine handler
  `chordStore`; `StoreInstallRelay` checks the id against the focused tab's own
  address, then runs the normal install-from-store + enable path and toasts the
  result. A page cannot ask Chord to install an unrelated id. The previous
  “Use Add to Chord above” label is gone.
- Tests: store script/handler shape. The live store page and a click-through
  install are still manual.

### M9b — side-panel options persist (2026-10-28)

`sidePanel.setOptions` / `setPanelBehavior` now write to `UserDefaults` per
Chrome id instead of memory, so a panel path, enabled flag and
`openPanelOnActionClick` survive a relaunch and a worker restart. `getOptions`
and `getPanelBehavior` read them back; `open` honours `enabled`.

### M9d — extension page media capture (2026-10-28)

Extension pages now answer WebKit's media-capture prompts instead of leaving
them to a missing `WKUIDelegate`:

- Custom action popups and docked side panels grant camera/microphone requests
  from the extension's own page.
- Display capture (`navigator.mediaDevices.getDisplayMedia`) is allowed from
  those pages too; WebKit still shows the Mac's own screen/window picker, so
  the Mac remains the consent for what is shared.
- This is the fallback path Search uses for extensions such as Awesome
  Screenshot. Chrome's `desktopCapture.chooseDesktopMedia` channel (Loom and
  friends) is **not** implemented yet, and `tabCapture` still refuses.

### M9 handoff — capture + DNR (2026-10-28)

Worktree clean at `6849242` (plus this note). Remaining M9 is two large ports
and a matrix rerun; start here next session.

**Done for capture already.** Popup and docked-panel `WKWebView`s answer
WebKit's media delegate (`decideMediaCapturePermissionsFor` → grant,
`requestDisplayCapturePermissionFor…` → 1: Mac picker). That is the
`getDisplayMedia` fallback Awesome Screenshot uses. No recording indicator and
no `desktopCapture`/`tabCapture` yet.

**Port `desktopCapture` from Search.** Reference files:
- `~/perkodingan/Search/Sources/Search/ExtensionCapture.swift` (498 lines):
  `searchCapture` channel, per-extension consent, one-use stream tokens,
  `choose`/`display`/`consume`/`lend` ops, `record` calls the page's kept
  `getDisplayMedia`, in-flight display-decision map, KVO recording watch.
- `~/perkodingan/Search/Sources/Search/RecordingIndicator.swift`: the pill and
  stop control (optional first cut).
- `~/perkodingan/Search/Sources/Search/ExtensionShims.swift` ~1780–1950: the
  JS half. Intercepts `MediaDevices.prototype.getUserMedia` for
  `chromeMediaSource`/`chromeMediaSourceId`, calls `getDisplayMedia` through a
  page-held symbol, defines `desktopCapture.chooseDesktopMedia` for page and
  worker, and refuses `tabCapture`.

Chord adaptation:
1. Add a `WKScriptMessageHandlerWithReply` named `chordCapture` to every
   extension page `WKWebView` (engine content controllers, custom popup, docked
   panel). Authenticate by `frameInfo.securityOrigin` = `chrome-extension://`
   host matching the context id, main frame only, persistent store.
2. Port the shim block with names `chordCapture` / `Symbol.for("chord.capture")`,
   gated on the manifest's `desktopCapture`. Keep Chrome's token semantics:
   one use, 60 s, same extension.
3. Native `ExtensionCapture` in `ChordExtensions`: consent (first cut can rely
   on the Mac picker; Search's per-extension "always allow" is nicer), token
   store, `record` via `callAsyncJavaScript` in `.page`, and a display-decision
   delegate that returns 1/2 only while a Chord call is in flight.
4. Bring the page forward or use a visible side panel; WebKit refuses capture
   in a page that is not on screen. Do not use `loadBackgroundContent`.
5. Tests: token one-use/expiry/extension mismatch, permission gate, shim script
   shape. Live Loom/Awesome Screenshot remains manual.

**DNR gap.** Current `ExtensionShimScript.swift` already drops unknown resource
types, rewrites extension-URL redirects to `extensionPath`, filters rejected
rules one by one, and drops `excluded*` rules that conflict with domain-narrowed
rules. Observed leftovers: Claude's `anthropic-client-platform` header rule is
refused by WebKit and dropped; Tampermonkey redirect/exclusion rules are dropped
whole. Search has the same code/limits — no ready reference. Any change must
keep the no-widening rule and real extension tests.

**Matrix.** `CHORD_REAL_EXTENSIONS=1 swift test --package-path Packages
--filter RealExtensionProbeTests --no-parallel`. Live checks still open:
Bitwarden popup after the custom-popover change, OAuth window, 2FA
windows/tabs, a real `sidePanel.open` extension. Known: passkeys blocked on
`40q`; Tampermonkey keepalive log; 1Password WASM.

### M9d — desktopCapture bridge (2026-10-28)

Ported the Search screen-recording bridge with Chord's names. `chordCapture`
is a with-reply channel on every extension page: engine tab pages get it from
the `ExtensionControllerHandle`, while popup, docked panel and offscreen
documents get it from the Space controller's `webViewConfiguration` (set
before the controller copies it). The handler accepts only a main frame whose
`securityOrigin` is that extension's `chrome-extension://` host and whose view
uses a persistent data store — a site cannot post, and neither can a framed
extension page.

- **Tokens.** `desktopCapture.chooseDesktopMedia` in a worker goes through
  `capture.grant`: a 32-hex id good once, for 60 s, for that extension only.
  A page redeems it with `getUserMedia({video: {mandatory: {chromeMediaSource,
  chromeMediaSourceId}}})`; `consume` takes the id before checking the
  extension, so a stolen id is burned. Unloading the extension drops its
  unused ids. The API itself is gated on the manifest's `desktopCapture`.
- **Record.** Native `ExtensionCapture` brings the asking page forward (selects
  its tab and raises its window through the tab model), then calls the page's
  shim-held `getDisplayMedia` symbol in `.page` via `callAsyncJavaScript` —
  before any app-side `await`, so WebKit counts it as the click. The Mac's
  picker is the consent every time. Offscreen documents pass `lend` only when
  created for `USER_MEDIA`/`DISPLAY_MEDIA`; the `USER_MEDIA` focus preference
  is relaxed for them.
- **Display decision.** The SPI delegate returns 1 (screen) or 2 (window) only
  while that web view has a Chord record call in flight, and 0 otherwise.
  Websites keep WebKit's own answer, so ordinary screen sharing is unchanged.
  `tabCapture` still refuses (ADR 012).
- **Tests.** `ExtensionCaptureTests`: one-use, expiry, foreign-extension
  redemption, manifest gate, unload purge, offscreen channel round trip, engine
  handle wiring, shim names. Live Loom / Awesome Screenshot remains manual; the
  recording pill (`RecordingIndicator.swift`) is not ported yet.

**DNR leftovers, checked against the real bundles.** The remaining losses are
WebKit's, not the shim's, and are documented instead of papered over:

- **Claude:** WebKit rejects its `modifyHeaders` rule with “The header
  `anthropic-client-platform` is not recognized.” WebKit's DNR only accepts a
  fixed set of header names; custom request headers cannot be expressed (WebKit
  bug 290922). The rule is dropped one-by-one and the rest of Claude's rules
  load.
- **Tampermonkey:** its generic `.user.js` install redirect uses
  `excludedRequestDomains`, which WebKit cannot load beside rules narrowed to
  given domains. The fallback drops the excluding rule, never the narrowed
  ones — a kept rule must not match more than Chrome asked for. The 23
  domain-specific install redirects still load; only the generic catch-all is
  lost.
- **Tests.** `ExtensionDNRTransformTests` pins the transforms that are ours:
  extension-URL redirects become `extensionPath`, unknown resource types are
  removed, and a rule left with no known type is dropped. Both gaps above
  remain in Search too; fixing them needs a custom networking layer, out of
  scope.

### M9e — probe rerun after capture (2026-10-28)

The opt-in real-store probe now also covers the two recording extensions:

`CHORD_REAL_EXTENSIONS=1 swift test --package-path Packages --filter
RealExtensionProbeTests --no-parallel` in a throwaway `CFFIXED_USER_HOME`:
**8/8 installed, CRX3-verified, loaded, and published an action.**

- **Loom** (5.5.214): worker clean, popup declared, `desktopCapture` +
  `tabCapture`, 5 content scripts / 43 matches. First automated proof the
  bundle Chord must support for recording loads cleanly under the current
  shim.
- **Awesome Screenshot** (4.4.44): worker runs, popup declared,
  `desktopCapture` + `tabCapture`, offscreen, 3 content scripts / 6 matches.
  Its worker logs one `TypeError: undefined is not an object (evaluating
  'r.options[e]')` on a fresh profile — its own `chrome.storage.local.get
  ("options")` assumes install-time defaults exist. Recheck on the live run;
  no shim API is missing at the throwing site.
- Claude, Tampermonkey, uBlock Origin Lite, Figma: unchanged from the M9e
  matrix. Bitwarden and 1Password still log their absent native hosts.
- Live Loom / Awesome Screenshot recording remains the manual gate; automated
  probe only proves install/load/worker/action.

### M9f / perf — Bitwarden end to end, page-script costs (2026-10-29)

Bitwarden now works end to end in Chord: popup at full size (d6147a2), a
clean start after reinstall (1db2779: uninstall wipes the extension's
chrome.storage and origin data, as Chrome does), vault passkeys (7d37b38:
windows.create({type:"popup"}) opens an ExtensionPopoutWindow of its own,
and the Space window reports its frame), inline menu, Touch ID unlock with
no delay (cc13ebf: native ports answer the shim's `__chordNative` "here?"
probe and send a 25 s keep-alive, as Search does), and chrome.privacy
settings answered as ChromeSettings (1c4be09). Also: the folded sidebar
hides after an extension popup (0f69145), the Settings sheet sizes to its
tab row (a7887d3).

Performance, each measured in the app before/after:
- WebKit's per-request tab lookup (fd78f55): 14-17 µs → ~2.6 µs per call,
  and it no longer marks every pane as recently used.
- PasswordFormMonitor (bb1f4ac): Facebook 35.5 scans / 43 ms → 4.3 scans /
  1.3 ms per 10 s; non-form mutations wait for a ≤2 s trailing scan.
- YouTube ad tick (65c8f8f): 10-18 ms → 3-6 ms per 10 s.
- On macOS 27 the password monitor and filler run in a configured content
  world that sees closed shadow roots and is out of the page's reach
  (12d6c7f, built by name for the 26-SDK release CI in 0582bf6).

Open follow-ups: lifetime audit epic `dlr` (Space teardown for extensions
is P1), `1mm.14` (step aside when an extension turns password saving off),
`4b6` (catch macOS 27-only API names before a tag).

### M9d — extension pages in tabs, DNR redirect and return (2026-10-30)

A tab could not show an extension's page at all: WebKit serves
`chrome-extension://` main frames only to a view built from that extension's
own `webViewConfiguration`, and an engine tab's view (Space template +
`webExtensionController`) got `-1008`. That was the "blank side-panel
fallback tabs", every options page opened as a tab, and every
declarativeNetRequest redirect to an extension file (Norma's blocked-site
page) — the rule fired, the tab stayed blank.

- **View swap.** `LiveWebView.replaceWebView` puts a new view in the same
  container (the UI's surface is unchanged) and re-observes it. The engine
  builds a pane on an extension URL from the context's configuration
  (`extensionPageView`), and `load` / the navigation policy move a pane
  between the two kinds (`needsNewView` / `moveToNewView`). History stays
  with the old view, as in Search. Tearing down an extension view leaves its
  user-content controller alone: it is the extension's, shared with its
  popup and panel.
- **Who may open one.** A site's navigation to an extension page passes
  `ExtensionPageAccess.allows` (Search's `ExtensionRedirectPolicy`): the file
  must be in `web_accessible_resources` for that site, unreadable
  declarations refuse. Unlike Search, http sites pass too — WebKit's DNR
  redirect arrives as a plain navigation from the site
  (`_isContentExtensionRedirect` is false), so a rule can't be told apart
  from the page. A fresh tab's source is the URL it was asked to load.
  `ruleTarget` puts back the `#`/`?` WebKit escapes into an extensionPath.
  Back to the web is always allowed (the page's "continue anyway").
- **Tests.** `ExtensionDNRRedirectTests` (real engine + host): static rule
  redirect lands with its fragment, same container, page returns to the
  site in a web view; a tab opened on an options page shows it; an
  unexposed site is refused. Both positive tests fail without the swap.
  `ExtensionPageAccessTests` pins the policy.

## Perf and extension fixes since 1.19.0 (2026-10-29 → 2026-11-01, 1.20.0)

The perf epic (c1k) against Safari, plus extension follow-ups. Numbers in
`docs/perf/BASELINE-2026-10-30.md` and `docs/perf/BASELINE-2026-10-31-c1k11.md`.

- **Background tabs keep running by default.** `inactiveSchedulingPolicy`
  is `.none` unless Settings → General → "Suspend tabs you can't see" is on
  (`.suspend`). Not `.throttle`: on macOS 27 WebKit suspends those too. A
  suspended page can leave the UI running a display link
  (`WebProcessProxy::sendPrepareToSuspend` → `hideContentUntilPendingUpdate`
  never completing); minimal repro and report in
  `docs/perf/webkit-display-link/`, not filed yet (c1k.13).
- **Worker holds** (`ExtensionKeepAlive`): a worker woken on a cycle is held
  with an event every 20 s from one hidden page of its own; a hold is renewed
  while the shim reports "woke" (an alarm or a message reached the worker).
- **Offscreen AUDIO_PLAYBACK documents** sit in a never-shown
  `OffscreenWindow`: WebKit doesn't load or play a page's media until its
  view is in a window. Policy `.none` there, for the display-link reason.
- **Extension recording pill** (`ExtensionCapture` KVO on capture state,
  `ExtensionRecordingPill`), **script errors** in Settings
  (`ExtensionScriptErrorLog`, WebKit error code 7, shim lines subtracted),
  **refused extension pages** show a page saying so, **favicons/thumbnails**
  scale on the CPU (`ImageDownsampler`; QuartzCore's GPU path aborted after
  hours of video), **cross-origin-isolated pages** load (Speedometer).
- **CI**: `.github/workflows/ci.yml` builds on macos-26 against the macOS 26
  SDK, and `scripts/check-sdk-availability.py` (first step of prepush) flags
  macOS 27 SDK-only names.
- Speedometer 3.1 medians on macOS 27.2: Chord 51.9, Safari 47.9.

## Sidebar: Arc's top and bottom rows (2026-11-01, 1.21.0)

`SidebarView.header` is the title-bar row: `collapseButton` after the traffic
lights (`Metrics.trafficLightsWidth` 72), `NavigationButtons` (back / forward /
reload, arrow symbols) trailing. `NavigationBar` is now only the address row:
a 34 pt (`Metrics.addressFieldHeight`) rounded field, `CredentialFillButton`,
and `ExtensionActionsBar` shown on hover / popup / manage panel
(`onPanelShown`); while it is away a `PopoverAnchorView` registers the
manager anchor, and `presentActionPopup` falls back to `actionAnchor(slug:)`
so extension-opened popups still have an anchor. `SpaceSwitcher` is the bottom
row: `DownloadsButton` (always shown) | centred scrolling Spaces | +. The rest
of the Search-style redesign (epic l9y) waits for the user's Figma wireframe.

## Loose-tab close goes blank with nothing earlier (2026-11-02)

Closing a loose tab (`Cmd+W`, close button, swipe with no back history) with an
empty recency stack now ends like the Pinned close of 2026-09-08: the window
renders nothing, the Space joins `blankSpaceIDs`, and `closeLeftBlankPresenter`
offers the command bar. The slot-neighbour pick and the fresh tab after the
last close are gone for this path. `closeTab` passes
`blankWithoutEarlierTab: true` to `closeTabRemovingEveryPane`; drag-to-split
removes its source without it, since it selects the drop target itself. Tests
renamed to `closingLooseTabWithoutHistoryLeavesBlank`,
`closingSelectedWithoutHistoryLeavesBlank`, `closingLastTabLeavesBlank`; the
multi-window "skips a tab another window shows" case now expects blank.

## Make Default asks once (2026-11-02)

The Settings **Make Default** button could leave Safari as the default, with no
trace of why: `WorkspaceDefaultBrowser.makeDefault` called
`setDefaultApplication` for `http` and then `https` back to back, and
`DefaultBrowserModel` swallowed the error. It now asks for `http` only (the
request that raises the system alert, and accepting it moves `https` too),
asks for `https` only when `http` is Chord's and `https` still isn't, and logs
each request and outcome under `com.rizal.chord` / `default-browser`. Checked
by hand: one alert, both schemes switched at the same timestamp. Several
registered copies sharing `com.rizal.chord` (DerivedData Debug/Release) show
as duplicates like "Chord 1.20.0" in the system list; `lsregister -u <path>`
clears one.

## Extension pinning (2026-11-04, 1.24.0)

Ten extensions took ~285 pt of the 240 pt sidebar on hover and left the address
field no room. `ExtensionPinning` (ChordStore, `PreferenceStore` key
`extensions.pinned`, the set of pinned slugs) decides which extensions keep an
address-field button; `ExtensionsService` owns it (first run pins everything
installed, `remove` forgets the pin) and `AppEnvironment` hands it to
`TabStore.extensionPins`. `ExtensionToolbarLayout` filters the bar to pinned
actions and caps them by the row width (`onGeometryChange` in `NavigationBar`),
keeping 96 pt for the address. Pin/unpin: button context menu, the … panel's pin
icon, Settings → Extensions "Show in address bar". The … panel's **Open** closes
the panel and then presents the action, which hangs from the manager anchor.
`WindowState.isExtensionsPanelOpen` joins `isSidebarHeldOpen` (released 0.5 s
after the panel closes so Open's popup takes over the hold) — the panel used to
vanish with a floating sidebar. Tests: `ExtensionPinningTests`,
`ExtensionToolbarLayoutTests`, `extensionsPanelHolds`.

## Native messaging pipe leak (2026-11-05, 1.24.1)

Updating 1.23.1 → 1.24.0 failed with "Too many open files": a day-old Chord held
4,824 pipe descriptors and no host children. `HostPipe` (ExtensionNative.swift)
only closed its `Pipe`s on deinit, and `Live.keep`'s `onExit` captured the pipe
strongly — a cycle, so no `connectNative` host was ever freed (Bitwarden
reconnects often; 4 fds each). Now `closePipes()` closes all four ends once the
host has exited or been stopped (guarded by the write lock; `write` refuses
after), and `Live.keep` captures the `ObjectIdentifier`. Test:
`finishedHostsCloseTheirPipes` (fails without the close: 80 ends left open).

## Updater checks what it installs (2026-11-10, 1.25.0)

`AppInstaller` installed whatever `.app` the zip held, unchecked, and deleted
the installed copy before moving the new one in. Now `BundleVerifier`
(ChordUpdater, shells out to `/usr/bin/codesign`, so the package stays
Foundation-only) runs before `/Applications` is touched: same bundle id as the
running app (`BundleIdentity.running()`), version equal to the release's, a
signature that holds (`--verify --deep --strict`), and the same signing team
when the running app has one. `swap` renames the installed copy aside and
deletes it only once the new one is in place; a failed swap moves it back.
Staging is removed on failure too. ADR 021 has the amendment.

**Limit, on purpose in plain words:** releases are ad-hoc signed (1.24.1 is;
the `MACOS_CERTIFICATE_*` secrets are not set), and an ad-hoc signature names
nobody. For those the checks catch a wrong or damaged bundle only. The team
check starts to matter with the first release signed by the developer
certificate.

Tests: `AppInstallerTests` (7), against real bundles signed ad hoc, from a zip
on disk. `failedSwapRestores` was watched failing against the old swap. The
installed 1.24.1 passes the same `codesign` check by hand. Not done: a real
update through Settings → Updates, which needs a published release.

## Error page, link destinations, button labels, launch phases (2026-11-10, 1.25.0)

Four beads from the 2026-11-10 review, on top of a287036, shipped in 1.25.0.
None had been driven in the real app when it shipped: everything below is from
tests, plus one live look at the log (a refused connection was caught). The
SMOKE.md section of the same date is the list to walk.

**Error page (gn0.2).** A load that failed before the site showed anything used
to leave the pane as it was, with no message: `NavigationCoordinator.report`
only handled "offline" (the game). Now `ErrorPage` (ChordEngine) serves a page
from a private `chord-error://` scheme, registered beside the offline game's on
both configuration paths. It names the host, says what went wrong (cannot find
the server, refused, timed out, not private, too many redirects, other), shows
the `NSURLErrorDomain` code and has **Try Again** (`location.replace`, so the
error does not stay in the back list). Rules:
- Only `NSURLErrorDomain`, only an http(s) failing URL, never a cancelled load,
  and only for `didFailProvisionalNavigation`. A failure after commit keeps what
  the page managed to show. WebKit's own errors (102, a navigation that became
  a download; a refused low port) get no page, as before. A link to an app
  nothing handles leaves the page it was clicked on alone.
- The rest of the app is told the pane is **at the failed URL**:
  `WebKitEngine.handleSnapshot` swaps the `chord-error://` URL for its target
  and sets `PaneSnapshot.loadFailed`. So the address field keeps what the user
  asked for, the session saves that address, and `reload` retries it.
  `recordVisitIfSettled` skips a `loadFailed` snapshot: a failed load is not a
  visit. The tab's title is the host (the page's `<title>`).
- Certificate errors say the connection is not private and offer Try Again only.
  There is no "proceed anyway"; that would be its own decision.
- The offline game is unchanged, including that its tab still reports the
  `chord-offline://` URL (`OfflineGameE2ETests` pin that).
Tests: `ErrorPageTests` (8), `ErrorPageE2ETests` (3: a really refused
connection, reload retries, an unhandled scheme keeps the page).

**Link destinations (gn0.3).** Pointing at a link shows where it goes at the
bottom-left of its pane. `LinkHoverMonitor` joins the every-frame bundle (no new
script; `PerfBudgetTests` still pass at the 45,000-byte budget): three passive
capture listeners, no timer, one message when the link under the pointer
changes, empty on leaving, on scroll and when the pointer leaves the frame. No
SPI. The message goes engine -> `WebEngineDelegate.paneDidHoverLink` ->
`PaneRuntime.hoveredLink`, not through `PaneSnapshot`, and only
`LinkDestinationLabel` reads it, so crossing links redraws nothing else. The
label never takes a click. `LinkDestination.display` (ChordCore) shows a
`javascript:` link as its scheme only and bounds the text. Cleared when a
navigation starts. Not done: flipping the label to the right when the pointer
is at the bottom-left, and it is not wired into Little Chord's panel.
Tests: `LinkHoverMonitorTests` (3, one in a real page), `LinkDestinationTests` (3).

**Button labels (gn0.8).** The review's "115 buttons, 23 labels" overstated it:
a source audit found 15 buttons whose label is only an image, 14 of them with
`.help`. VoiceOver read those by the symbol's own name ("trash"). Each now has
a specific `.accessibilityLabel` ("Remove routing rule for example.com").
`IconButtonLabelTests` reads the ChordUI sources and fails on a new one. It is
a text check by indentation, not a parser. Not done: a walk through the real
app with VoiceOver.

**Launch phases (c1k.17, still open).** Not fixed; measured and instrumented.
- From the system log, the installed 1.24.1 on the everyday profile, nine
  launches on 2026-11-09/10: 559, 1574, 1586, 3074, 3227, 3794, 4949, 6232,
  6748 ms from `perf launch` to `perf first-paint`. Median 3227 ms.
- `perf first-paint` is logged in `didFinish`: it is the first page *finishing*
  its load, so it measures the restored tab's site and the network at least as
  much as Chord. The 559 ms and 6.7 s launches are the same build.
- In the 3794 ms launch, extensions began loading at about 1.9 s (three loaded
  by 2.8 s, uBlock logging 53 lines) while the first page was still loading:
  `LaunchDeferral`'s 1.5 s bound ran out before the page finished.
- New `perf` lines, each once per launch: `env-ready`, `restore-start`,
  `restore-done`, `first-view`, `first-load-start`, `first-commit`,
  `extensions-start`. `scripts/perf-baseline.sh startup` prints them per run.
  Up to `first-load-start` is Chord; after it, the site.
- **Measured 2026-11-10** (Release build of this tree, everyday profile, five
  relaunches, ms since launch):

  | run | env-ready | restore-done | first-view | first-load-start | first-commit | first-paint | extensions-start |
  |---|---:|---:|---:|---:|---:|---:|---:|
  | 1 | 13 | 155 | 189 | 323 | 690 | 756 | 756 |
  | 2 | 9 | 155 | none | none | none | none | 1830 |
  | 3 | 9 | 149 | 9553 | 9603 | 9842 | 11421 | 1831 |
  | 4 | 9 | 135 | 167 | 272 | 453 | 2014 | 1687 |
  | 5 | 9 | 138 | 166 | 272 | 457 | 1820 | 1646 |

  Chord's own part is small and steady: the session is restored by about
  140 ms, the first web view exists by about 170 ms, and its navigation has
  started by about 270 ms (323 on the first run). First bytes of the page land
  at 450 to 690 ms. Everything after that is the site: in runs 4 and 5 the
  page took another 1.4 to 1.6 s to *finish*, which is all `first-paint` adds.
  The spec's 400 ms aim / 800 ms ceiling is met at `first-commit` and missed
  only by the `didFinish` marker.
- In runs 4 and 5 extensions started (1.65 s) before the page finished (1.8 to
  2.0 s): the 1.5 s deferral bound expires on an ordinary page, not only a slow
  one.
- **Runs 2 and 3 are not a fault.** The user closed the tab with Cmd+W while
  the script was running (the window goes blank, by design, and restores
  blank), then switched Space and opened a pinned tab by hand at 9.5 s in
  run 3. Only runs 1, 4 and 5 count. A run with no `first-view` means the
  session had no selected tab; do not run the measure while the browser is in
  use. (Filed as c1k.20 before the user explained, then closed.) The 5 to
  6.7 s figures in the system log may be the same thing: a launch into a blank
  window, and a tab picked later.
- Not done: the budget still reads `first-paint`. Whether to judge it at
  `first-commit` is the user's call (it changes what §6.1's number means), as
  is making extensions wait longer.

## Local MCP server (2026-11-05, merged 2026-11-11, 1.26.0)

Chord serves the Model Context Protocol to agents on the same Mac (bead `0mu`,
[ADR 027](docs/adr/027-local-mcp-server.md)). Built on `feat/mcp-server` (one commit per phase,
plus the socket fix), merged to `main` on 2026-11-11 and released in 1.26.0. No
schema change: every setting is a preference.

**Transport.** The running app listens on
`~/Library/Application Support/Chord/MCP/chord.sock` (directory 0700, socket
0600, bound under `umask 077`), one JSON-RPC message per line. An MCP client
starts Chord's own executable with `--mcp-stdio`; `ChordMain` checks the flag
before AppKit starts and `MCPStdioBridge` copies stdio to the socket. Each peer
must be the same user running Chord's own executable (`MCPPeer`,
`MCPPeerPolicy`: `LOCAL_PEERCRED`, `LOCAL_PEERPID`, `proc_pidpath`). No TCP or
HTTP listener exists. A dev build and the installed app are different
executables, so each refuses the other's helper.

**New package `ChordMCP`** (Foundation + Darwin, depends on `ChordLogging`
only): `JSONValue`, `MCPProtocol` (`MCPProtocolHandler`), `MCPSocket`,
`MCPSocketServer`, `MCPStdioBridge`. It knows tool names and JSON, never a tab.
`ChordStore` supplies the tools; `ChordEngine` gained `agentPageContent`,
`agentScreenshot` and the agent content worlds.

**Phase 1, read (`0mu.1`, `TabStore+Agent.swift`).** `list_spaces`,
`list_tabs`, `read_page`, `screenshot`. Off by default (`agentAccessEnabled`),
shared per Space (`agentSpaceIDs`, empty at first); private Spaces are never
shared and a tab outside the shared Spaces is answered like one that does not
exist. Page text is read in the `chord.agent` world from `innerText` and wrapped
in BEGIN/END markers as untrusted. Reading never builds a web view, so lazy
restore holds. While an agent is connected every window shows a pill with
Disconnect; it lingers 5 s.

**Phase 2, act (`0mu.2`, `TabStore+AgentActions.swift`,
`AgentActionPolicy.swift`).** Each Space is Off, Read or Read & Act
(`agentActSpaceIDs`). Tools: `list_elements`, `click`, `type`, `scroll`,
`wait_for`, `open_url`, `navigate`, `switch_tab`, `close_tab`. Each action is a
fixed `AgentPageRequest` script; the store never sends JavaScript to a page.
Element refs live in a `Map` of `WeakRef`s in the agent world, so a page cannot
read or forge them. Password fields are always refused. `AgentActionPolicy`
raises a native sheet (Deny default, two minutes of silence is a no) before a
sign-in submit, any click or submit while a password field has a value, a
non-search POST form, or a label with a risky word (English and Indonesian).
Access is re-checked after the answer. `wait_for` needs 800 ms of idle before a
page counts as loaded.

**Phase 3, `eval_js` (`0mu.3`, `TabStore+AgentScripts.swift`).** Its own switch
(`agentScriptsEnabled`), off by default, effective only in Read & Act Spaces.
Asked on every run with the whole script shown; "Allow on <site> Until Quit"
keeps an in-memory per-host list that the switch clears. Scripts run in
`chord.agent.eval`, hardened once per document: `document.cookie` reads empty,
`localStorage`/`sessionStorage`/`indexedDB` throw, password values read empty,
and a run is refused while any password field has a value. It is not a sandbox
(same-origin iframes, `FormData`, credentialed `fetch` remain) and Settings says
so. Caps: 20k characters in, 50k out, 10 s default and 30 s maximum timeout.
Logs record script size and host, never content.

**UI.** Settings → Agents (`AgentsSettings.swift`): the switch, the per-Space
level picker, the JavaScript switch, and copyable setup for Claude Code and
other MCP clients. The agent pill and the confirmation sheets live there too.

**Tests.** `MCPProtocolTests`, `MCPSocketServerTests` (17 in `ChordMCPTests`),
`AgentAccessTests`, `AgentActionTests`, `AgentScriptTests` (Store),
`AgentPageScriptTests`, `AgentEvalScriptTests` (Engine). Whole suite, per
target: 1,121 passing in 176 suites on 2026-11-10.

**Socket hardening (2026-11-10).** Two gaps
found on review. `Connection.send` discarded `writeAll`'s result, so a reply
that failed partway left the connection open with a truncated line for the next
reply to land in; it now closes the connection (on the server queue, after
releasing the write lock). `readAvailable` checked `maxLineBytes` only after
draining the socket, so a fast writer could grow the buffer past the cap, and it
re-copied the buffer once per line; framing moved to `MCPLineBuffer`, which
checks the cap on every chunk, refuses a finished line over the cap too, and
copies once per chunk. Tests: `MCPLineBufferTests` (5). The `send` path has no
test of its own: a stalled write takes `writeAll`'s ten seconds to fail. Still
true and not changed: a stalled write holds the write lock for those ten
seconds, and `close()` on the server queue waits for it. `ChordMCPTests` is now
22 tests in 3 suites (suite total 1,126 in 177, by addition; only
`ChordMCPTests` was re-run).

**Open.** Released in 1.26.0, but the SMOKE.md "Local agents / MCP" checklist is
written but not walked. Docs added 2026-11-10: README,
USER_GUIDE "Agents (MCP)", SMOKE, and the `CLAUDE.md` build/architecture
sections.

## What `main` does not contain: the 2026-10-26 reset (recorded 2026-11-12)

On 2026-10-26 the local branch was reset to `origin/main`. The work that was
ahead of it is parked on `backup/local-extension-work-20261026` (`71c25b8`, 69
commits) and on per-feature `feat/*` branches. Epic `899`'s beads were closed
as "Merged to main" before the reset, so the tracker said more than the code
did. Checked 2026-11-10 by grep: none of the features below was on `main`.

Decision (user, 2026-11-12, bead `gn0.1`):

| Feature (bead) | Decision |
| --- | --- |
| Bookmark HTML import (899.11), Arc import (899.12), Chromium password import (899.15) | **Keep** — restored under `gn0.4` |
| Settings search (899.7) | **Keep** — restored under `gn0.5` |
| Copy Clean Link (899.1), tab discard/sleep (899.3), release media keys (899.4), keyword shortcuts (899.5), address-at-rest registrable domain (899.6), What's New card (899.8), AppleScript (899.9), blocked-popup tray (899.10), reader mode (899.13), site-search chips (899.14), translate page (899.16) | **Dropped for now** — not on `main`; code stays on the backup branch |

The extension foundations (899.17–21) were re-landed separately (ADR 025,
ADR 026) and are on `main`. Each 899 bead carries a dated correction note.

## Startup budget moved to first commit, and gated at release (2026-11-12)

Beads `c1k.17` and `c1k.19`. User decision 2026-11-12: §6.1's launch budget is
judged at the first page's **first commit**, not at `first-paint` (`didFinish`,
which is the site's time: 559 to 6,748 ms on one build).

- `scripts/perf-baseline.sh startup` now reports three medians: first commit
  (the budget mark), Chord's own work (to `first-load-start`) and page finish.
  A run with no commit (blank window) is not counted. It reopens the Chord
  that was running before it started.
- `scripts/startup-gate.sh` builds Release into `.build-perf`, runs it, and
  fails over 400 ms own work or 800 ms first commit. `release.sh` runs it on
  every release (`CHORD_SKIP_STARTUP=1` skips); `CHORD_PERF=1` in prepush runs
  the same script. The old 2,545 ms `STARTUP_BUDGET_MS` is gone.
- Measured 2026-11-10 (three counted runs): own work 272–323 ms, first commit
  453–690 ms. Both inside the budget.
- Not done: no code was made faster; the budget is met where it is now read.
  Extensions still start at ~1.65 s, which can be before a slow page finishes.

## Startup gate no longer depends on the restored tab (2026-11-17, bead `42j`)

Release 1.27.2 stopped at the startup gate: first commit 946 ms against 800.
Not a regression. The installed 1.27.1 measured 915 ms the same way, having
measured 448–651 ms the day before; own work was about 270 ms throughout. The
tab restored at launch was a signed-in github.com page that takes about 600 ms
to answer.

- `WebKitEngine.noteFirstCommit(in:)` logs `perf first-network-wait <ms>` once
  per launch: the first page's DNS + connect + request-to-first-byte, read from
  its navigation timing (`networkWaitScript`, tested in
  `StartupNetworkWaitTests`). Time before the lookup starts is left in.
- `scripts/perf-baseline.sh startup` prints the wait per run and two more
  medians; `scripts/startup-gate.sh` judges first commit less that wait, and
  falls back to the whole first commit when fewer than three runs report one.
- Measured after: first commit 880 ms, 599 ms of it the site, 281 ms judged.
- Details in `docs/perf/BUDGETS.md` ("Amended 2026-11-17").

## VoiceOver actions on tab rows (2026-11-12, bead `gn0.9`)

The row's close button exists only on hover (Arc's behaviour, kept on the
user's word), so VoiceOver could not close a tab it had not selected.
`TabRowView` now publishes named accessibility actions from
`TabRowAccessibilityAction.actions(isPlayingAudio:isMuted:hasSleepTimer:)`:
Close Tab always, Mute/Unmute Tab and Cancel Sleep Timer when they apply.
Pinned rows get them through `TabRowView`; favourite tiles (`PinnedGrid`)
offer Remove from Favourites, mute and Close Tab. Nothing visible changed.
Tests: `TabRowAccessibilityTests` (5). Not tried with VoiceOver in the app.
The sidebar has no keyboard focus navigation at all; filed as `gn0.11`.

## Settings search restored (2026-11-12, bead `gn0.5`)

`dd6d4ec` ("find a setting by name", 899.7) re-applied from
`feat/settings-search` onto today's Settings. New files as they were:
`SettingsCatalog.swift`, `SettingsRows.swift`, `SettingsSearch.swift`,
`SettingsCatalogTests`. Changed for `main` as it is now:

- `SettingsSection` gained **Bookmarks** and **Agents**; the open section still
  lives on `WindowState.settingsSection` (by title), and the measured picker
  width is kept so eight tabs do not clip.
- Rows dropped with their features: keyword shortcuts, sleeping tabs, reader
  sites. Rows added: Default Browser, Background Tabs, Bookmarks, and four
  Agents rows. Extension keywords cover pinning and private windows.
- `GeneralSettings`, `AgentsSettings` and `BookmarksSettings` now draw through
  `SettingsRows` like the other panes.
- `Cmd+F` with Settings open goes to the search field (menu route plus a local
  key monitor).

Tests: `SettingsCatalogTests` updated (46 ChordUI tests pass). **Not driven in
the app**: the jump-and-highlight, the key routing and the pane layouts are
unseen. SMOKE "Find a setting" is the list.

## Browser import restored (2026-11-12, bead `gn0.4`)

Three commits re-applied from their `feat/*` branches, one each, all in the
**File** menu and all disabled in a private window:

- **Import Bookmarks…** (`836155e`, 899.11): a Netscape-format HTML export
  becomes Pinned tabs and folders in the active Space, after a dry-run count.
  `ChordCore/BookmarkImport.swift`, `TabStore+BookmarkImport.swift`.
- **Import from Arc…** (`dce4999`, 899.12): Arc's `StorableSidebar.json` becomes
  Spaces, Pinned tabs and favourites; matched by name and URL, so a second
  import adds nothing. `ChordCore/ArcImport.swift`, `TabStore+ArcImport.swift`.
- **Import Passwords…** (`b250516`, 899.15): a Chromium browser's `Login Data`,
  decrypted with its Safe Storage key and written through `CredentialVault`
  only. `ChromiumPasswordImport` (Core and Store), `ChromiumLoginDatabaseReader`
  (Persistence), `ChromiumPasswordDecryptor` (Secrets),
  `CredentialVault.saveUsernameOnly`.

The code applied cleanly; only `ChordApp.swift` (menu and panels), `Package.swift`
and docs needed hand-merging. Re-checked 2026-11-12: none of the password
import files logs anything, and secrets reach storage only through the vault.
Settings search answers "import" with a note pointing at the File menu.

Tests that came across and pass: `BookmarkImportTests`,
`BookmarkImportStoreTests`, `ArcImportTests`, `ArcImportStoreTests`,
`ChromiumPasswordImportTests` (Core and Store),
`ChromiumLoginDatabaseReaderTests`, `ChromiumPasswordDecryptorTests`.
**Not run in the app with real export files.** The password import asks the
Keychain for the other browser's Safe Storage key, which shows a system
prompt; that path is untested here.

## Sidebar sizes follow the text size (2026-11-12, bead `gn0.10`)

User decision 2026-11-12: scale now, without waiting for the sidebar redesign
(`l9y.1` can take these tokens over).

- `ChordUI/ChromeMetrics.swift`: one value per `DynamicTypeSize`, built once in
  a table (`resolved(for:)`): row height, favicon, favourite tile, address
  field height, and the tab row's three fonts. `scale(for:)` runs 0.85 to 2.0
  with `large` (the default) at exactly 1, so the default look is unchanged.
- `RootView` applies `.followsSystemTextSize()`, which reads
  `dynamicTypeSize` once per window and puts the metrics in the environment.
- Converted to read it: `TabRowView` (precomputed fonts only, nothing built in
  `body`, §6.4), `FolderRowView`, `PinnedGrid`, `SidebarView`, `SpaceSwitcher`,
  `ExtensionActionsBar`, `NavigationBar`, `CredentialFillButton`,
  `CommandBarView`. Settings, sheets and Little Chord keep fixed sizes.
- Tests: `ChromeMetricsTests` (5), including "rows never clip" at every size
  and a source check that the tab row builds no font.

**Unverified, and it matters:** this follows SwiftUI's `dynamicTypeSize`. I
could not confirm that macOS feeds the Accessibility → Text size setting into
that value for a third-party app: AppKit has no public text-size API, the
setting's per-app list (`com.apple.universalaccess` `FontSizeCategory`) names
only Apple apps, and checking means changing a system setting. If the slider
does nothing in Chord, the options are an in-app size setting or reading that
preference directly; that is a new decision.

## First-run welcome (2026-11-12, bead `gn0.6`; non-spec, user go-ahead 2026-11-12)

One sheet on the first launch of an empty profile: make Chord the default
browser (reuses `DefaultBrowserModel`), where the File-menu imports are, edit
the first Space (hands over to `SpaceEditor`), then the command bar and
Settings shortcuts. Every step is optional.

- `WelcomePolicy.shouldShow(alreadyShown:isFreshProfile:)` and
  `TabStore.offerWelcomeIfFirstRun`, called at the end of `restore()`. Fresh
  means the Space store answered and was empty; a failed load or a store-less
  `TabStore` is not fresh. The flag (`prefs.welcomeShown`) is set when the
  sheet is offered, and also on any existing profile, so it is asked once.
- `WindowState.isWelcomePresented` on the primary window only (never private);
  `WelcomeSheet` is presented from `RootSheets`, after the first paint.
- The import step points at the File menu rather than running the imports:
  those flows live in the app target's menu code.
- Tests: `WelcomePolicyTests` (4). **Not seen in the app**: it needs an empty
  profile, and I did not wipe the real one.

## UI strings localizable, with Indonesian (2026-11-12, bead `gn0.7`; non-spec, user go-ahead)

- **One catalog, in the app bundle:** `ChordApp/Localizable.xcstrings` (393
  strings, English keys, Indonesian values), added to the Xcode project with
  the `id` region. SwiftUI resolves `Text("…")`, `Button("…")` and
  `String(localized:)` in `Bundle.main` even from the `ChordUI` package, so no
  call site needed a `bundle:` argument and the package has no resources.
  `swift test` has no catalog and so sees the English keys.
- **`scripts/l10n.py`** (`check` in prepush, `sync`, `list`) scans ChordUI,
  ChordStore and ChordApp for literals in SwiftUI text positions, ternary arms
  inside them, and `String(localized:)`. It turns `\(…)` into `%lld` (counts)
  or `%@`, which was checked against the keys SwiftUI really builds. It fails
  on a missing key, a key without Indonesian, or a stale key.
- **Code changes:** 83 `"a" + "b"` concatenations merged into single literals
  (a concatenation is a `String`, which SwiftUI shows verbatim); 39 `NSAlert`,
  open-panel and toast literals wrapped in `String(localized:)`; Settings
  catalog titles, blurbs and section names localized where they are built
  (`WindowState.settingsSection` still stores the English name).
- **Fixed in passing:** the "move tab to another Space" dialog text had a run
  of 20 spaces in it (a broken multi-line literal, already on `main`).
- **Not done** (bead `gn0.12`): text built in ChordStore, the import dry-run
  summaries, literals passed as `String` through helpers, the error page and
  offline game, Info.plist usage strings, Indonesian search keywords.
- **Not seen:** the app has not been run in Indonesian, so wording in context
  and clipping are unchecked. The translations are mine and unreviewed.

## Suspend tabs only while Chord is hidden (2026-11-12, bead `c1k.16`): coded, NOT measured, off by default

The biggest gap to Safari is a hidden or minimized Chord: about 45 ms/s of CPU
against 4, because tabs default to `.none` (never suspended) to avoid the
display-link spin (`c1k.13`).

- `BackgroundTabPolicy.suspends(always:whileHidden:isOccluded:isAboutToShow:)`
  decides; `TabStore.pushSuspendsBackgroundTabs` sends the result to the
  engine's existing `setSuspendsBackgroundTabs` only when it changes.
  `setOccluded` re-evaluates it.
- `NSApplication.willUnhide` calls `TabStore.prepareToShow()`, which lifts
  suspension before the window is back, since a wake of a suspended page is
  what starts the spin. A minimized window coming back has no early signal.
- New preference `prefs.suspendWhileHidden`, **default off**, with a second
  checkbox under Settings → General → Background Tabs (disabled while "always"
  is on). Tests: `BackgroundTabPolicyTests` (6).
- `scripts/perf-hidden.sh [seconds]`: five phases you drive (front, hidden,
  front, minimized, front), sampling the window process and all WebKit
  helpers with `top`, no sudo. Quit Safari first.

**Why it is not the default:** the acceptance numbers (hidden/minimized CPU
within ~2x of Safari, no spin after three hide/unhide and minimize/restore
cycles) need about 75 minutes on a Release build with nobody using the Mac,
twice. That has not been run. WebKit may also apply a policy change only at
the next activity change, which would defeat the early lift.

## Sidebar keyboard navigation (2026-11-12, bead `gn0.11`)

The tab list had no keyboard focus at all. Now the list (`ephemeralList` in
`SidebarView`) is focusable, and a cursor separate from the selection walks
the rows: `WindowState.sidebarKeyboardCursor`, moved by
`SidebarNavigation.move` over `TabStore.sidebarRowOrder(in:)` (Pinned rows,
open folders' tabs, unpinned tabs). Return or Space selects, Delete closes
(`afterClosing` picks the neighbour), Esc or losing focus clears it.
`TabRowView` draws the cursor as a ring. Favourite tiles and folder headers
are not in the walk. Tests: `SidebarNavigationTests` (6).

**Not tried in the app.** Whether Tab reaches the list depends on macOS
keyboard navigation, and whether making the list focusable changes where
typing goes after a click in the sidebar's empty area is unchecked.

## Localization, second pass (2026-11-12, bead `gn0.12`)

The catalog went from 396 to 521 strings. Newly localizable, all with
Indonesian:

- **Import dialogs** (`ChordApp.swift`): every error, dry-run summary and
  result toast of the bookmark, Arc and password imports. Counts are written
  as "Label: N" ("Pinned tabs: 3") so no plural rule is needed.
- **Text built in `ChordStore`:** toasts (`showToast`), the agent indicator's
  activity lines ("Agent read …", "You denied …"), the reasons an agent action
  asks for confirmation (`AgentActionPolicy`), password-import errors
  (`ChromiumPasswordImportError`), the Touch ID reasons, and fallback names
  ("this tab", "another Space").
- **`ChordCore`** password skip-reason labels; **`ChordEngine`** error page
  headlines, details and the Try Again button.
- `scripts/l10n.py` scans those two extra files and knows more integer
  placeholders; `scripts/l10n-add.py` writes translations into the catalog.

**Deliberately left English:** everything an agent or an extension reads (MCP
tool descriptions and results, `chrome.*` error messages), because those are
protocol text, and log lines.

**Still English, not done:** the offline game page, the decryptor's
explanations in `ChordSecrets`, enum display names passed around as `String`
(search engines, a few Settings hints built in closures), Info.plist usage
strings, and Indonesian search keywords. Nobody has run the app in
Indonesian.

## Process churn, first re-count (2026-11-12, bead `c1k.18`): measured from the log, nothing fixed

See `docs/perf/CHURN-2026-11-12.md`. Ordinary use of 1.26.0 over 4.3 hours:
32 WebContent launches (about 0.6 per 5 minutes, against 12 in the October
baseline), in bursts; Bitwarden's worker no longer relaunches. 17 launches had
no Chord log line near them, so `perf web-view <kind>` is now logged at every
place Chord creates a web view. The controlled front/hidden/minimized run is
not done.

### Screen sharing offers windows again (2026-11-16, 2nz)

Since `599c848` (desktopCapture port) a website's "Present" in Google Meet
offered entire screens only. Cause: `NavigationCoordinator` gained
`_webView:requestDisplayCapturePermissionForOrigin:…` and answered `1` for
websites, read at the time as "the Mac picker". It is
`WKDisplayCapturePermissionDecisionScreenPrompt`: screens only (`2` is windows
only, `0` deny). WebKit shows the full picker (`UserChoose`) only when the UI
delegate does **not** respond to the selector, and it asks `respondsToSelector:`
on every request (UIDelegate.mm, `decidePolicyForUserMediaPermissionRequest`).

Fix: each pane's `uiDelegate` is now a `PaneUIDelegate`, which forwards
everything to the coordinator but responds to that selector only while the
pane shows a `chrome-extension:`/`webkit-extension:` page. Websites get the
full picker; an extension page in a tab is still refused unless Chord's own
capture call is in flight. `PaneUIDelegateTests` (3) covers it.

**Verified live** by the user on 2026-11-16: Meet's Present offers windows
again in the rebuilt app. Extension popups, panels and
offscreen pages still answer `1`/`0` themselves, so an extension recording
through them is still screens only; untouched here.

## Closed favourite restarts its music when another tab is opened (2026-11-18, hcf recurrence, bead `1ha`)

The 2026-11-03 hcf fix held for the slot that was selected when the close
happened, but not for the next render. Repro on 1.27.2: play YouTube Music in
the Personal favourite, `Cmd+W`, then open another tab / switch Space — the
song plays again from the beginning.

The log made it unambiguous: every close evicted pane `FF3BCC2F` and the same
pane was created again immediately (`evicted pane … 2 live` → `perf web-view
tab` → `created web view for pane FF3BCC2F … 3 live`), including while the
new tab was selected. `TabStore.surface(for:in:shownIn:)` gated only on the
**tab** being the window's selection; SwiftUI can hand a reused pane card the
selected tab together with the previous tab's pane, so the old hcf guard
passed and rebuilt the evicted favourite from saved state.

Fix (`TabStore`):
- `surface(for:in:shownIn:)` now verifies the pair against the model — the tab
  still exists and actually contains the pane. A stale pane is refused and
  logged (`surface refused: pane … is not in tab …`).
- `unloadTab` clears the selection **before** tearing the view down, so a
  render triggered by the teardown cannot pass the selected-tab gate either.
  Landing spot and blank behaviour are unchanged.

Tests: `PinnedTests.stalePaneIsRejectedByTheSelectedTab` (new) and the original
`closedFavouriteIsNotRevivedByItsSlot`; Pinned/Space/MultiWindow/KeyboardTab/
SplitView suites green, full prepush green (1,277). **Verified live** by the
user on 2026-11-18 in the Debug build: play YTM, close it, open another tab or
switch Space — no restart.
