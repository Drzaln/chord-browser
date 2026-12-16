# Project Spec — Custom WebKit Browser for macOS

> Hand this whole file to Claude Code. Section 0 is the kickoff prompt; everything
> after it is reference material Claude Code should read before writing code, and
> re-read at the start of each milestone.

---

## 0. Kickoff Prompt

```
Read BROWSER_SPEC.md in full before writing any code.

We are building a native macOS browser in Swift on top of WKWebView. It is a
personal Arc replacement — Arc's interaction model, WebKit's engine.

Start with Milestone 1 only (Section 8). Do not scaffold future milestones.
Do not add features that are not in the current milestone's scope.

Before you write code:
1. Confirm the toolchain (Section 2) and tell me if anything is unavailable.
2. Propose the module/file layout for Milestone 1 and wait for my approval.

Then implement Milestone 1, and stop. I will review and tell you to continue.

Working agreements are in Section 11. Follow them strictly — especially the rule
about not inventing WebKit APIs. If you are unsure whether an API exists or what
its signature is, say so and ask rather than guessing.
```

---

## 1. Product Definition

A macOS browser, Chromium-free. Written as single-window and built that way
through M7; multiple windows were added afterwards (§4.9) without changing the
model — windows are views onto one shared tab world. The feature set is
deliberately small and closed — it replicates only what I actually use in Arc:

| # | Feature | One-line definition |
|---|---------|---------------------|
| 1 | Vertical tabs | Sidebar tab list, drag-reorderable, collapse-to-icons with hover-expand |
| 2 | Spaces | Named workspaces, each with isolated cookies/storage and its own tab set |
| 3 | Ephemeral tabs | Unpinned tabs auto-close after a configurable idle window (default 12h) |
| 4 | Command bar | Cmd+T overlay: navigate, search, jump to open tab, run commands |
| 5 | Split view | 2–4 web views tiled in one tab, resizable, persisted |
| 6 | Little Chord | Links from other apps open in a floating panel, promotable to a real tab |
| 7 | Extensions | WKWebExtension-hosted MV3 extensions, loaded from prepared directories (raw ZIP kept beside) |

**Explicit non-goals.** No AI features. No Easels/Notes. No iOS target. No
Windows/Linux. No Chrome Web Store integration. No telemetry of any kind.

Cross-device sync is opt-in, zero-server, and limited to the records defined in
[ADR 029](docs/adr/029-cross-device-sync.md); it never syncs WebKit session data
(cookies, storage, cache) or credentials.

---

## 2. Toolchain and Constraints

- **Language:** Swift 6, strict concurrency enabled.
- **UI:** SwiftUI for the sidebar, lists, and command bar. AppKit
  (`NSWindow`, `NSPanel`, `NSViewRepresentable`) wherever SwiftUI cannot reach —
  window management, non-activating panels, raw scroll-phase events.
- **Engine:** WebKit / `WKWebView`. **Never** shell out to Chromium, CEF, or
  Electron.
- **Deployment target:** macOS 15.4. This is a hard floor, set by
  `WKWebExtension` availability. Do not add fallback paths for older macOS.
- **Persistence:** SQLite via GRDB, or Core Data — propose one in Milestone 1 and
  justify it. Do not use both.
- **Dependencies:** minimize. Every third-party package needs a one-line
  justification before it is added.
- **Build:** Xcode project, buildable from CLI via `xcodebuild`. Keep it
  buildable at every commit.

---

## 3. Architecture

### 3.1 Layering

```
┌─────────────────────────────────────────────────┐
│  UI layer      SwiftUI views + AppKit windows   │
├─────────────────────────────────────────────────┤
│  Store layer   Observable app state, commands   │
├─────────────────────────────────────────────────┤
│  Engine layer  WebViewPool, DataStore registry, │
│                ExtensionHost, ContentBlocker    │
├─────────────────────────────────────────────────┤
│  Persistence   SQLite — spaces, tabs, history   │
└─────────────────────────────────────────────────┘
```

The UI layer must never touch `WKWebView` directly. It talks to the store; the
store owns the engine layer. This matters because web views are expensive,
crash-prone, and need pooling — that logic cannot be spread across views.

### 3.2 Core model

```swift
struct Space: Identifiable, Codable {
    let id: UUID
    var name: String
    var iconSymbol: String          // SF Symbol name
    var gradient: [ColorHex]        // 2–3 stops, drives sidebar theming
    var dataStoreID: UUID           // -> WKWebsiteDataStore(forIdentifier:)
    var sortIndex: Int
}

enum TabPlacement: Codable {
    // "pinned" is the Favourites icon grid (historical name). "bookmarked" is
    // Arc's Pinned-tabs list. Both are exempt from the idle sweep and both carry
    // a homeURL — the URL the tab returns to (double-click a favourite tile, or
    // click a selected Pinned row). See §4.1a.
    case pinned(order: Int, homeURL: URL?)         // Favourites grid; never auto-closed
    case bookmarked(order: Int, homeURL: URL)      // Pinned tabs; never auto-closed
    case ephemeral(order: Int)                     // auto-closed after idle window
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

Notes:
- `Pane` is the unit that owns a `WKWebView`. A tab with one pane is the normal
  case; split view is just a tab with more panes. Do **not** model split view as
  a separate type — that duplication is the single most common design mistake
  here.
- `interactionState` is `WKWebView`'s opaque restore blob (macOS 12+). Persist it
  on tab deactivation, not on every navigation.

### 3.3 Spaces and data isolation

Each Space gets its own `WKWebsiteDataStore(forIdentifier: space.dataStoreID)`.
This gives fully isolated cookies, localStorage, and cache per Space as
first-class WebKit API — two Google accounts logged in simultaneously with no
profile switching.

Requirements:
- Data stores are created lazily on first use and cached in a registry keyed by
  Space ID.
- A web view belongs to the Space it was created in: resolve the Space from the
  tab, never from the current selection, and tear the view down before moving a
  tab between Spaces. See ADR 006.
- Deleting a Space must call `WKWebsiteDataStore.remove(forIdentifier:)` to
  reclaim disk. Prompt before doing so; it is irreversible.
- One Space may be marked `isPrivate`, using `.nonPersistent()` instead.

### 3.4 Web view pooling

Do not hold a live `WKWebView` for every pane. Rules:

- Max ~12 live web views. Beyond that, evict least-recently-used panes: capture
  `interactionState`, tear down the view, keep the model.
- Reviving an evicted pane restores from `interactionState` — no full reload.
- All web views in a Space share one `WKProcessPool` and one
  `WKWebViewConfiguration` template.
- Implement `webViewWebContentProcessDidTerminate` on day one. Content processes
  die routinely; without this, a single bad page appears to hang the app.

---

### 3.5 Module layout

Ship as local Swift Package Manager targets, not one flat app target. The
boundaries are enforced by the compiler, which is the only enforcement that
survives a year of changes.

```
ChordApp/              // thin: App, main window, wiring only
Packages/
  ChordCore/           // Space, Tab, Pane, value types. Zero imports.
  ChordPersistence/    // schema, migrations, repositories. Imports Core.
  ChordEngine/         // WebKit isolation layer. Imports Core.
  ChordStore/          // observable app state + commands. Core+Engine+Persistence.
  ChordExtensions/     // WKWebExtension host. Imports Core + Engine. (M7)
  ChordUI/             // SwiftUI views. Imports Core + Engine + Store.
  ChordTestSupport/    // fakes, fixtures, builders. Test-only.
```

Implemented as one `Packages/Package.swift` with a target per entry, not one
manifest each — identical compile-time enforcement, one file to maintain. See
ADR 005 for `ChordStore`, which 3.1 requires but the original list omitted.

Rules:
- `ChordCore` imports nothing but Foundation. No WebKit, no SwiftUI. If a type
  in Core needs to know about `WKWebView`, the design is wrong.
- **`ChordUI` must not import WebKit.** It receives an opaque view from Engine
  via a `NSViewRepresentable` factory (`AnyWebSurface`). This single rule is what
  will let you swap, wrap, or mock the engine later. UI does import Engine — it
  has to, to name the surface type — but no `WK*` type appears in Engine's
  public interface.
- Dependencies flow downward only. No target imports a target above it. If you
  need an upward call, define a protocol in the lower target and inject.
- Each package has its own test target.

### 3.6 Seams and dependency injection

Every boundary that touches the OS gets a protocol. Not for ceremony — for
testability and for surviving WebKit API churn.

```swift
protocol WebEngine {
    func makeView(for pane: Pane, in space: Space) -> AnyWebSurface
    func evict(paneID: UUID) async -> Data?      // returns interactionState
    func liveViewCount() -> Int
}

protocol TabRepository {
    func load(spaceID: UUID) async throws -> [Tab]
    func save(_ tabs: [Tab]) async throws
}

protocol Clock { var now: Date { get } }         // ephemeral sweep is testable
protocol ExtensionHost { ... }
```

- Concrete types (`WebKitEngine`, `SQLiteTabRepository`, `SystemClock`) live in
  their own packages and are the only things that import the framework.
- Inject through a single `AppEnvironment` struct constructed at launch and
  passed down. No singletons, no service locator, no `@EnvironmentObject` for
  services — SwiftUI environment is for view concerns only.
- Every protocol has a fake in `ChordTestSupport`. Sweep logic, ranking, and
  restore should be testable with zero WebKit involvement.

### 3.7 Errors, logging, diagnostics

- Typed errors per package (`PersistenceError`, `EngineError`). No bare
  `NSError`, no stringly-typed failures.
- Use `os.Logger` with one subsystem and a category per package. No `print`.
  Signposts around launch, Space switch, and restore so Instruments traces are
  readable without instrumentation work later. All text logging goes through the
  `ChordLogging` package's `AppLog`, which mirrors every line to a **rotating
  file** (5 MB, keeps one backup) in `Application Support/<app>/Logs/` — the file
  is the read-back path on machines where `log show` is unavailable.
- User-facing failures degrade gracefully: a corrupt tab row is skipped and
  logged, never a launch crash. Persistence must be defensive — it is the one
  subsystem where a bug costs the user data rather than a reload.

---

## 4. Feature Specs

### 4.1 Vertical tabs (sidebar)

- Sections top-to-bottom: Favourites grid, Pinned tabs, new-tab affordance,
  ephemeral tabs, Space switcher (on the bottom bar).
- Drag to reorder within a section, drag across sections to change placement,
  drag onto a Space in the switcher to move between Spaces.
- Collapsed state shows favicons only; hovering the collapsed sidebar expands it
  as an overlay without shifting web content.
- Sidebar background carries the active Space's gradient with a material overlay.

### 4.1a Favourites and Pinned tabs (three tiers)

Three tab tiers, matching Arc, all per-Space:

- **Favourites** — an icon grid at the top (`TabPlacement.pinned`). Exempt from
  the idle sweep.
- **Pinned** — a list section between the favourites grid and the New Tab
  affordance (`TabPlacement.bookmarked`), under a collapsible header showing a
  count. Collapse state is per-Space and persisted (a window preference in
  `UserDefaults`, not the schema). When collapsed, the active Pinned tab's row
  stays visible (highlighted) so the tab you are on is never hidden. Exempt from
  the sweep.
- **Ephemeral** — the loose tabs the sweep may close (§4.3).

Both non-ephemeral tiers carry a **home URL** — the URL the tab was pinned at:

- **Return to home**: double-click a favourite tile, or click an already-selected
  Pinned row. Context menu: *Return to Pinned URL*.
- **Re-home**: *Set Current Page as Pinned URL* replaces the home with the
  current page.
- **Close keeps the entry** (Cmd+W, the × button, "Close Tab"): a favourite or
  Pinned tab is **unloaded, not removed** — the live web view is torn down but the
  sidebar entry stays, keeping its favicon. A favourite keeps its current page
  (state captured, restored on reopen); a Pinned tab returns to its home URL.
- **Pin/unpin**: *Pin to Favourites* / *Pin Tab* / *Add to Favourites* / *Unpin*,
  or by dragging between sections. Pinning captures the current URL as the home;
  re-pinning preserves an existing home. A favicon carried onto a reset home is
  kept only when it matches the home's origin (favicons are per-origin).

### 4.2 Spaces

- Switch via sidebar click, `Cmd+1...9`, or two-finger horizontal swipe.
- Swipe must track the trackpad continuously and rubber-band at the ends. This
  requires raw `NSEvent` scroll-phase handling (`.began` / `.changed` / `.ended`
  with `momentumPhase`), driving animation progress directly — not a discrete
  `NSGestureRecognizer`. Hand off to a spring on release.
- Space switch animates the sidebar gradient between color sets.

### 4.3 Ephemeral tabs

- A background sweep runs every 5 minutes.
- Any `.ephemeral` tab whose `lastAccessedAt` is older than the idle window
  (default 12h, user-configurable, "never" allowed) is closed.
- Closed tabs go to a recoverable archive (last 100), searchable from the command
  bar. Never hard-delete on sweep.
- Favourites and Pinned tabs are exempt (only `.ephemeral` is swept).
  Audio-playing tabs are exempt — detected by injected
  user script, since no public WebKit API reports playback (ADR 008). The
  selected tab is also exempt.

### 4.4 Command bar

- `Cmd+T` and `Cmd+L` both open a non-activating `NSPanel` centered over the
  window. They differ only in what Return does: `Cmd+T` opens the result in a
  **new tab**, `Cmd+L` navigates the **current** tab.
- Single input. Ranked results across: open tabs, history, bookmarks, commands,
  then raw URL / search-query fallback.
- **The whole bar is scoped to the window's active Space** — its open tabs, its
  history, its archive. Nothing from another Space appears, so typing never
  switches Space as a side effect (opening in another Space is a deliberate move,
  not a search result).
- Fuzzy scoring with recency weighting. Open tabs outrank history at equal score.
- **Arc order: the best matching open tabs lead** ("Switch to Tab") — up to two —
  with the raw URL / search fallback directly below them ("Go to Page" /
  "Search") — one arrow away. With no open tab matching, the fallback holds the
  top slot, because the bar is for getting somewhere and Return must act on what
  was typed. Further matching tabs keep their ranked place below the fallback.
- Every row states what Return will do to it ("Switch to Tab", "Go to Page",
  "Search"…), before it happens, not after.
- Return acts per the mode above; `Cmd+Enter` forces a new tab from either mode;
  Esc dismisses. Choosing an already-open tab always switches to it rather than
  opening a duplicate.

### 4.5 Split view

- `Cmd+Shift+D` splits the focused tab. Up to 4 panes.
- **Dragging a sidebar tab onto the content area** splits the tab it lands on,
  adding the dragged tab's page as a pane. The dragged tab is *moved*, not
  copied — it stops being its own row. A drop onto a tab that already has 4
  panes is refused and the dragged tab is left untouched.
- Drag dividers to resize; `widthFraction` persists per tab.
- Each pane has independent focus, navigation, and back/forward history.
- Closing down to one pane converts the tab back to a normal tab.

### 4.6 Little Chord

- App registers as an HTTP/HTTPS handler in `Info.plist`.
- External link → borderless `NSPanel`, scale-and-fade in from cursor position.
- The panel is moved by dragging its header — the borderless window has no
  titlebar, so the header carries a `WindowDragGesture` explicitly (AppKit's
  `isMovableByWindowBackground` no longer receives the click under a
  SwiftUI-hosted borderless panel on macOS 27).
- `Cmd+O` promotes it into a real tab in the active Space. Esc dismisses.
- Panel is independent of the main window and may appear when the main window is
  closed.

### 4.7 Extensions

- Host via `WKWebExtensionController` + `WKWebExtensionContext`, **one controller
  per Space** (ADR 011 — resolves §12; storage isolation lives on the
  controller's configuration and data store, so per-Space contexts on a shared
  controller would not isolate).
- Load from a prepared directory in
  `~/Library/Application Support/<App>/Extensions/<slug>.prepared`, with the
  signed ZIP kept beside it as `<slug>.zip` for provenance. The prepared copy is
  the signed bundle plus Chord's narrow compatibility shim; the signature is
  verified before the copy is prepared.
- **Chrome identity.** Every bundle gets a Chrome-style id (32 letters `a`–`p`)
  and the stable `chrome-extension://<id>/` origin. CRX3's `crx_id` must match
  the proof key; CRX2 derives it from the embedded public key; a plain
  `.xpi`/`.zip` falls back to its manifest `key`, then its source path. This is
  what native-messaging hosts and extension code expect.
- Ship a small CLI or in-app helper to unpack a `.crx` into that directory.
  Chrome Web Store installs are supported through the store's public CRX update
  endpoint, with the CRX3 signature verified before install (ADR 026). The
  in-page "Add to Chord" relay is a later UI slice; Settings accepts a store
  link or id now.
- MV3 only. Do not add MV2 shims.
- **Signature verification is warn-but-install (ADR 017).** `ChordCrypto`
  verifies the CRX2/CRX3 signature at install; a valid signature from a pinned
  key is `.trusted`, a valid one from an unknown signer is `.verified`, and
  unsigned `.xpi`/`.zip` or tampered bundles still install but are flagged in the
  UI (row icon, install-time message, enable-time confirmation) rather than
  silently trusted. In this milestone the verifier also binds the CRX3 proof key
  to the declared `crx_id`.
- Surface extension toolbar popovers in the sidebar header.
- **Compatibility shim.** Apple's `WKWebExtension` remains the runtime; Chord
  fills APIs WebKit lacks with a Search-derived shim. It covers offscreen,
  bookmarks, history, downloads, side-panel fallback, folders-as-tab-groups,
  scripting/userScripts, notifications, TTS, sessions/topSites fallbacks,
  native messaging, OAuth sign-in (`identity.launchWebAuthFlow` in its own
  window), window/tab moves (`windows.create`, `tabs.move`),
  `externally_connectable` page messaging, and screen recording
  (`desktopCapture` + the `getUserMedia` desktop constraints, through WebKit's
  own `getDisplayMedia` picker; `tabCapture` is still refused, ADR 012). The
  WebKit-adjacent half lives in
  `ChordExtensions`; the
  Store-side data answers live in `ExtensionShimService`. Do not let this grow
  into a general WebExtensions implementation without a narrow native answer
  and a real-extension test: Kagi's Orion reached ~70% coverage after six years
  with a funded team. Chrome Web Store install/update remains out of scope
  through the public CRX endpoint only; hosting or proxying the store is out of
  scope.

### 4.8 Content blocking (independent of extensions)

- Compile EasyList + EasyPrivacy into `WKContentRuleList` at first launch, cache
  the compiled list, recompile weekly.
- **Per-list refresh.** Each list is fetched, hashed, compiled, and timed
  independently under its own content-hashed identifier. A failure fetching one
  list defers only that list — its sibling still updates, and the failed list
  keeps its last good set and retries next launch.
- This is native, fast, and often removes the need for a blocking extension.
- **Network + cosmetic filtering.** Network rules (`||host^`, options, `@@`
  exceptions) drop requests; element-hiding rules (`##`/`###`, domain-scoped)
  become `css-display-none`. Standard CSS `:has()` is honoured — WebKit's
  selector engine compiles it, verified end-to-end — so container-hiding rules
  (hide the wrapper that _contains_ an ad) work. Proprietary procedural cosmetics
  (`:upward`, `:xpath`, `:-abp-`, scriptlets, …) are outside the declarative API
  and are dropped-and-counted, never mis-applied.
- **Scope limit (honest):** `WKContentRuleList` cannot run scriptlets by Apple's
  design, so first-party-served video ads (e.g. YouTube's) are _not_ blockable
  through this path. That would require a separate JS-injection engine, which is
  out of scope for the native approach.
- **Extension ad blockers do not substitute.** AdBlock/uBlock Origin block via
  `declarativeNetRequest`; their rule sets (~63k) exceed WebKit's ~50k limit and
  are rejected, and Apple's `WKWebExtension` offers no request-blocking or
  scriptlet injection. Chromium browsers (Arc/Brave/Chrome) and Orion (WebKit +
  its own extension runtime) can run them; this native-WebKit stack cannot. See
  CHECKPOINT "Ad-blocking & YouTube" for the full analysis and the two (large,
  out-of-scope) future options.

### 4.9 Post-spec additions (shipped, agreed one at a time)

Everything above is the original contract. The items below were asked for after
M7 and built one at a time with the user's explicit go-ahead, as §11 requires.
They are recorded here so the spec still describes the shipping browser (§7.6);
each carries its own ADR or CHECKPOINT section for the reasoning.

- **Multiple windows.** `Cmd+N`. Sidebar state, active Space, selection, and find
  are per window (`WindowState`); tabs, Spaces, folders, and persistence stay
  shared (`TabStore`). Tabs drag between windows, with a confirmation when the
  move crosses Spaces — a cross-Space move changes cookie stores. Each window's
  Space and tab persist (`v9_window_layout`). A mutation removing tabs or Spaces
  must call `reconcileWindows(excluding:)`, and anything asking "is this tab in
  use?" must ask every window, which is what stops the sweep archiving a page
  another window is showing.
- **Folders.** Collapsible, renamable sidebar groups (`v7_folders`). Foldered
  tabs are sweep-exempt, alongside the two pinned tiers of §4.1a.
- **Bookmark HTML import.** **File → Import Bookmarks…** parses the
  Netscape-format export every browser writes (`NetscapeBookmarkParser` in
  ChordCore) into the existing folder tree and Pinned tier. The dry-run alert
  shows folder/bookmark/skip counts before writing. Only `http`/`https` is kept;
  a URL repeats at most once per folder; nesting past 64 levels is skipped and
  reported. Chord's folders are flat, so a nested path becomes one folder named
  `Parent / Child`. No new schema and no second persistence path: the apply pass
  uses `TabStore`'s existing `TabRepository` and `FolderRepository` seams.
- **Arc import.** `File ▸ Import from Arc…` reads Arc's
  `StorableSidebar.json` from a user-chosen data folder. Parsing is pure
  (`ChordCore/ArcImport.swift`, `ArcSidebarParser`): unknown keys and missing
  arrays are tolerated, folder depth is capped at 64, the whole graph is capped
  at 5 000 items, cycles terminate, and only http(s) URLs survive (credentials
  stripped, `arc://`/extension/file URLs reported). The plan is then applied by
  `TabStore+ArcImport`: Spaces matched by name, Arc's Pinned list → `.bookmarked`
  homed at the URL, top apps → `.pinned` favourites, Arc folders → flat
  `Folder`s named `Parent / Child` (same-named folders in one Space merge). A
  re-import adds nothing; a corrupt file returns no plan, so nothing is written.
  Disabled in private windows, and the archive is never touched.
- **Chromium password import** (2026-10-25) — **File ▸ Import Passwords…**
  reads a Chromium browser's `Login Data` (Chrome, Chromium, Chrome
  Beta/Dev/Canary, Arc, Brave, Edge, Vivaldi, Opera, Opera GX, Dia, Helium,
  Comet) and writes the logins through the existing `CredentialVault`. A profile
  in its usual place identifies its browser from the path; a copied or
  `--user-data-dir` profile prompts for the browser, because the Keychain
  service is never inferred from an arbitrary folder name. The
  source database is **never opened in place**: `ChromiumLoginDatabaseReader`
  copies it and its `-wal`/`-shm`/`-journal` siblings into a new `0700` temp
  directory, creates the copy `0600`, and removes the directory in a `defer`
  on success and on every thrown error. The browser's Safe Storage key is read
  from the Keychain as **raw text**, then stretched exactly as Chromium does:
  PBKDF2-HMAC-SHA1, salt `saltysalt`, 1003 iterations, 16 bytes; rows are
  AES-128-CBC with a sixteen-space IV and a `v10`/`v11` prefix. A 32-byte
  origin-binding prefix on the plaintext is stripped only when it verifies
  against the row's signon realm. `v20`/`v21` (app-bound encryption) and `v12`
  are refused by name; a wrapped key is reported, never guessed at. The dry-run
  alert names the browser/profile and counts imported / username-only / already
  present / skipped / undecryptable rows before anything is written; Cancel
  writes nothing. Origins go through `CredentialOrigin.strict` — HTTPS only,
  exact scheme+host+port — so `file:`, `javascript:`, `chrome-extension:`,
  Android realms, embedded `user:pass@` addresses, and plain-HTTP rows are
  refused and counted (HTTPS-only is deliberate: the vault would never fill an
  HTTP origin). Empty usernames and Chromium's blacklist rows are skipped; a
  row with an empty password records the username with **no Keychain item**;
  an existing `(origin, username)` is never overwritten. No plaintext is logged,
  no ciphertext reaches the UI, no schema changed, and the menu item is disabled
  in private windows (the store refuses one too). Tests build synthetic
  Chromium databases and cover v10/v11, the wrong key, malformed ciphertext,
  empty passwords, duplicates, refused schemes, temp-copy lifetime, and
  redaction.
- **Sleeping tabs** (2026-10-25) — a tab left alone gives its page back while
  keeping its place: the sidebar row, title, favicon, placement, back/forward
  history and scroll position stay, the `WKWebView` and its content process go
  (`v16_tab_sleep`, `Tab.isSleeping`). **Sleeping is not closing**: the ephemeral
  sweep (§4.3) *archives* a tab, this keeps it. The pure `TabSleepPolicy`
  (ChordCore) sleeps a tab after **30 minutes** idle, or **2 hours** once the
  user has woken it before, and never touches: the tab on screen in any window
  (a split is one tab, so both panes stay), favourites, Pinned tabs, private
  tabs, a page playing audio (the §4.3 audio state, not a second probe), a page
  holding unsent text (`TypedTextProbe`), or a tab with a download in flight.
  Teardown is `WebEngine.evict` and revive is the ordinary
  `interactionState` → `resolveInteractionState` → `surface` restore of ADR 010,
  so no new WebKit path exists. Waking comes from a click, the command bar,
  history, an extension, or the `surface` safety net (which covers the paths that
  set a selection directly); a slept tab shows its last thumbnail or its
  favicon-and-title card, never a blank one. Persisted, so a slept tab comes back
  slept after a relaunch. **One idle timer**: the sweep pass sleeps first, and a
  tab that is asleep is not archived — sleeping takes precedence over closing,
  and an opened tab is never swept into the archive again, while a tab never
  opened still is. Settings → General turns it off (`prefs.sleepingTabsEnabled`,
  on by default). Non-spec, user-requested; design note in
  `docs/design/tab-sleep.md`.
- **Reader mode** (2026-10-25) — `Cmd+Shift+R`, View ▸ Reader Mode, or the
  reader toolbar's close button turns the focused pane's article into a reading
  view and back. **The page is never navigated, reloaded or scrolled**: the live
  `WKWebView` stays mounted underneath and Reader is a Chord-owned overlay, so
  leaving restores the page at the scroll position it already held. Extraction
  is one evaluation in the app's isolated content world
  (`ChordEngine/ReaderMode.swift`, `.defaultClient`, main frame only): it walks
  the block-level DOM, drops hidden nodes, `nav`/`aside`/`footer`/`form` and
  password controls, resolves images through `currentSrc` (so `srcset` and
  lazy-loading show the picture the page showed), records iframe sources and
  drawn heights, and returns **structured data — never HTML**: title, site,
  byline, text blocks, image URLs with captions, iframe URLs. `ReaderExtraction`
  (ChordCore, pure) scores candidate containers by prose length minus a 0.9
  link-text penalty, with a block-count bonus and semantic bonuses for
  `<article>`/`<main>`/`role=main` (and a `<body>` penalty); it requires **500
  characters of non-link prose** (a link farm has none) and assembles the
  article. `ReaderMarkup` (ChordCore) escapes every text value and allows only
  `http(s)` image/iframe URLs; the reader document carries a restrictive CSP and
  its `WKWebView` has JavaScript disabled and a non-persistent data store, so no
  page script runs in the view. Light/dark follows the window. **Always open**
  stores a host rule (registrable domain from the toolbar, any host from
  Settings → Sites → Reader) and the next load of that site auto-opens the
  reader through the existing `paneDidLoad` delegate callback — a page with no
  article simply stays as itself, silently. Shortcut is free: `Cmd+R` remains
  Reload. Tests: `ReaderExtractionTests` over four HTML fixtures (news, blog,
  docs, link farm), `ReaderMarkupTests`, `ReaderSiteTests` and
  `ReaderStoreTests`. Non-spec, user-requested.
- **Site-search chips** (2026-10-25) — typing a site prefix in the command bar
  leads with **Search <site>**: `red swiftui` offers "Search Reddit for
  “swiftui”", Return opens that site's results, and Tab puts the site in the
  field as a **chip** while the words stay the query. Backspace on an empty
  query removes the chip and restores the plain bar. The built-in list lives in
  `SiteRegistry` — one table that also serves `@site`, `!engine`, and the
  starter keyword shortcuts, so those paths cannot disagree — and covers at
  least Google, YouTube, Reddit, Wikipedia, GitHub, Stack Overflow, Amazon,
  X/Twitter, Hacker News, npm, DuckDuckGo, Bing, and Brave. **Precedence:** an
  explicit keyword (user-typed token → template) wins over a chip row; a chip
  row wins over the leading open tabs and the URL/search fallback, except that
  a bare site name still switches to an already-open tab for that site; a
  bare host-like token (`reddit.com`) still navigates; `@`/`!`/`?` prefixes keep
  their existing meaning. The fallback row is never removed, only displaced
  from the top slot. Once a chip is in the field, it outranks a keyword: the
  words belong to the site, and the web-search fallback is suppressed.
  **OpenSearch discovery** is lazy and offline-safe: after a **home page**
  load only (https, path `/` or empty, non-private tab, setting on), the app
  asks the page — in the isolated world, never a user script — for a
  `<link rel="search">`; an unknown site's descriptor is read from the **same
  registrable domain only**, over https, with an ephemeral cookie-free session,
  a 64 KB cap, a 10-second timeout, and same-site redirects only. The
  description's own `ShortName` is ignored (the site is named by its host), the
  template must be https, same-site, and contain exactly one `%s`, and the
  result is cached as a preference, capped at 40. A cached site is never fetched
  again; a host is asked about at most once per app session; nothing is fetched
  before a visit, nothing is prefetched, typing never touches the network, and
  a failure is silent. Settings → General turns the whole feature off (both
  chips and discovery) and can forget learned sites. Matching and expansion are
  pure (`ChordCore/SiteSearch.swift`); tests are `SiteSearchTests` and
  `SiteSearchStoreTests`. Non-spec, user-requested.
- **Per-tab mute**, and **Peek** (a link clicked in a Favourite/Pinned tab opens
  in a floating, promotable panel instead of navigating the protected page away).
- **Site permissions** — camera, microphone, location, and notifications asked
  once per (Space, origin) and remembered, managed in Settings.
  `v10_site_permissions`, re-scoped by `v11_site_permissions_per_space`. **ADR
  014.**
- **Web notifications** — `window.Notification` shimmed and delivered through
  `UNUserNotificationCenter`; not Web Push. **ADR 015.**
- **Web geolocation** — `navigator.geolocation` shimmed and served from the
  host's `CLLocationManager` (macOS WKWebView has no CoreLocation provider, so
  the native permission delegate never fires); ask-once per (Space, origin) via
  the site-permission path above, then the OS TCC gate. `watchPosition` polls
  in-page. The requestGeolocationPermissionFor SPI stays wired as
  belt-and-suspenders for a WebKit build that does route geolocation natively.
- **Screen-share awareness** — banner, working Stop, Presentation mode. Tab
  capture is not available on WebKit. **ADR 012.**
- **YouTube ad skipping** — a page-side user script, deliberately outside the
  §4.8 content-blocking pipeline, which cannot reach first-party video ads.
  **ADR 013.** Selector upkeep is a recurring maintenance item (the
  `chord-browser-youtube-ads` skill).
- **Configurable search engine, new-tab behaviour, archive window, and
  User-Agent** — Settings → General. Includes the §9.6 **per-domain UA override
  map** (add/remove rules, per-site presets — `UserAgentOverride`,
  `GeneralSettings.perDomainRules`). A rule applies on the next load.
- **Password vault** — saves and fills logins. Metadata in SQLite
  (`v12_credentials`, `v13_credential_never_save`), secrets in the Keychain via a
  new `ChordSecrets` package (with `ChordCrypto`, one of two Security
  importers, handling extension signatures — **ADR 017**). Fill requires an exact origin match and a user gesture;
  reveal is gated on Touch ID. Built because the alternatives were measured shut:
  WebKit exposes no autofill API, passkeys need an entitlement a free account
  cannot hold, and MV3 password managers die on `chrome.offscreen`. The vault
  **locks** — on an idle timeout (Settings → Passwords, default 15 minutes), on
  sleep, on screen lock, and on demand — and a locked vault must be unlocked
  before a fill, on the same click that asked for it. The gate is app-level
  `LocalAuthentication`, not a Keychain access-control item: it stops a person at
  your unlocked Mac, not code running as you. Design and threat model in
  `docs/design/password-vault.md`.
- **Private windows** — `Cmd+Shift+N`. A private window is locked to a throwaway
  private Space (§3.3's `isPrivate`, so a `.nonPersistent()` data store), created
  when it opens and destroyed when it closes: no Space switcher, no pinned tiers,
  fresh cookies. Nothing it does is written — not tabs, Spaces, window layout,
  interaction state, history, the sweep archive, recently-closed, or site
  permissions — and the vault fills but never offers to save. "New Blank Tab"
  moved to `Cmd+Opt+N` to free the conventional binding. The one thing it cannot
  do is hide the user from the sites they visit, which the window says on itself.
- **History window** (`Cmd+Y`), per-Space to match the data-store isolation
  (`v6_history_per_space`), with search, grouping by day, and delete.
- **Settings sheet** (`Cmd+,`) — General, Privacy & Data (clear browsing data
  across every Space; site-permission management), Extensions.
- **Self-updates from GitHub releases** — **Settings → Updates** hits
  `GET /repos/Drzaln/chord-browser/releases/latest`, compares the tag to the
  installed version (SemVer; prereleases are never offered), and — only on a
  click — downloads the zip, extracts it with `ditto` (preserves bundle
  symlinks/permissions), and swaps the `.app` into `/Applications`. Manual by
  design: nothing downloads without consent, and relaunch waits for the old
  process to exit so the session flush runs. All of it lives in a new
  Foundation-only `ChordUpdater` package (`Version`, `GitHubRelease`,
  `GitHubReleaseChecking`, `AppInstaller`, `UpdateController`); the UI layer
  alone touches AppKit (relaunch/terminate), so the one-OS-framework-per-target
  rule of ADR 011 holds. **ADR 021.**
- **Frosted-glass chrome** — see §5.
- **Edge-to-edge fullscreen** — with the sidebar collapsed, entering native
  fullscreen (the green button / `Ctrl+Cmd+F`) drops the Space-tinted border:
  the content card's inset and corner radius both go to zero, so the page reaches
  the screen edges. Revealing the sidebar or leaving fullscreen restores the
  border. Non-spec, user-requested (Arc behaviour); details in the CHECKPOINT
  sidebar section.
- **Ctrl+Tab MRU tab switcher** — the active Space's tabs in
  most-recently-used order (`Tab.lastAccessedAt`, bumped on every select), not
  sidebar order. A quick `Ctrl+Tab` tap jumps to the most recent tab; holding
  `Ctrl` shows a centered horizontal card row with page thumbnails (captured on
  show via `WKWebView.takeSnapshot`; `Tab`/`Shift+Tab` step it, release commits).
  Stepping lives in a local key monitor rather than the menu key equivalent —
  a monitor sees every keyDown before AppKit's key-equivalent matching, which
  the web view or full-keyboard access can swallow. Switching tabs also makes
  the page the window's first responder (`focusWebView`), so page shortcuts
  (spacebar, arrows) work without a click. Non-spec, user-requested; details in
  the CHECKPOINT 2026-08-23 section.
- **Closing a tab returns to the previously active tab** — closing the current
  tab hands focus to the tab that was active just before it (Chrome/Firefox/Arc
  behaviour), tracked per window in `WindowState.selectionHistory` (an
  ephemeral, capped recency stack written by `select`, new-tab, space switch,
  reopen, and the close fallbacks). A tab another window is currently showing is
  never picked — one web view cannot live in two windows. When the history has
  nothing usable (e.g. right after launch) the window goes **blank** (nothing
  rendered, like Arc) and offers the command bar for an immediate destination —
  for every tier. A favourite or Pinned tab is only *unloaded*; a loose tab is
  removed, and closing the last one opens no fresh tab (2026-11-02; until then
  a loose tab fell back to its slot neighbour). Drag-to-split, which removes
  its source tab and then selects the drop target, keeps the slot fallback.
  Non-spec, user-requested; details in the CHECKPOINT 2026-08-26, 2026-09-08
  and 2026-11-02 sections.
- **Developer mode, page zoom, DRM diagnostics, action toasts** (2026-08-27,
  1.7.0; details in the CHECKPOINT 2026-08-27 section):
  - **Developer mode** — a global toggle (Settings → General + **Develop** menu),
    off by default even in release. When on, the engine sets the private
    `developerExtrasEnabled` KVC key per view, which makes WebKit's **Inspect
    Element** context menu appear; **Show Web Inspector** (`Cmd+Opt+I`) opens the
    detached inspector through the private `_inspector` object (there is no
    public API; a detached window is the only form a WKWebView inspector takes).
    Off is the release gate — no extras, no inspector.
  - **Page zoom** — View menu `Cmd+=`/`Cmd+-`/`Cmd+0`, full-page at the
    layout/viewport level via `WKWebView.pageZoom`, on a discrete `PageZoom`
    ladder (`ChordCore`), global and persisted.
  - **DRM diagnostics** — Develop → DRM Diagnostics (`Cmd+Opt+D`). Probes the
    Netflix profile matrix (HEVC/HDR10 4K, Dolby Vision, AC-3/E-AC-3/AAC) plus
    AV1/VP9/HEVC/H.264 and the HDCP display chain (1.4/2.2/2.3) via
    `mediaCapabilities.decodingInfo`, and surfaces live media/EME errors from a
    `DRMDiagnosticsMonitor` user script. The codec/HDCP results are
    device+build+display-chain properties, so they're probed once and cached;
    the monitor is installed only in developer mode.
  - **Action toasts** — top-right confirmation (`WindowState.showToast`), same
    `.ultraThinMaterial` + Space-tint as the window border with
    luminance-adaptive icon/text. Actionable toasts (e.g. "Opened in new tab")
    are tappable and run an action — `newTab` returns the new tab's id so the
    toast can select it.
- **Picture-in-Picture** (2026-09-10, 1.10.0; details in the CHECKPOINT
  2026-09-10 section) — View menu `Cmd+Ctrl+P` floats the active page's best
  `<video>` into a native macOS PiP window. **App-driven**, because a macOS
  `WKWebView` does not expose the standard `requestPictureInPicture()` API
  (`document.pictureInPictureEnabled` is false; the knob that enables it,
  `WKWebViewConfiguration.allowsPictureInPictureMediaPlayback`, is
  iOS/Catalyst-only). It drives the legacy `webkitSetPresentationMode("picture-in-picture")`
  path instead — the one Safari's own PiP uses — and that path needs the private
  `WKPreferences` KVC key `allowsPictureInPictureMediaPlayback` set, or the call
  returns without error but never floats (the reason the first attempt silently
  no-op'd). A `PictureInPictureMonitor` user script watches
  `webkitpresentationmodechanged` so the menu's Enter/Exit label stays honest
  when PiP is started/ended outside the command. Non-spec, user-requested.
- **Routing rules and site overrides** (2026-10-23; ADR 023 and ADR 024) —
  Settings → Sites. **Routing rules** send a site's links to the Space it belongs
  in (host pattern → Space, subdomains included, longest match wins). A rule is a
  default: split, Peek, and private windows win. An external launch switches to
  the target Space and selects the tab; a ⌘-clicked / `target=_blank` link is
  appended there in the background with a toast. `window.open()` popups are not
  routed (their web view is bound to the opener's data store). **Site overrides**
  are per-site CSS, JS, and a list of hidden elements (`display: none` in an
  injected stylesheet, so it survives SPA re-render). An in-page element picker
  writes the shortest usable selector; it is main-frame only. Both apply on the
  next load, are stored as preferences (`prefs.routeRules`,
  `prefs.siteOverrides`), and are ignored in private windows (rules) / global
  across Spaces (overrides). Non-spec, user-requested.
- **Offline Space Impact easter egg** (2026-10-08; details in the CHECKPOINT
  2026-10-08 section) — when a navigation fails for want of a network
  (`NSURLErrorNotConnectedToInternet` / `NSURLErrorNetworkConnectionLost`), the
  pane shows a side-scrolling shooter in the spirit of Nokia's *Space Impact*
  instead of a blank page. **Endless and procedural**: enemy type pool and
  formation are drawn per wave, a boss with a random attack pattern ends each
  wave, and one smooth difficulty dial ramps speed/HP/fire-rate/spawn-rate/group
  size from **EASY** to **ULTRA** and beyond — infinitely replayable, no ceiling.
  The classic homing-missile / laser / wall specials and power-ups return (lives,
  special refills, and an 8-step gun ladder — single → double → triple → quad →
  quint fan → rapid → piercing fan → full pierce — lost a step on a hit), all
  vector-drawn on a canvas with no external assets.
  Served through a
  private `chord-offline://` scheme (`OfflineGamePage` + `OfflineGameSchemeHandler`
  in `ChordEngine`), so it never enters history and never runs under a site's
  origin; the failed URL rides in the query, so the page's **Try again** button —
  and `⌘R`, via `WebKitEngine.reload` — retry the real site. Typing
  `chord-offline://no-internet` opens it directly. Non-spec, user-requested.

- **Perf against Safari, and background tabs** (2026-10-29 → 2026-11-01, the
  c1k epic; numbers in `docs/perf/`) — hidden tabs get WebKit's hidden-page
  timer throttling with auto-increase; extension workers woken on a cycle are
  held (`ExtensionKeepAlive`) and the hold renewed while still woken, rather
  than a web process launched per wake; extensions load after the first
  paint; perf budgets are asserted in tests. Settings → General → **Suspend
  tabs you can't see** chooses `inactiveSchedulingPolicy` `.suspend` (on) or
  `.none` (off, the default): `.throttle` is never used because macOS 27
  suspends those pages too, and a suspended page can leave the UI running a
  display link (a WebKit bug; repro and report in
  `docs/perf/webkit-display-link/`). Non-spec, user-requested.
- **Extension follow-ups** (2026-10-31 → 2026-11-01) — a recording pill names
  the extension capturing the screen/camera/microphone, with Stop; offscreen
  AUDIO_PLAYBACK documents sit in a never-shown window so WebKit plays their
  media; script errors (WebKit's code 7) show in Settings → Extensions with a
  Copy button; an extension page a site may not open shows a page saying so;
  cross-origin-isolated pages load.
- **Extension pinning** (2026-11-04, 1.24.0; non-spec: user-requested) —
  Chrome's "pin to toolbar" for the address field's extension buttons. Only
  pinned extensions show there, capped by the field's width so the address
  keeps 96 pt; the rest (unpinned or overflowing) run as usual and open from the
  … panel. Pins are per extension, app-wide (`extensions.pinned` preference);
  extensions installed before pinning existed start pinned, later installs
  unpinned. The … panel holds a floating sidebar open, like the Downloads
  popover.
- **Find a setting** (899.7, built 2026-10-25, restored 2026-11-12 as gn0.5;
  non-spec: user-requested) — the Settings sheet is searchable. `Cmd+F`
  focuses the field while the sheet is up (the Find… menu routes the key there
  instead of opening find-in-page behind it). One catalog
  (`ChordUI/Settings/SettingsCatalog.swift`) names every row's section, title,
  blurb and keywords, and all eight panes draw their rows from the same row
  enums through `SettingsRows`, so a row cannot be on a page and missing from
  search. Matching folds case, diacritics and width; ranking is title prefix,
  title contains, keyword, blurb, section, with every query word required.
  Find-only notes answer lookalikes that are not settings (appearance, page
  zoom, private windows, downloads, content blocking). Tests:
  `SettingsCatalogTests`.
- **File uploads** (2026-12-16) — a page's `<input type="file">` opens the
  native `NSOpenPanel` through the UI delegate (`FileUploadPanel` in
  ChordEngine; multiple selection and `webkitdirectory` folder mode map from
  `WKOpenPanelParameters`). Without `runOpenPanelWith` macOS WebKit behaves as
  Cancel, so uploads on LocalSend, Instagram web and similar sites silently did
  nothing.
- **Localization** (gn0.7, 2026-11-12; non-spec: user-requested) — UI strings
  live in `ChordApp/Localizable.xcstrings` (English, Indonesian);
  `scripts/l10n.py check` gates them in prepush.
- **First-run welcome** (gn0.6, 2026-11-12; non-spec: user-requested) — one
  sheet, once, on an empty profile: default browser, where the imports are,
  edit the first Space. `WelcomePolicy`, `WelcomeSheet`.
- **Sidebar follows the text size** (gn0.10, 2026-11-12) — `ChromeMetrics`
  scales the sidebar, address field and command bar from `dynamicTypeSize`.
- **VoiceOver actions on tab rows** (gn0.9, 2026-11-12) — Close, Mute and
  Cancel Sleep Timer as named accessibility actions; the close button stays
  hover-only.
- **Error page and link destinations** (2026-11-10; non-spec: user-requested) —
  a load that fails before the site shows anything gets a page from a private
  `chord-error://` scheme (`ErrorPage`) while the app still reports the pane at
  the failed address; no certificate bypass. Pointing at a link shows its
  destination in the pane (`LinkHoverMonitor`, in the every-frame bundle, no
  SPI). See the CHECKPOINT section of the same date.

**Media note (not a feature — a platform limit worth writing down).** AV1 is
software-only in a general `WKWebView`: macOS reserves the hardware decode path
for Safari, so `mediaCapabilities.decodingInfo().powerEfficient` reports false for
AV1 and sites serve VP9 or a lower ladder. Not fixable in app code, and not the
User-Agent. The DEBUG overlay reports per-codec `hw`/`sw`/`no` so it can be
re-checked on a future macOS. Separately, `managedMediaSourceEnabled` is set on
the configuration's `preferences` **by KVC string key** — it has no typed
accessor in any SDK header, so it is the one place the project reaches for
something §11 says not to reach for. Flagged rather than buried: KVC against a
key WebKit later removes raises `NSUnknownKeyException` at configuration time,
which would be a launch-shaped crash, and no test covers it (`swift test` never
builds this configuration). If WebKit drops the key, this line is the suspect.

---

## 5. UI / Visual Direction

Match Arc's *interaction model and timings* exactly. Use our own visual identity
for assets.

- Web content sits in an inset card with rounded corners and a soft shadow on the
  Space-tinted background.
  **Known trap:** `layer.cornerRadius` + `masksToBounds` directly on a
  `WKWebView` causes artifacts and can drop the compositor fast path. Use a
  container `NSView` for clipping and draw the shadow on a sibling layer.
- **Frosted-glass chrome.** The sidebar (docked and floating) and the border
  frame around the card use `.ultraThinMaterial` over the Space-gradient tint.
  The window is non-opaque (`isOpaque = false`, clear background) so the material
  blurs the desktop behind it rather than a flat fill; the web content card stays
  opaque so pages are unaffected.
- Icons: SF Symbols only. Type: system font. Do not extract or reuse any Arc
  asset.
- Animations: SwiftUI springs. Expose all durations and spring parameters as
  named constants in one `Motion.swift` file so they can be tuned in one place.
- Respect Reduce Motion and Increase Contrast accessibility settings.

---

## 6. Performance and Memory

Efficiency is a primary goal, not a cleanup pass. The entire reason we are on
WebKit rather than a Chromium fork is that the engine is already the most
battery- and memory-efficient option on macOS. It is easy to squander that in the
app layer, so treat the budgets below as acceptance criteria, not aspirations.

### 6.1 Budgets

Measured on Apple Silicon, with 20 tabs across 3 Spaces, 5 of them live:

| Metric | Target | Hard ceiling |
|---|---|---|
| App process RSS (excl. content processes) | < 150 MB | 250 MB |
| Total footprint, 5 live tabs | < 1.2 GB | 1.8 GB |
| Idle CPU, window visible, no animation | < 0.5% | 1% |
| Idle CPU, window occluded | ~0% | 0.2% |
| Cold launch to first interactive frame (read at the first page's first commit, less that page's network wait; Chord's own work, to first-load-start, holds the 400 ms aim — docs/perf/BUDGETS.md) | < 400 ms | 800 ms |
| Space switch to first painted frame | < 100 ms | 200 ms |
| Command bar open to input-ready | < 50 ms | 100 ms |
| Sidebar scroll / drag | 120 fps (ProMotion) | no dropped frames at 60 |

If a milestone lands over its ceiling, fixing it is part of that milestone — not
deferred to M6.

### 6.2 Web view lifecycle (the dominant cost)

Everything else is noise next to this. Each live `WKWebView` costs a content
process, a networking allocation, and GPU-backed layers.

- Cap live web views at 12. Evict LRU beyond that: capture `interactionState`,
  tear down the view, keep the model. Reviving restores from state — no reload.
- Evict aggressively on memory pressure. Subscribe to
  `DispatchSource.makeMemoryPressureSource` and drop to 3 live views on
  `.critical`, 6 on `.warning`.
- Never instantiate a `WKWebView` for a tab that has not been viewed. Restored
  sessions must be lazy: show title and favicon from the model, create the view
  on first activation.
- Suspend background tabs. Set `isMuted` where applicable, and rely on WebKit's
  own throttling for occluded views — but verify it is actually engaging rather
  than assuming.
- ~~Share one `WKProcessPool` per Space.~~ Obsolete: Apple deprecated
  `WKProcessPool` in macOS 12 and it "no longer has any effect". Process sharing
  follows the data store now. See ADR 004.
- Reuse a single `WKWebViewConfiguration` template; copying is cheaper than
  rebuilding, and rebuilding recompiles content rule lists.

### 6.3 Window occlusion

When the window is not visible, the app should approach zero CPU. Observe
`NSWindow.occlusionState` and, on becoming occluded: pause all timers, stop the
ephemeral sweep until visible, halt favicon fetching, and cancel any in-flight
animation drivers. This is the difference between a browser that costs you an
hour of battery and one that costs you nothing while minimized.

### 6.4 SwiftUI discipline

SwiftUI is the most likely source of accidental CPU burn in this project.

- Sidebar rows must be cheap and stable. Give every row a stable identity; never
  recompute favicons, colors, or formatted strings in `body`.
- Scope observation narrowly. A tab-title change must not invalidate the Space
  switcher or the web content view. Use fine-grained `@Observable` models rather
  than one god-object the whole tree observes.
- No timers driving `body`. The ephemeral sweep updates the model; the model
  triggers a diff. Do not poll.
- Prefer `LazyVStack` in a `ScrollView` over eager stacks for tab lists.
- Verify with Instruments' SwiftUI template that view-body counts stay flat while
  idle. A browser that redraws its sidebar 60 times a second while nothing
  happens is the failure mode to watch for.

### 6.5 Storage and I/O

- Persist tab state debounced (~2 s) and coalesced. Do not write on every
  navigation or scroll.
- `interactionState` blobs are large. Store them out-of-line, load on demand, and
  cap retention for archived tabs.
- Favicons: cache to disk keyed by origin, downsample to display size before
  storing, never hold full-size images in memory.
- History writes go through a serial background queue. Never block the main
  thread on SQLite.

### 6.6 Extensions and content blocking

- `WKContentRuleList` compilation is expensive (seconds, hundreds of MB
  transiently). Compile off the main thread, at first launch and on the weekly
  refresh only. Cache the compiled list. Never compile on window open.
- Each extension with a background service worker costs a process. Surface
  per-extension memory in the extensions UI so bad actors are identifiable.
- Prefer the native content rule list over a blocking extension wherever it
  suffices — it is dramatically cheaper than uBlock's runtime cost.

### 6.7 Measurement

- Add a debug overlay (`Cmd+Ctrl+P`) showing live web view count, total footprint,
  and main-thread frame time. Ship it disabled in release.
- Every milestone's smoke checklist includes a 30-minute soak: 20 tabs, 3 Spaces,
  repeated Space switching. Record footprint at start and end. Growth over the
  soak indicates a leak — investigate before moving on.
- Profile with Instruments (Allocations, Leaks, SwiftUI, Energy Log) at the end
  of M1, M3, and M7. Attach findings to the milestone review.
- Retain-cycle discipline: `WKWebView` delegates and `WKScriptMessageHandler` are
  classic leak sources. Use `weak` delegate references and
  `removeScriptMessageHandler` on teardown. Assert deallocation in tests.

---

## 7. Maintainability and Upgrade Path

This is a tool you intend to still be using in five years, maintained by one
person part-time. Optimize for the version of you that returns after six months
away.

### 7.1 Isolating WebKit

WebKit is the fastest-moving dependency and the one Apple changes without asking.
The **engine layer is the WebKit boundary**: `ChordEngine` and — from M7 —
`ChordExtensions` are the only packages that import it (amended by ADR 011,
which adds the extension host as a second WebKit importer rather than folding it
into `ChordEngine`). Inside those packages, framework types must not leak
through the public interface — no `WKWebView`, `WKNavigationDelegate`, or
`WKWebExtensionContext` in any signature `ChordUI` or `ChordCore` can see.
Wrap them. The two engine-layer packages may share `WK*` types with each other
(the extension controller reaches the engine as an opaque
`ExtensionControllerHandle`); nothing WebKit-shaped crosses into Store or UI.

Concretely: when `WKWebExtension` gains APIs in a future macOS, or a delegate
method is deprecated, the change should touch one package and no view code. If
you find yourself editing SwiftUI files to accommodate a WebKit change, the
isolation has already broken — fix it there rather than proceeding.

### 7.2 Persistence and migrations

Schema changes are the most common way a personal tool eats its own data.

- Version the schema from day one, at v1, even though nothing has changed yet.
  Retrofitting versioning after the fact is the painful path.
- Migrations are sequential, forward-only, and each is a separate named function
  with a test that runs it against a fixture database from the prior version.
  Keep those fixtures in the repo permanently.
- Back up the database file before running any migration; keep the last three.
- Model types in `ChordCore` are the in-memory shape. Persistence uses its own
  row types and maps between them. Do not persist `Codable` app models directly —
  the day you rename a field, every existing profile breaks.
- Never delete user data as part of a migration. Orphan it and log.

### 7.3 macOS version policy

Floor is 15.4 and stays there until a specific API justifies raising it. When
adopting anything newer, gate it behind a named capability check in one file
(`Capabilities.swift`) rather than scattering `if #available` through the
codebase. When the floor eventually rises, deleting the old branches should be a
grep for one symbol.

### 7.4 Feature flags

Everything behind a flag in a single `FeatureFlags` struct, defaulting off for
in-progress work. This is what lets you keep the browser usable while a
half-built split view sits on `main`. Flags for shipped features get deleted —
do not accumulate a graveyard.

### 7.5 Decision records

Keep `docs/adr/NNN-title.md`, one short file per non-obvious decision: why
`WKWebExtension` over a custom WebExtensions implementation, why per-Space data
stores, why the live-view cap is 12. Three paragraphs each. The value is entirely
for future-you asking "why is this weird?" — without them you will re-litigate
the same choices and sometimes reverse them wrongly.

Update the ADR when a decision changes. Never delete one; supersede it.

### 7.6 Code health

- Keep `BROWSER_SPEC.md` current. When behavior diverges from this document,
  update the document in the same commit. A stale spec is worse than none,
  because Claude Code will follow it.
- No file over ~400 lines. When a view or coordinator grows past that, it is
  doing two jobs.
- Public API of each package gets doc comments. Internals get comments only where
  the *why* is non-obvious — WebKit workarounds especially, with a link to the
  radar or forum post that explains the behavior.
- Dependencies pinned to exact versions. Review updates deliberately; a personal
  browser has no reason to float.
- CI (even just a local pre-push script): build all packages, run all tests, fail
  on warnings. Warnings-as-errors from day one, before there are any.

---

## 8. Milestones

Implement strictly in order. Stop after each and wait for review.

**Every milestone is gated on Section 6's budgets.** A milestone is not complete
until the 30-minute soak passes and footprint sits under the ceiling. Do not
carry performance debt forward — in a browser it compounds badly, and by M6 the
cause is unfindable.

**M1 — Browse.** One window, sidebar with a flat tab list, `WKWebView` per tab,
navigation, new/close tab, favicon + title. Persistence layer chosen and wired.
Process-termination recovery in place.
*Done when:* I can browse for an hour without touching another browser.

**M2 — Spaces.** Space model, per-Space `WKWebsiteDataStore`, switcher UI,
gradient theming, `Cmd+1...9`. Swipe gesture deferred to M6.
*Done when:* two Google accounts stay logged in simultaneously in two Spaces.

**M3 — Command bar + ephemeral tabs.** Cmd+T panel, fuzzy ranking, sweep timer,
archive.
*Done when:* this is my daily driver.

**M4 — Session restore + downloads.** `interactionState` persistence, full
restore on launch, `WKDownload` handling with progress UI.
*Done when:* force-quit and relaunch restores everything.

**M5 — Split view + Little Chord.** Multi-pane tabs, URL handler, floating panel.

**M6 — Polish.** Swipe-driven Space switching, cross-section drag-and-drop,
animation tuning pass, find-in-page, print, PDF viewing.

**M7 — Extensions.** `WKWebExtension` host, `.crx` unpack helper, popover
surfacing. Last on purpose — a bad extension week must not stall the project.

---

## 9. Known Hard Parts

Flag these early rather than discovering them late:

1. Rounded corners on `WKWebView` (see 5).
2. Continuous swipe gesture — raw scroll-phase, not a gesture recognizer (4.2).
3. Cross-section drag-and-drop with animated gap-opening.
4. Content process termination and reload-on-crash.
5. Keychain/autofill behaves inconsistently in `WKWebView` versus Safari. Do not
   attempt to force parity; document what works.
6. ~~2% of sites are Chrome-only tested. Add a per-domain user-agent override map
   rather than a global spoof.~~ **Done (2026-08-01)** — `UserAgentRules`, applied
   per navigation in `NavigationCoordinator`. The global setting stays for the
   blunt case; the map is what §9.6 actually asked for.

---

## 10. Testing

- Unit tests for: fuzzy ranking, ephemeral sweep eligibility, split-view fraction
  math, model codable round-trips.
- Integration test: create Space → set a cookie → switch Space → assert cookie
  absent. Done twice: at the data-store level, and end-to-end through a real
  page (`ChordE2ETests`).
- End-to-end suite: real `WKWebView`, real SQLite, real HTTP from a localhost
  test server. No fakes. This is the layer that catches wiring mistakes unit
  tests cannot see — it found the duplicate script-handler crash in ADR 008.
- Manual smoke checklist per milestone, kept in `SMOKE.md` and updated as
  features land.
- No UI snapshot tests. They will be worthless while the visual layer churns.

---

## 11. Working Agreements

- **Never invent WebKit API.** If unsure whether a symbol, initializer, or
  delegate method exists, or what its exact signature is, stop and ask. Do not
  produce plausible-looking WebKit code that does not compile. This is the single
  most important rule in this document.
- Keep the project compiling at every commit.
- ~~One milestone per branch.~~ Superseded after M4: a single `main` with linear
  history, one commit per milestone. The per-milestone branches were never
  reviewed separately or merged — they were just older pointers on one line, and
  keeping them implied a review flow that does not exist for a solo project.
  Small, reviewable commits with real messages still stand.
- No TODO stubs that silently return empty values. If something is unimplemented,
  `fatalError("unimplemented: <what>")` so it is loud.
- Do not add features, settings, or abstractions that are not in the current
  milestone's scope. Ask first.
- When a spec item turns out to be wrong or infeasible, say so and propose an
  alternative — do not silently substitute.
- Prefer boring, explicit code. This is a long-lived personal tool, not a demo.
- Performance is a correctness property here, not a polish item. If an approach
  is simpler but allocates a web view eagerly, holds strong delegate references,
  or drives SwiftUI from a timer, reject it and say why. Flag any design choice
  you expect to cost memory or main-thread time when you propose it — before
  writing it, not after.

---

## 12. Open Decisions

Raise these when the relevant milestone starts; do not decide unilaterally.

- ~~GRDB vs Core Data (M1).~~ Resolved: GRDB (ADR 001).
- ~~Whether history is full-text searchable or title/URL only (M3).~~ Resolved:
  title and URL only (ADR 007).
- ~~Archive retention policy for swept ephemeral tabs (M3).~~ Resolved: last
  100, no time limit, blobs dropped on archive.
- ~~Whether extension contexts are per-Space or global (M7).~~ Resolved:
  per-Space, one `WKWebExtensionController` per Space (ADR 011).
- ~~Whether content blocking rides M7 or is its own milestone.~~ Resolved: its
  own later milestone; shipped.
- ~~How per-Space extension enablement is stored.~~ Resolved: a SQLite table
  (`v4_extension_enablement`) — it is behaviour-affecting user state, so it earns
  §7.2's discipline.
- ~~Whether camera/mic/notification permission is global or per-Space.~~
  Resolved: per (Space, origin), asked once and remembered (ADR 014).
- ~~Whether web geolocation rides the native permission hook or a shim.~~
  Resolved (2026-08-22): a `navigator.geolocation` shim + the host's
  `CLLocationManager`. macOS WKWebView has no CoreLocation provider (WebKit's is
  iOS-only), so the `requestGeolocationPermissionFor` delegate — public API only
  since Feb 2026, absent from this SDK's headers — never fires on macOS (verified
  in the field: no delegate call, no TCC prompt). The shim answers from the host
  and reuses the per-origin site-permission path.

- ~~Per-domain User-Agent overrides (§9.6).~~ Resolved: shipped 2026-08-01,
  Settings → General → Per-Site Rules. A rule covers a domain and its
  subdomains, the most specific wins, and a per-domain "Default" turns a global
  spoof back off for that one site.

Still open, and **not to be started without asking** (§11): a per-site
content-blocking whitelist / runtime disable toggle.
