---
name: chord-browser-architecture
description: Architecture, module layout, data model, and project structure for the Chord Browser macOS app built on WKWebView. Covers the layered architecture (Core/Persistence/Engine/Extensions/Store/UI), the Space/Tab/Pane data model, web view pooling, content blocking, extensions, and all established patterns.
---

# Chord Browser Architecture & Project Knowledge

This skill contains distilled knowledge from README.md, BROWSER_SPEC.md, and CHECKPOINT.md for the Chord Browser project.

## Project Overview

Chord Browser is a native macOS browser built in Swift on `WKWebView`. It replicates Arc's interaction model (Spaces, vertical tabs, command bar, ephemeral tabs, split view, Little Chord) while running on Apple's WebKit engine. All spec milestones (M1–M7) plus native content blocking are shipped and verified.

**Status:** 1036 tests in 166 suites (2026-11-01, 1.20.0). Schema **v15**. `./scripts/prepush.sh` green. Post-spec additions have landed on top of M1–M7 (BROWSER_SPEC §4.9): multiple windows, folders, per-Space history, per-site permissions, web notifications, YouTube ad skipping, General settings, the password vault (V1–V7), private windows, per-domain UA rules, file-backed logging, Arc-style Peek, user-renamed tabs, **`window.open()` popups as real web views** (keeps the `window.open()` reference; `window.close()` closes the tab — fixes OAuth logins like Shopee's Google button; ADR 018), **swipe-to-close** (rightward swipe on a pane with no back history closes the tab / Little Chord; WebKit's native gesture untouched, on-by-default flag in Settings → General → Gestures, `BackSwipeMonitor` in Engine), **Arc-style split closing + pane-level undo** (Cmd+W / close button / swipe on a split tab closes only the focused pane; Cmd+Shift+T reopens a closed pane at its previous position — `RecentlyClosed` is a unified `.tab`/`.pane` stack; ADR 020), **self-updates from GitHub releases** (Settings → Updates; reads the version from the `releases/latest` **web redirect** — deliberately not the rate-limited REST API — manual download → `ditto` extract → swap into `/Applications`, self-healing relaunch; Foundation-only `ChordUpdater` package, ADR 021), **the Ctrl+Tab MRU tab switcher with page thumbnails** (quick tap toggles to the last tab; holding Ctrl shows a centered horizontal card row; switching tabs focuses the page; see §Post-M7 Follow-ups), **routing rules** (host→Space for arriving links, one choke point `TabStore.spaceID(forRouted:kind:in:)`, external launches switch Space / ⌘-clicks do not, popups excluded, ADR 023) and **site overrides** (per-site CSS + JS + click-to-hide selectors, host-guarded scripts split CSS from per-override JS, hiding as a stylesheet not a poller, picker via `evaluateJavaScript`, ADR 024) — both in Settings → Sites, both stored in `UserDefaults`, and **closing a tab returns to the previously active tab** (Chrome/Firefox/Arc behaviour — `WindowState.selectionHistory`, a per-window recency stack written by `select`/new-tab/space-switch/reopen; a close returns to the most recent other tab that is visible in the Space and not on screen in another window; with nothing usable the window goes blank and offers the command bar, for every tier). Engine-state hygiene: `engine.forget(paneID:)` clears closed panes' cached state, `interactionStates` is LRU-capped at 20, and `LiveWebView.tearDown()` calls `closeAllMediaPresentations()`.

## Project Layout

```
ChordApp/              @main, AppDelegate, debug overlay (Cmd+Ctrl+P, DEBUG only)
Packages/Sources/
  ChordCore/           Value types + pure logic (ranking, sweep policy). Foundation only.
  ChordLogging/        AppLog: every line → os.Logger + rotating file. Foundation + os only.
  ChordSecrets/        Keychain + LocalAuthentication. The vault's secret half.
  ChordCrypto/         Security + CryptoKit. Extension-bundle signature verification.
  ChordUpdater/        GitHub-release self-updater (check/compare/download/install). Foundation + Observation only.
  ChordMCP/            Local MCP server (ADR 027): JSON-RPC over a user-only Unix socket + the `--mcp-stdio` bridge. Foundation + Darwin only; knows tool names and JSON, never a tab. Tools come from ChordStore (`TabStore+Agent`, `+AgentActions`, `+AgentScripts`, `AgentActionPolicy`); page reads and actions run in the engine's `chord.agent` / `chord.agent.eval` content worlds.
  (Strings: ChordApp/Localizable.xcstrings holds every UI string, English keys + Indonesian; SwiftUI in ChordUI resolves them from Bundle.main. scripts/l10n.py check gates it.)
  ChordPersistence/    GRDB, migrations, row types, mappers
  ChordEngine/         The ONLY package importing WebKit (with ChordExtensions)
  ChordExtensions/     WKWebExtension host + .crx unpack + signature verdict stamping
  ChordStore/          TabStore (+Spaces/+Sweep/+CommandBar/+Split/+LittleChord/+Restore/+Find)
  ChordUI/             SwiftUI views + command bar and Little Chord panels. Never WebKit.
  ChordTestSupport/    Fakes, TabBuilder, TestHTTPServer
Packages/Tests/
  Chord*Tests/         Unit tests per package
  ChordE2ETests/       Full stack: real engine + real SQLite + real HTTP
docs/adr/                Why the non-obvious calls were made
scripts/                 prepush.sh (local CI), soak.sh (memory soak harness), reset-data.sh
```

## Core Data Model (from BROWSER_SPEC §3.2)

```swift
struct Space: Identifiable, Codable {
    let id: UUID
    var name: String
    var iconSymbol: String          // SF Symbol name or emoji
    var gradient: [ColorHex]        // 2–3 stops, drives sidebar theming
    var dataStoreID: UUID           // -> WKWebsiteDataStore(forIdentifier:)
    var sortIndex: Int
}

enum TabPlacement: Codable {
    case pinned(order: Int, homeURL: URL?)      // Favourites grid; never auto-closed
    case bookmarked(order: Int, homeURL: URL)   // Pinned tabs; never auto-closed
    case ephemeral(order: Int)                  // auto-closed after idle window
}

struct Tab: Identifiable, Codable {
    let id: UUID
    var spaceID: UUID
    var placement: TabPlacement
    var panes: [Pane]               // count 1 = normal, 2...4 = split view
    var focusedPaneID: UUID
    var lastAccessedAt: Date
    var createdAt: Date
}

struct Pane: Identifiable, Codable {
    let id: UUID
    var url: URL
    var title: String
    var faviconData: Data?
    var interactionState: Data?     // WKWebView.interactionState, for restore
    var widthFraction: Double       // split-view sizing, sums to 1.0 per tab
}
```

## Key Architecture Patterns

### Layering (§3.1)
```
UI layer      → SwiftUI views + AppKit windows
Store layer   → Observable app state, commands
Engine layer  → WebViewPool, DataStore registry, ExtensionHost, ContentBlocker
Persistence   → SQLite — spaces, tabs, history
```

UI never touches `WKWebView` directly. It talks to the Store; the Store owns the Engine.

### Spaces & Data Isolation (§3.3)
- Each Space gets its own `WKWebsiteDataStore(forIdentifier: space.dataStoreID)` — fully isolated cookies, localStorage, cache.
- Data stores created lazily, cached by Space ID.
- Deleting a Space calls `WKWebsiteDataStore.remove(forIdentifier:)`.

### Web View Pooling (§3.4)
- Max ~12 live web views. Evict LRU: capture `interactionState`, tear down view, keep model.
- Revive from `interactionState` — no reload.
- Evict aggressively on memory pressure.
- Never instantiate a `WKWebView` for a tab not yet viewed (lazy restore).

### Extensions (M7, §4.7)
- Per-Space `WKWebExtensionController` (ADR 011). One controller per Space, config keyed by Space's `dataStoreID`.
- `ChordExtensions` is a second WebKit importer (alongside `ChordEngine`).
- MV3 only. No MV2 shims.
- **Apple's runtime is a subset, and each big extension trips a different missing piece.** Unimplemented: `offscreen`, `sidePanel`, `nativeMessaging`, `webRequestAuthProvider`, blocking `webRequest`, scriptlet injection; `declarativeNetRequest` caps ~50k rules/list. WebKit *silently drops* unimplemented permissions, so the API object is `undefined` and an extension touching it at startup dies with `WKWebExtensionContextErrorDomain` code 6 (background content failed to load) — which presents as a popup spinning forever. AdBlock fails on the rule cap; **Bitwarden fails on `offscreen`** (2026-07-31). Diagnosis procedure is in the maintenance skill.
- **Workers woken on a cycle are held** (`ExtensionKeepAlive`, c1k.9/c1k.14): every worker's shim opens a `chord.keepalive` native port; one started again within 150 s is held for 600 s with a ping every 20 s from one hidden page of its own (`KeepAlivePinger`), renewed while the shim says "woke" (an alarm or a non-ping message reached it). Extension pages use `.throttle`, never `.suspend`.
- **Offscreen documents** (`ExtensionOffscreen`) are windowless `WKWebView`s registered as tabs; AUDIO_PLAYBACK ones sit in a never-shown `OffscreenWindow` with policy `.none` — WebKit won't load or play media for a view not in a window.
- **Recording pill**: `ExtensionCapture` KVOs camera/microphone/`_displayCaptureState` on extension pages → `ExtensionRecording` → `TabStore.extensionRecordings` → `ExtensionRecordingPill`. **Script errors**: `ExtensionScriptErrorLog` keeps WebKit's code-7 errors per extension for Settings.
- Address-field extension buttons are **pinned only** (`ExtensionPinning` in ChordStore, owned by `ExtensionsService.pins`, exposed as `TabStore.extensionPins`; `ExtensionToolbarLayout` caps them by row width). Unpinned/overflowing ones open from the … panel (`ExtensionsPanel.run`). The open panel is `WindowState.isExtensionsPanelOpen`, one of the `isSidebarHeldOpen` reasons.
- An extension **popup pins its window's sidebar open** while visible (`WindowState.isSidebarHeldOpen`) — the popover is anchored to the sidebar-header button, so an auto-hiding sidebar closes it mid-use.
- **Rule: anything anchored to / presented from the sidebar must hold it open.** The sidebar auto-hides on pointer-leave, removing its views (and a popover's anchor) from the window. Keep the presentation flag in `WindowState` (not local `@State`), add it to `isSidebarHeldOpen`, and `cancelPendingHide()` when opening. Precedents: extension popup (`isExtensionPopupOpen`), Rename alert (`renamingTabID`), Downloads popover (`isDownloadsPopoverOpen`). See AGENTS.md invariant 7d.
- `.crx`/`.xpi` unpack to `~/Library/Application Support/Chord/Extensions/` as `Extensions/<slug>.zip` plus a `<slug>.verification` sidecar.

### Extension signature verification (ADR 017)
- **Warn-but-install.** `ChordCrypto.ExtensionSignatureVerifier` verifies the CRX2/CRX3 signature at install; unsigned/unknown-signer bundles still install but are flagged (orange warning icon on the row, an install-time message, and an enable-time confirmation). Verified-with-pinned-key → `.trusted`, verified-with-embedded-key → `.verified`, tampered → `.tampered`, plain ZIP → `.unsigned`.
- **The verdict is persisted** (`Extensions/<slug>.verification`), because the CRX header that proves it is stripped at install.
- **Pinned key set is empty today** (no extension store); the API takes `pinnedKeys:` so a store key slots in later.
- CRX3 verification is real: it parses the protobuf `CrxFileHeader`/`SignedData`, verifies the RSA-SHA256 proof over `signed_header_data`, and checks the ZIP against `SignedData.sha256_with_rsa`. ECDSA-only headers → `.unsupported`.
- `ChordCrypto` is the second Security/CryptoKit importer (after `ChordSecrets`).

### Content Blocking (§4.8)
- Compiles EasyList + EasyPrivacy into `WKContentRuleList`s. ~137k rules chunked at 50k per list.
- Network + cosmetic filtering. Standard CSS `:has()` supported.
- Cannot block YouTube ads (scriptlet injection needed, out of scope).
- On by default. Weekly refresh from upstream lists, **per-list independent**: each list has its own content-hash identifier, its own `lastRefresh` timestamp, and a failure fetching one defers only that list (it keeps its last good set and retries next launch). Never-refreshed slots fall back to the seed so blocking never silently shrinks.

## Windows vs. the world (post-M7)

`WindowState` holds per-window state (sidebar, sheets, find, **and** selection:
`activeSpaceID`, `selectedTabID`); `TabStore` holds the shared world (tabs,
Spaces, folders, persistence). Pass the window explicitly — `TabStore`'s
no-argument forms mean "the primary window" and are migration scaffolding.
A mutation removing tabs or Spaces calls `reconcileWindows(excluding:)`; "is this
tab in use?" must ask **every** window (`isSelectedByAnyWindow`), which is what
stops the sweep archiving a page another window is showing. Window layout
persists (`v9_window_layout`).

## Site permissions and notifications (post-M7)

- Camera / microphone / notifications: one model, decided per **(Space, origin,
  kind)**, asked once, remembered, revocable in Settings → Privacy & Data.
  `SitePermissionKind` / `SitePermissionPrompt` / `SitePermissionRecord` live in
  `ChordCore` (WebKit-free). Schema `v10_site_permissions`, re-scoped by
  `v11_site_permissions_per_space`. **ADR 014.** Never restore a blanket grant.
- Web notifications are an in-page shim (`NotificationBridge`) over
  `UNUserNotificationCenter` — public `WKWebView` has no notification hook. Two
  message handlers: `chordNotifyShow` (one-way) and `chordNotifyPermission`
  (with-reply; `op: query` reads without prompting, `op: request` may prompt).
  **Not Web Push.** **ADR 015.**
- Two permission layers stack: ours per site, macOS's per app. Both must be green.
- **A pane's Space comes from its tab; a pane in no tab gets it from the engine.**
  The Peek / Little Chord panel (4.6) is a real browsing surface that belongs to
  no `Tab`, so `TabStore.spaceID(forPane:)` (tab scan) returns nil for it —
  `TabStore.sitePermissionSpaceID(forPane:)` then falls back to
  `WebEngine.spaceID(forPane:)`, which the engine fills in from the Space passed
  to `surface(for:in:)`. Without that fallback a panel page is asked **every
  visit** and nothing is written (field bug: Meet invites opened in a Peek panel,
  2026-10-15). Never key a decision on the *selection* — the tab wins when there
  is one.
- **Camera/mic entitlements are required even unsandboxed.** WebKit builds its
  WebContent child sandbox from the host app's entitlements, so
  `com.apple.security.device.camera` / `.microphone` / `.audio-input` must be in
  `ChordApp/Chord.entitlements` or `getUserMedia` is denied before TCC is ever
  consulted (2026-08-20). Both Debug and Release carry all three keys and Hardened
  Runtime — no Debug/Release entitlement divergence anymore.

## Password vault (V1–V6, ADR 016)

`docs/design/password-vault.md` is the source of truth. The load-bearing rules:

- **Metadata in SQLite (`credential`, v12), password in the Keychain** via
  `ChordSecrets` — one of two Security importers (`ChordCrypto`, ADR 017, is
  the other). A secret must never reach the database, a log, or observable state
  (`CredentialSavePrompt` has no password field by design).
- **Exact origin equality** for every fill — scheme + host + port, never
  parent-domain. `CredentialOrigin.Policy` is `.strict` in the app; only
  `E2EHarness` relaxes it.
- **No fill without a user gesture**, and the origin is re-checked inside the
  engine against the live `WKWebView` at the moment of writing.
- **Fill through the prototype value setter** — `el.value =` is swallowed by
  React's value tracker.
- **Invisible fields are never touched**, which is what defeats Google's decoy
  password field and GitHub's honeypots in one rule.
- Detection is `PasswordFormMonitor` (collects, pierces open shadow roots,
  re-runs on mutation) → `LoginFormClassifier` (decides, pure, corpus-tested).
- **V7 lock is fully shipped** (do not re-flag it): `VaultLockPolicy` +
  `VaultLockTimeout` (idle presets, default 15 min), `TabStore+VaultLock`
  (`lockVault`/`unlockVault`/`refreshVaultLock`), the Sleep/screen-lock /
  fast-user-switch observers in `AppDelegate.attachVaultLockObservers`, the
  "Vault locked / Lock Now / timeout picker" section in `PasswordsSettings`, and
  `VaultLockTests`. All password-vault phases are built.

## In-page monitors (the pattern)

When WebKit reports nothing, the answer here has consistently been a user script,
never SPI: audio playback (ADR 008), screen sharing (ADR 012), notifications
(ADR 015), YouTube ads (ADR 013). All are installed on the **per-view**
`WKUserContentController` and removed in `LiveWebView.tearDown()`; each JS side
uses a `window.__chord*` singleton guard because `atDocumentStart` can run more
than once per document. YouTube's ad selectors are a recurring maintenance item —
see the `chord-browser-youtube-ads` skill for the upkeep procedure.

## Known Traps & Hard-Won Lessons

### WebKit
- `layer.cornerRadius` + `masksToBounds` on `WKWebView` causes artifacts. Use a container `NSView`.
- The container's clip radius is retunable at runtime (`WebSurfaceContainerView.setCornerRadius`) for the **edge-to-edge fullscreen** state (sidebar collapsed in native fullscreen): `RootView` threads `contentInset`/`contentCornerRadius` (both 0 then) to `PaneCard`, which calls `TabStore.setContentCornerRadius(_:for:)`; the engine applies it live and caches it per pane (`paneCornerRadii`, cleared in `forget`) for lazily-built views. Per pane, not engine-wide, so one window's state cannot square another's corners.
- `WKWebView`'s default UA has no `Version/` or `Safari/` token — must set `applicationNameForUserAgent`.
- `WKFindResult` reports only `matchFound` — no total/index. "3 of 12" not buildable.
- **macOS `WKWebView` has no file picker of its own**: without `webView(_:runOpenPanelWith:initiatedByFrame:completionHandler:)` on the UI delegate, a file input click behaves as Cancel (`WKUIDelegate.h`). `NavigationCoordinator` forwards the request to `FileUploadPanel` (sheet on the pane's window, `NSOpenPanel`; `allowsDirectories` means folder-only, `allowsMultipleSelection` maps through). A UI delegate that doesn't implement it — e.g. an extension popup — still swallows uploads.
- `decidePlaceholderPolicy` is iOS-only, does not exist on macOS.
- `WKProcessPool` deprecated in macOS 12 — process sharing follows the data store now.
- Apple's `url-filter` engine rejects disjunctions in regex patterns.
- Content rule list compile completion handler runs on main queue — semaphore-blocked main thread deadlocks. Use async/await.
- Compiling the whole 137k-rule set at once hits an uncatchable signal-6 abort. Must chunk at 50k.
- `WKMediaCaptureType` covers camera and microphone only — no display capture, so no "share this tab".
- Public `WKWebView` has no notification hook (`WKUIDelegate.h`) and no Web Push.
- AV1 decodes in **software** here: macOS reserves the hardware path for Safari, so `mediaCapabilities…powerEfficient` is false for AV1 and sites drop to VP9. Not the UA, not fixable in app code.
- `config.preferences.setValue(true, forKey: "managedMediaSourceEnabled")` is set by **KVC string key** — no typed accessor exists. It is the one spot outside §11's rule; if WebKit drops the key it raises `NSUnknownKeyException` while building the configuration, and no test covers it.
- **Element fullscreen must not find the WKWebView AutoLayout-governed** (ADR 019). When a page element goes fullscreen WebKit replaces the web view with a placeholder, moves it into its own fullscreen window, and moves it back (`WKWebView.fullscreenState`, KVO-compliant — observe it and re-anchor on `.notInFullscreen`). A web view whose size is owned by constraints from a higher ancestor (SwiftUI hosting) comes back at a `0×0` frame and the fullscreen video renders **black until the app is relaunched** (webkit.org/b/313802, macOS 26). The web view is therefore installed frame + `autoresizingMask = [.width, .height]`, never pinned with constraints. A future overlay must go on the container, not the web view.
- **`WKWebView.takeSnapshot` on a detached view returns blank** (the Ctrl+Tab thumbnails, 2026-08-23). A tab that is not the shown one has no backing store, so snapping it yields an empty/solid image — and snapping on the frame of appearance is blank too (the page hasn't painted). Only capture a view that is **in a window** (`webView.window != nil`), delay ~300 ms after it appears, and reject transparent/single-colour captures (`WebKitEngine.hasVisibleContent`). The engine's `captureThumbnail` bakes all three in.

- **A suspended page can leave the UI running a display link** (macOS 27, c1k.11/c1k.13). `WebProcessProxy::sendPrepareToSuspend` calls `hideContentUntilPendingUpdate`; if the process suspends before that commit, the page's `RemoteLayerTreeDrawingAreaProxy` keeps a DisplayLink at the screen's rate until the process next runs. Any window activity-state change re-arms it. Hence tabs default to `inactiveSchedulingPolicy = .none` (the Settings toggle opts into `.suspend`), and **`.throttle` is no protection: macOS 27 suspends those pages too**. Pages in a window that never draws (offscreen audio) must be `.none`. Repro: `docs/perf/webkit-display-link/`.
- **A windowless `WKWebView` never starts media** (`play()` never settles, readyState 0): WebKit's `canStartMedia` needs the view in a window. `WKPageSetMayStartMediaWhenInWindow(false)` does not help (it only forbids more).
- **macOS 27 SDK-only API breaks the release build** even behind `#available` — the release runner has the macOS 26 SDK. Reach it by name; `scripts/check-sdk-availability.py` guards it.

- **A service-worker-served main document arrives with no URL and no MIME** (`mime=nil url=nil`, `canShowMIMEType == false`). Returning `.download` for it from `decidePolicyFor navigationResponse` saves the page's HTML and raises `Frame load interrupted`; a cold first load can instead fail with `WebKitInternal` "Request canceled from preloader" and go blank until a manual reload. Rule (`NavigationCoordinator`): never auto-download a **main-frame** response that has no URL or is HTML (only a named, non-HTML response is a file — an explicit `Content-Disposition: attachment` still downloads), and retry a transient provisional failure once per URL — that retry is the manual reload the user would otherwise have to do (2026-09-30).

### SwiftUI / AppKit
- A SwiftUI view-level `.keyboardShortcut` beats a menu item with the same key silently.
- A focused `TextField` consumes Return and ignores Cmd+Return entirely.
- **A popover/alert anchored to the sidebar dies when the sidebar auto-hides** (its anchor leaves the window). Presentation state must live in `WindowState` and be part of `isSidebarHeldOpen` — see AGENTS.md invariant 7d (extension popup, Rename alert, Downloads popover).
- `onDrag`'s `NSItemProvider` delivers zero bytes via pasteboard — use `beginDraggingSession` with `NSPasteboardItem`.
- A `WKWebView` registers for dragged types itself; AppKit picks the deepest registered view under cursor, so SwiftUI `onDrop` always loses to the page.
- Any NSPanel must size itself from content and say so twice — `setContentSize` after `contentViewController` assignment.
- **A borderless SwiftUI-hosted panel is not draggable via `isMovableByWindowBackground` on macOS 27.** `NSHostingView` consumes the mouse-down across the whole hosted view, so the click never reaches `NSWindow` and no window drag starts (worked through 26.x; no code changed). Drag the intended handle explicitly: `.contentShape(Rectangle())` + `.gesture(WindowDragGesture())` (macOS 15+), and `.allowsWindowActivationEvents()` when the window is a `.nonactivatingPanel` that may be dragged while inactive (`LittleChordView.header`, fixed 1.16.2). Buttons keep their clicks — a tap is not a drag.
- `onAppear` fires only once on a reused panel. Use a present token for reset/focus.
- Focus must be requested repeatedly for ~200ms on panel because it races the view update.

### Build / Test
- `swift test` runs unsandboxed — cannot verify entitlement-dependent features.
- The app is signed with a stable Apple Development identity (`DEVELOPMENT_TEAM =
  74XUPW85K2`), not ad-hoc — a rebuild keeps the same designated requirement, so
  TCC and Keychain permissions survive rebuilds (2026-08-20; the old ad-hoc
  signature changed every build and broke both).
- Never `cp` the GRDB database — use `.backup`. Restoring a main file beside a newer WAL corrupts it.
- `os.Logger` logs are not retrievable via `log show`/`log stream` on this machine — but `AppLog` mirrors every line to `Application Support/Chord/Logs/chord.log` (rotating, 5 MB), so read that file instead of using screenshots. Screenshots are only for visual verification.
- The app is a `Window`, NOT a `WindowGroup` — a group spawns a second window on external URLs.

## App Data Path (unsandboxed)

The app ships **unsandboxed** (direct/notarized, not the Mac App Store). User
data lives at `~/Library/Application Support/Chord/`, with cookies/sessions in
`~/Library/WebKit/com.rizal.chord` and preferences in
`~/Library/Preferences/com.rizal.chord.plist`. A leftover sandbox container
(`~/Library/Containers/com.rizal.chord/Data/...`) from an older sandboxed build
is migrated to these paths on first launch (see `AppEnvironment.live()`).

## Performance Budgets (§6.1)

| Metric | Target | Hard ceiling |
|---|---|---|
| App process RSS (excl. content processes) | < 150 MB | 250 MB |
| Total footprint, 5 live tabs | < 1.2 GB | 1.8 GB |
| Idle CPU, window visible, no animation | < 0.5% | 1% |
| Cold launch to first interactive frame | < 400 ms | 800 ms |
| Space switch to first painted frame | < 100 ms | 200 ms |

Measured against Safari in `docs/perf/` (tab-set baselines, c1k). Timer and
script budgets are asserted in tests (`PerfBudgetTests`), so polling can't
creep back.

## Three Tab Tiers (§4.1a)

1. **Favourites** (`.pinned`) — icon grid at top. Sweep-exempt. Has optional `homeURL`.
2. **Pinned** (`.bookmarked`) — list section between favourites and ephemeral. Sweep-exempt. Has required `homeURL`. Collapsible per-Space header; when collapsed the active Pinned tab's row stays visible.
3. **Ephemeral** (`.ephemeral`) — the loose tabs swept after idle window (default 12h).

Close on a favourite/pinned tab **unloads** it (tears down web view) but keeps the sidebar entry and favicon.

## Feature Flags

`FeatureFlags` struct was **deleted** (§7.4) — both extensions and content blocking are always on.

## Post-M7 Follow-ups (non-spec, ask user before building)

- Per-site content-blocking whitelist / disable toggle
- Runtime settings toggle for content blocking
- ~~Per-domain User-Agent override map (§9.6)~~ **Done 2026-08-01** —
  `UserAgentOverride` (Core), the rules editor in `GeneralSettings.perDomainRules`,
  most-specific-subdomain matching in `WebKitEngine.setUserAgent`, persisted via
  `Preferences`, covered by `UserAgentRulesTests`/`UserAgentStoreTests`/e2e
- ~~Extension signature verification~~ **Done 2026-08-07 (warn-but-install, ADR 017)**
- ~~Per-list content-blocker refresh~~ **Done 2026-08-07**
- ~~Single source of truth for the Safari UA version token~~ **Done 2026-08-07**
- ~~Ctrl+Tab MRU switcher + page thumbnails~~ **Done 2026-08-23 (1.5.0)** —
  MRU tab switching (most-recently-used, not sidebar order). Quick `Ctrl+Tab`
  toggles to the last tab; holding `Ctrl` shows a centered horizontal card row
  (page thumbnails + favicon/name; `Tab`/`Shift+Tab` step, release commits).
  Stepping lives in a local key monitor (sees every keyDown before menu
  key-equivalent matching — the web view / full-keyboard access can swallow the
  menu shortcut). Thumbnails: `WebKitEngine.captureThumbnail` via
  `WKWebView.takeSnapshot` at 352×220, **only for a pane whose view is in a
  window** (detached views return blank) and ~300 ms after show (before first
  paint is blank too), with `hasVisibleContent` rejecting transparent/solid
  captures; store-side observable LRU cache (40). Switching tabs focuses the
  page (`WebEngine.focus` → `makeFirstResponder`), so spacebar works on the
  switched-to page. Session state in `WindowState`, docs in CHECKPOINT
  2026-08-23.
- ~~Closing a tab returns to the previously active tab~~ **Done 2026-08-26 (1.6.0)** —
  `WindowState.selectionHistory` recency stack; close returns to most recent
  other tab visible in the Space and not on screen in another window.
- ~~Close-MRU blank end~~ **Done 2026-09-08 (1.9.0)** — closing a favourite/Pinned
  tab with an empty recency stack leaves the window **blank** (nothing rendered,
  Arc behaviour) and offers the command bar via `closeLeftBlankPresenter`
  (app-wired to `CommandBarController`). The slot-neighbour fallback was dropped
  from `unloadTab`: it revived just-closed tiles, looping the close forever.
  Kept only for removed loose tabs. Tests: `closingFocusedFavouriteGoesToPreviousActive`,
  `closingLastPinnedTabWithoutHistoryLeavesBlank`.
- **Loose-tab blank end (2026-11-02)** — `closeTab` on a loose tab with an empty
  recency stack now also goes blank + `closeLeftBlankPresenter` (no slot
  neighbour, no fresh tab for the last one), via
  `closeTabRemovingEveryPane(_:in:blankWithoutEarlierTab: true)`. Drag-to-split
  calls it without the flag and keeps the slot fallback. Tests:
  `closingLooseTabWithoutHistoryLeavesBlank`, `closingSelectedWithoutHistoryLeavesBlank`,
  `closingLastTabLeavesBlank`.
- ~~Picture-in-Picture~~ **Done 2026-09-10 (1.10.0)** — app-driven PiP: View menu
  `Cmd+Ctrl+P` floats the page's best `<video>` via the legacy
  `webkitSetPresentationMode("picture-in-picture")` path (the only PiP route a
  native-macOS `WKWebView` exposes; `document.pictureInPictureEnabled` is false
  there and `allowsPictureInPictureMediaPlayback` is iOS/Catalyst-only). **Requires
  the private `WKPreferences` KVC key `allowsPictureInPictureMediaPlayback`** set
  in `configurationTemplate`, or the call no-ops without error (the wry fix).
  `PictureInPictureMonitor` = toggle script (verifies the mode actually flipped;
  never trusts the call) + event-only watcher over `webkitpresentationmodechanged`
  (composed target) keeping the menu Enter/Exit label honest. Watch out:
  `callAsyncJavaScript` returns `undefined` for an IIFE-wrapped `return` — use a
  top-level `return`. The `CommandMenu("View")` was replaced with
  `CommandGroup(after: .toolbar)` because `CommandMenu` creates a *second* View
  menu.
- ~~Liquid Glass~~ **Done 2026-09-08 (1.9.0; sidebar glass fixed 1.10.2)** — macOS 26
  only (`#available` gate): the sidebar and blank content card use SwiftUI
  `.glassEffect(.regular)` under the Space gradient; 15.4–25 keep
  `.ultraThinMaterial`. The sidebar glass is a **background only** — a
  `.glassEffect` modifier on the whole card wraps the AppKit `TabDragSource`/
  `SidebarDropTarget` in the glass layer and AppKit stops delivering drag events
  (drag-to-Pinned regression, fixed 1.10.2). Release CI is on a `macos-26`
  runner — `glassEffect`/`Glass` need the macOS 26 SDK.
- ~~Developer mode / Web Inspector~~ **Done 2026-08-27 (1.7.0)** — global
  `developerMode` toggle (Settings → General + Develop menu, off by default even
  in release). Engine sets `developerExtrasEnabled` (private KVC key) per view;
  **Show Web Inspector** Cmd+Opt+I opens the detached inspector via the private
  `_inspector` KVC object; WebKit's "Inspect Element" context menu appears once
  the flag is set.
- ~~Page zoom~~ **Done 2026-08-27 (1.7.0)** — View menu Cmd+=/Cmd+-/Cmd+0 via
  `WKWebView.pageZoom`, global + persisted, `PageZoom` ladder in `ChordCore`.
- ~~DRM Diagnostics panel~~ **Done 2026-08-27 (1.7.0)** — Develop → DRM
  Diagnostics (Cmd+Opt+D). Netflix profile matrix + HDCP display-chain probe +
  live media/EME errors (`DRMDiagnosticsMonitor` user script, installed only in
  developer mode). Codec/HDCP results are device/build-fixed, probed once and
  cached.
- ~~Action toasts~~ **Done 2026-08-27 (1.7.0)** — top-right confirmation banner
  (`WindowState.showToast(_:icon:action:)`), same `.ultraThinMaterial` + Space
  tint as the window border with luminance-adaptive icon/text; optional click
  action (e.g. "Opened in new tab" → selects the tab; `newTab` returns its id).
- Full Instruments GUI trace (SwiftUI body counts, Energy Log)
- Sidebar scroll fps measurement
- ~~Offline Space Impact easter egg~~ **Done 2026-10-08** — an offline load
  (`NSURLErrorNotConnectedToInternet` / `…NetworkConnectionLost`) shows an
  endless, procedural side-scrolling shooter in the spirit of Nokia's *Space
  Impact* instead of a blank page: per-wave enemy type + formation generation, a
  boss with a random attack pattern each wave, one smooth difficulty dial
  (`(wave-1) + progress-through-wave`) ramping from **EASY** to **ULTRA** and
  beyond, and the classic homing-missile/laser/wall specials + power-ups
  (lives, special refills, and an 8-step gun ladder up to a piercing rapid fan,
  lost a step on a hit) (vector canvas, no assets). Served through a private
  `chord-offline://` scheme
  (`OfflineGamePage` + `OfflineGameSchemeHandler` in `ChordEngine`). The failed
  URL rides in the query, so the page's **Try again** button and `⌘R`
  (`WebKitEngine.reload`) retry the site; `handleSnapshot` keeps the game out of
  `lastKnownURL`, so reload/crash-recovery target the site. The scheme handler is
  re-asserted on each copied configuration, guarded — a popup config copied from
  a live view already carries it, and double-registration is an exception that
  aborts. Tests: `OfflineGamePageTests`, `OfflineGameE2ETests`.
- **Error page (2026-11-10, gn0.2)** — a load that fails before commit (`NSURLErrorDomain`, http(s)
  only, never cancelled) gets `ErrorPage` from a private `chord-error://` scheme, the offline
  game's sibling. `WebKitEngine.handleSnapshot` reports the pane at the *failed* URL with
  `PaneSnapshot.loadFailed` set, so the address field, the saved session and `reload` all use the
  real address and history skips it. No certificate bypass. Tests: `ErrorPageTests`,
  `ErrorPageE2ETests`.
- **Link destinations (2026-11-10, gn0.3)** — `LinkHoverMonitor` lives in the every-frame bundle
  (no new script, no timer, no SPI) and posts the link under the pointer; it travels
  `paneDidHoverLink` -> `PaneRuntime.hoveredLink`, never through `PaneSnapshot`, and only
  `LinkDestinationLabel` reads it. Anything added to the bundle counts against
  `PerfBudget.userScriptBytes`.
- **Launch phases (c1k.17)** — `perf env-ready / restore-start / restore-done / first-view /
  first-load-start / first-commit / extensions-start` are logged once per launch;
  `perf first-paint` is `didFinish` of the first page, so it depends on the site.
  The startup budget is judged at `perf first-commit` (800 ms) and `first-load-start`
  (400 ms) by `scripts/startup-gate.sh`, which `release.sh` runs.
