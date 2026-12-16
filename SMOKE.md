# Manual smoke checklist

Run before calling a milestone done. Add to it as features land; never delete a
check that still applies.

## Build gate

```bash
./scripts/prepush.sh
```

Builds all packages, runs all tests, and builds the app — warnings as errors.
Baseline: **638 tests in 95 suites** (2026-08-22), schema **v14**.

A reminder that decides what belongs on this page at all: `swift test` runs
**unsandboxed**, so anything gated by an entitlement or an OS permission —
downloads, print, camera, microphone, location, notifications, data-store
isolation — can only be proved here, by hand, against the real app. Debug and
Release share the same entitlements and Hardened Runtime, so a Debug build can
reproduce device bugs; a production build is still the honest check for
distribution.

## M1 — Browse

### Navigation

- [ ] App launches to a single window with a sidebar and one tab
- [ ] Typing a full URL (`https://example.com`) navigates
- [ ] Typing a bare host (`example.com`) navigates over https
- [ ] Typing multiple words runs a search
- [ ] Back / forward enable and disable correctly, and work
- [x] Reload works; the button becomes Stop mid-load (cancel still unchecked)
- [x] Progress bar appears during load (disappearance on completion unchecked)

### Tabs

- [ ] `Cmd+T` opens a new tab and selects it
- [ ] `Cmd+W` closes the current tab and returns to the previously active tab
      (open a tab from a page, close it, and you land back on the page you were
      on — Chrome/Firefox/Arc behaviour, 2026-08-26)
- [ ] Closing favourite/Pinned tabs walks back through the previously active
      ones, and closing the last live one leaves the window **blank with the
      command bar focused** — no new tab, no dead tile (Arc behaviour,
      2026-09-08; the tiles stay in the sidebar)
- [x] Closing a favourite that is playing audio (YouTube Music) after visiting
      another tab stops it for good — the song does not restart with no tab
      on screen (hcf, 2026-11-03)
- [x] Close that playing favourite, then open another tab (`Cmd+T`) or switch
      Space: the song does **not** restart — the closed favourite is not
      revived by the new tab's render (hcf recurrence, 2026-11-18; verified
      in the Debug build)
- [ ] Quit (`Cmd+Q`) with that blank window, relaunch: it comes back **still
      blank with the command bar offered**, not reviving a tab (Arc behaviour,
      2026-09-17)
- [ ] Switch Space from that blank window: a Space that was **left blank** comes
      back **blank with the bar offered**, while a Space holding a tab comes back
      to **that tab** (not blanked, not reloaded)
- [ ] Open YouTube Music in Space 1, visit a blank Space 2, return to Space 1:
      the music tab is **still there** (not blank, no reload) — blank is per
      Space, never leaked from the Space you came from (2026-09-17)
- [ ] Blank **both** Spaces, open a tab in one, then switch to the other: it is
      **still blank** — one Space's tab never revives another
- [ ] Blank a Space, switch to another, **quit and relaunch**: switching back to
      the blanked Space is still blank (blank Spaces persist per window, 2026-09-17)
- [ ] A blank Space's command bar is **dismissed** when you switch to a Space
      that shows a tab — it does not linger over the page
- [ ] Relaunch and close the restored loose tab (nothing visited before it):
      the window goes **blank with the command bar offered** — no neighbour is
      picked and no fresh tab opens; closing the last loose tab does the same
      (2026-11-02)
- [ ] Clicking a sidebar row switches tabs; the web view does not reload
- [ ] Title updates in the sidebar as pages load
- [x] Favicon appears in the sidebar, falling back to a globe when absent
- [ ] `target="_blank"` links open a new tab rather than being swallowed
- [ ] A `window.open()` popup opens a tab, and the page that opened it still has
      its `window.open()` reference (`window.myWin !== null`)
- [ ] A login popup closes its own tab: sign in with **Google on shopee.co.id** —
      the popup tab closes after the flow, and the Shopee tab finishes the login
      (regression for ADR 018; `window.close()` must reach `webViewDidClose`)
- [ ] **Collapsed-sidebar loading bar**: `Cmd+S` to collapse the sidebar, load a
      slow page — a thin progress bar runs along the top edge of the web card
      (and only there, not also in the revealed sidebar); revealing the sidebar
      hands the indicator back to the sidebar's own bar
- [ ] **Edge-to-edge fullscreen**: with the sidebar collapsed, press the green
      button (or `Ctrl+Cmd+F`) — the Space-tinted border and the card's rounded
      corners disappear and the page reaches the screen edges; move the pointer
      to the left edge to reveal the sidebar and the border comes back; leaving
      fullscreen restores it too

### Ctrl+Tab MRU switcher (2026-08-23)

- [ ] A quick `Ctrl+Tab` (press and release fast) toggles to the tab you were
      just on **with no switcher overlay**; `Ctrl+Shift+Tab` jumps to the least
      recently used
- [ ] Holding `Ctrl` past ~250 ms shows a **horizontal row of cards centered on
      the window** (opened tabs, most recent first, current included and
      highlighted); `Tab`/`Shift+Tab` step it, the highlighted card scales up
      and the row scrolls to keep it centered
- [ ] The switcher lists only tabs **opened this session** — with 30 restored
      tabs and 3 opened, the row shows 3 cards, not 30
- [ ] Releasing `Ctrl` commits the highlighted tab; a bare `Ctrl` hold (no Tab)
      selects nothing
- [ ] A card shows the page's **real thumbnail** when it was visited this
      session (captured on show) and a favicon-on-tint tile otherwise — never a
      blank white/black card
- [ ] After switching to a page (Ctrl+Tab or a sidebar click), the **spacebar
      plays/pauses YouTube / YouTube Music** without clicking into the page
- [ ] Ctrl+Tab still works while a web page has focus and after a quick
      Ctrl+Tab+Ctrl+Tab toggle sequence (key monitor, not menu, owns stepping)

### Developer mode, zoom, DRM diagnostics, toasts (2026-08-27)

- [ ] **Developer Mode** is off by default: no "Inspect Element" in a page's
      right-click menu, and `Cmd+Opt+I`/`Cmd+Opt+D` do nothing
- [ ] Turning **Developer Mode** on (Settings → General, or the Develop menu
      toggle) adds "Inspect Element" to right-click menus on the next load
- [ ] **Show Web Inspector** (`Cmd+Opt+I`, Develop menu) opens the detached
      inspector to the active page; **Inspect Element** on a node opens it to
      that node (private window works too)
- [ ] **Page zoom**: `Cmd+=` / `Cmd+-` / `Cmd+0` zoom in/out/reset full-page at
      the layout level (not font size), and the View menu shows the percentage
      toast top-right; zoom persists across relaunch and applies to new tabs
- [ ] **DRM Diagnostics** (`Cmd+Opt+D`) lists the Netflix profiles (HEVC 4K HDR,
      Dolby Vision, AC-3, E-AC-3, AAC) as supported/`hw`/`sw`, the HDCP chain,
      and any media error raised on the current page
- [ ] Opening the DRM panel twice (or switching tabs) doesn't stall — codec/HDCP
      results come from cache after the first probe
- [ ] **Action toasts** appear top-right for zoom, copy URL (`Cmd+Shift+C`),
      close/reload, and new tab/window; "Opened in new tab" is tappable and
      switches to that tab
- [ ] Toast capsule matches the window's Space-tinted border, and the icon/text
      stays readable on both a light and a dark Space — including a mid-tone
      Space and a light/dark appearance flip (contrast is computed from the
      painted capsule, 2026-09-17)
- [ ] The same holds for the **selected sidebar row**, a **selected favourite
      tile's** fallback icon, and the **picked command-bar row**: readable on
      every Space, light or dark

### Picture-in-Picture (2026-09-10)

- [ ] On a playing YouTube video, **View ▸ Enter Picture in Picture** (`Cmd+Ctrl+P`)
      floats the video into a native macOS PiP window; the toast says
      "Picture in Picture"
- [ ] The View menu item flips to **Exit Picture in Picture** (icon `pip.exit`)
      while floating; pressing `Cmd+Ctrl+P` again exits and the video returns to
      the page
- [ ] Closing the PiP window with its own close button also flips the menu item
      back to "Enter" (watcher keeps the label honest)
- [ ] **Enter** on a page with no video shows "No video on this page" and does
      nothing else
- [ ] PiP works in a private window and in split-view panes
- [ ] Exiting the tab / switching Space while floating dismisses the PiP window
- [ ] There is exactly **one "View" menu** (no duplicate), containing Zoom, Actual
      Size, and the PiP toggle alongside Enter Full Screen

### Offline Space Impact (2026-10-08)

- [ ] Turn Wi-Fi off, open a tab, and navigate to any site: the pane shows the
      **No internet** page with the shooter (not a blank page)
- [ ] `↑↓←→`/WASD fly, `Space` fires, `X` fires the selected special (missile /
      laser / wall); `P` pauses; score and lives update; crashing costs a life
- [ ] Picking up a green **G** upgrade raises the gun (HUD `GUN n/8`): single →
      double → triple → quad → quint → rapid → **piercing** fan → full pierce;
      taking a hit drops it one step
- [ ] Pickups for lives (♥), special refills (M/L/W), and gun upgrades (G) all
      work
- [ ] Clear a wave's enemies and a **boss** appears with a health bar; beating it
      shows the next **WAVE n · TIER** banner
- [ ] Difficulty rises with progression — the HUD tier moves **EASY → NORMAL →
      HARD → EXPERT → ULTRA** and keeps going; the game never ends on its own
      (only Game Over does)
- [ ] Turn Wi-Fi back on and press the page's **Try again** button — the tab
      reloads the site you were trying to reach; `⌘R` does the same
- [ ] Typing `chord-offline://no-internet` in the command bar opens the game
      directly
- [ ] The offline page does **not** show up in History (`Cmd+Y`)

### File uploads (2026-12-16)

- [ ] A page's **Choose File** opens the Mac's open panel as a sheet on the
      window; picking a file attaches it (LocalSend / Instagram web image
      upload)
- [ ] A multiple-file input accepts several files
- [ ] A directory input (`webkitdirectory`) opens a folder chooser

### Persistence

- [ ] Quit and relaunch: tabs come back with titles and favicons
- [ ] After relaunch, no tab has loaded until it is clicked (check the debug
      overlay: live web views should be 1, not the tab count)
- [ ] Deleting the database file relaunches cleanly into one fresh tab
- [ ] Corrupting a row (e.g. blank a `pane.url`) drops that tab only, and the
      app still launches

### Crash recovery

- [ ] Kill a content process (`pkill -f "com.apple.WebKit.WebContent"` with the
      app in front): the page reloads itself and the app stays responsive
- [ ] Repeat while a second tab is open: the other tab is unaffected

### Performance (6.1 gate)

- [x] Cold launch to first interactive frame < 400 ms
- [x] Idle CPU with the window visible and nothing loading < 0.5%
- [x] Idle CPU with the window minimised ~0%
- [x] App RSS with 20 tabs / 5 live < 150 MB
- [ ] Sidebar scroll stays at display refresh with 20 tabs — still unmeasured,
      but screen recording **is** granted now, so frame capture is worth trying
      before calling it impossible.

Full §6.1 results are in the table below; they cover M1–M3 together, since the
gate had never been run for any of them.

## §6.1 budgets — measured 2026-07-23

Conditions: Apple Silicon, Debug build, 3 Spaces, 22 tabs, 12 live web views
(more than the 5 the budget assumes, so the footprint rows are measured under
heavier load than required).

| Metric                | Target   | Ceiling        | Measured       |      |
| --------------------- | -------- | -------------- | -------------- | ---- |
| App process footprint | < 150 MB | 250 MB         | **59–72 MB**   | pass |
| Total footprint       | < 1.2 GB | 1.8 GB         | **654–775 MB** | pass |
| Idle CPU, visible     | < 0.5%   | 1%             | **0.36%** app  | pass |
| Idle CPU, occluded    | ~0%      | 0.2%           | **0.01%** app  | pass |
| Cold launch           | < 400 ms | 800 ms         | **< 308 ms**   | pass |
| Space switch          | < 100 ms | 200 ms         | **< 1 ms**     | pass |
| Command bar open      | < 50 ms  | 100 ms         | **6–27 ms**    | pass |
| Sidebar scroll        | 120 fps  | no drops at 60 | not measurable | —    |

Read the CPU rows as the **app process alone**, consistent with the footprint
row that says "excl. content processes". Whole-tree idle CPU (app + WebContent +
GPU + Networking) was 1.17% visible and 0.11% occluded; the difference is live
pages animating, which is not an app-layer cost.

Caveats worth keeping honest:

- Cold launch is an upper bound. It is `open` → accessibility reports a window,
  and each accessibility probe alone costs ~144 ms, so the real number is well
  under 308 ms. In-app work is far smaller: the `launch` signpost (environment
  construction) is 4–6 ms and `restore` (22 tabs) is 55 ms.
- Space switch and command bar are **signpost intervals bounding app-side work**,
  not the compositor putting a frame on the display. A true first-painted-frame
  number needs the Instruments pass §6.7 asks for at M1/M3/M7, still not done.
- The first command bar open is 27 ms because the panel is built lazily; every
  open after is 6–10 ms.

### 30-minute soak — M6, measured 2026-07-24

Re-run for M6 (`scripts/soak.sh seed` then `run`), the fixture restored to
3 Spaces / 21 tabs / 36 panes (one 4-pane split per Space), driven with
Cmd+1…3 Space switches every 4 s for 30 minutes. M6 adds a permanent scroll
event monitor (swipe switching), a live-only sidebar drop layer, and a find
bar holding a cancellable task — none had been measured over a soak.

|                              | Start (settled, min 5) | End (min 30) |                   |
| ---------------------------- | ---------------------- | ------------ | ----------------- |
| App process footprint        | 50 MB                  | **43 MB**    | no growth — fell  |
| Total (app + WebKit helpers) | 426 MB                 | **410 MB**   | flat-to-declining |

No leak: the app process is flat at 40–50 MB across the run and 43 MB at the
end, and the total settles to ~410–418 MB from minute 5 and stays there. Both
clear the §6.1 budgets by a wide margin (app ≪ 150 MB, total ≪ 1.2 GB). The
early total spike to ~483 MB is web views coming alive on the first Space
switches; WebKit's own eviction then brings it down and holds it. Samples in
`/tmp/soak-060923.tsv` at the time of the run. Idle CPU and the Instruments
pass were not re-run for M6 — the M1 numbers above stand and the app layer did
not change shape.

### 30-minute soak — M7 (extensions), measured 2026-07-24

The §8/§6.6 gate for M7: a soak **with extensions across 3 Spaces**. Fixture is
3 Spaces / 21 tabs / 32 panes (one 4-pane split per Space) seeded with
**mainstream SPAs** — Google, YouTube, X, Instagram, Reddit, Wikipedia, GitHub,
Amazon (`SOAK_URLS=… scripts/soak.sh seed`, a new override) — far heavier than
the curated list. One extension (`soakext`: content script + background service
worker + `<all_urls>` host access) was enabled **in all three Spaces** via
pre-seeded `extensionEnablement` + `grantedPermission` rows, so it loaded on
launch through `restoreEnabled` and ran a per-Space worker (§6.6). Content-script
injection was confirmed on the live pages ("SOAK EXT ACTIVE" banner). Driven with
Cmd+1…3 Space switches every 4 s for 30 minutes.

|                              | Start (min 0) | Settled (min ~9) | End (min 30) |                 |
| ---------------------------- | ------------- | ---------------- | ------------ | --------------- |
| App process footprint        | 55 MB         | 64 MB            | **64 MB**    | flat, no growth |
| Total (app + WebKit helpers) | 317 MB        | ~470 MB          | **485 MB**   | flat            |

| §6.1 budget              | measured   | target   | ceiling |                |
| ------------------------ | ---------- | -------- | ------- | -------------- |
| App process RSS          | **64 MB**  | < 150 MB | 250 MB  | pass (wide)    |
| Total footprint          | **485 MB** | < 1.2 GB | 1.8 GB  | pass (wide)    |
| Idle CPU, window visible | **0.63%**  | < 0.5%   | 1%      | under ceiling¹ |

**No leak.** The app process rises 55→64 MB in the first ~9 minutes (warm-up as
per-Space workers and initial pages load) and is then **flat at 64 MB** for the
remaining 20+ minutes. Total peaks ~747 MB during the first Space-switch wave
(every mainstream SPA coming alive at once), then WebKit's eviction (§6.2) brings
it down and **holds it at ~470–485 MB** — a +15 MB drift over the last 20 minutes,
within noise. Process inventory at the end: 1 app + 5 WebKit helpers (1
networking, 3 WebContent, 1 GPU) — the three per-Space extension workers did
**not** balloon the process count; WebKit consolidates them.

That mainstream SPAs + three extension workers still settle to **485 MB total and
64 MB app** — a third of the 1.2 GB budget and under half the 150 MB app target —
is the headline: the extension subsystem adds no measurable app-process cost, and
per-Space isolation does not multiply footprint the way a naive design would.

¹ Idle CPU was measured on the app process after the run, with the mainstream
SPAs still live. The **0.5% target is a "no animation" baseline**; YouTube,
Reddit, et al. run background timers/compositor updates continuously, so a truly
idle reading is not available with this fixture. 0.63% is comfortably under the
1% ceiling; the cheap-site M6 soak (near-flat CPU) is the no-animation reference.
Samples in `/tmp/soak-220853.tsv` at the time of the run. Instruments
Allocations/Leaks (§6.7) still not run — carried debt, same as M1/M3/M6.

### Cosmetic `:has()` filtering, verified 2026-07-25

`:has()` element-hiding rules were previously dropped on the assumption WebKit
could not compile them. Verified end-to-end that it can:

- **Compile:** `WKContentRuleListStore.default().compileContentRuleList` accepts
  `css-display-none` with selector `div.wrap:has(> a.ad)` (throwaway probe).
- **Runtime hide:** attaching that list to a live `WKWebView` and loading a page
  with `<div class=wrap><a class=ad>` gave `getComputedStyle(.wrap).display ==
  "none"` while a control `.wrap2` stayed `"block"`.
- **Impact:** recovers ~595 container-hiding rules from EasyList alone (more from
  EasyPrivacy / regional lists) that were dropped before.
- **Still dropped:** proprietary procedural cosmetics (`:upward`, `:xpath`,
  `:-abp-`, `:has-text`, `:matches-css`) and any selector mixing `:has()` with
  them — see `ContentBlockConverterTests`.

- [x] A `##…:has(…)` rule is kept and hides the matching container
- [x] A `##…:upward(…)` / `:xpath(…)` rule is dropped, not mis-parsed as a URL

### 30-minute soak — content blocking (C4), measured 2026-07-25

The §8/§4.8 gate for the content-blocking milestone: a soak with **blocking on**.
Same mainstream-SPA fixture as the M7 soak (3 Spaces / 21 tabs / 32 panes over
Google/YouTube/X/Instagram/Reddit/Wikipedia/GitHub/Amazon), with
`FeatureFlags.contentBlockingEnabled` on via a temporary `AppDelegate` scaffold
(reverted). On launch the seed compiles instantly and the weekly refresh fetches
the full EasyList + EasyPrivacy and compiles each list whole off-main (EasyList
~78k rules, EasyPrivacy ~56k; a single `WKContentRuleList` per source — see
CHECKPOINT 2026-09-10 for why chunking was removed). 30 minutes of
Cmd+1…3 Space switches.

|                              | Start (min 0) | Settled (min ~10) | End (min 30) |                 |
| ---------------------------- | ------------- | ----------------- | ------------ | --------------- |
| App process footprint        | 32 MB         | 60 MB             | **58 MB**    | flat, no growth |
| Total (app + WebKit helpers) | 297 MB        | ~465 MB           | **464 MB**   | flat            |

| §6.1 budget              | measured     | target   | ceiling |                |
| ------------------------ | ------------ | -------- | ------- | -------------- |
| App process RSS          | **58–60 MB** | < 150 MB | 250 MB  | pass (wide)    |
| Total footprint          | **464 MB**   | < 1.2 GB | 1.8 GB  | pass (wide)    |
| Idle CPU, window visible | **0.56%**    | < 0.5%   | 1%      | under ceiling¹ |

**No leak, and content blocking adds no measurable steady-state cost.** The
numbers are within noise of the M7 soak (64 MB app / 485 MB total) — the compiled
rule list is a shared, immutable object, so attaching it to every view costs
almost nothing, and the compile is a one-time transient. **The compile spike is
transient and off-main:** the app process read ~103 MB _during_ the full-rule
compile at launch, then released to **32 MB** once done (well under budget), and
the window was interactive at t+3 s — the compile never blocked launch (§6.6).
(The ~103 MB spike was measured under the 2026-07-25 50k-chunk scheme; the
single-list-per-source scheme since 2026-09-10 compiles the same rules in one
pass per list.)

**Content blocking verified live (A/B, 2026-07-25):** with blocking **on**,
navigating to a blocked tracker (`googletagmanager.com/gtm.js`) was stopped
before the network (the page stayed on the previously loaded `example.com`);
with blocking **off** the identical navigation reached the server (Google's own
404). `example.com` loaded normally with blocking on, so ordinary browsing is
unaffected. This is the decisive proof the attached list is enforced at runtime.

¹ Same caveat as the M7 soak: measured with mainstream SPAs still live, whose
background timers keep the app just over the no-animation 0.5% target but under
the 1% ceiling. Content blocking is passive rule-matching in WebKit — it adds no
timers and no idle CPU. Samples in `/tmp/soak-052928.tsv`.

## Frosted-glass chrome, added 2026-07-25

The docked sidebar and the border frame use `.ultraThinMaterial` (same as the
collapsed sidebar); the window is non-opaque so the material blurs the desktop.

**Verified live 2026-07-25:** launched the app; the docked sidebar and the frame
around the web card render as frosted glass with the Space tint, the web page
stays opaque, and the extension buttons sit on the glass. Screenshot captured.

- [x] Docked sidebar is translucent frosted glass (not a flat fill)
- [x] The border frame around the web card is frosted too
- [x] The web content card stays opaque (no desktop bleed through the page)
- [ ] Collapsed/floating sidebar still frosts correctly (unchanged path)
- [ ] Space swipe still blends the tint under the glass
- [ ] No compositor/perf regression over a soak (re-run §6.1 if in doubt — the
      non-opaque window + behind-window blur is new GPU work for the chrome)

## Settings (clear browsing data + extensions), added 2026-07-25

User-requested non-spec features. Sheet opens with `Cmd+,` or app menu →
*Settings…*. It now has **three** sections, not two — **General** (search engine,
new-tab behaviour, User-Agent, archive window) came later; its UA checks are under
"User-Agent setting" below, and the per-site permission list that now sits at the
bottom of Privacy & Data is under "Site permissions".

**Verified live 2026-07-25:** launched the built app, `Cmd+,` opened the sheet;
the **Privacy & Data** section renders the four toggles (cache, cookies, local &
session storage, history), the **Clear Data** button, and the "cleared for every
Space… cannot be undone" copy. Screenshot captured. (The Extensions tab's own
screenshot was blocked by a macOS screen-recording permission dialog, which was
**not** actioned — it's a system prompt; the tab is the same `SettingsView` and
its service actions are unit-tested.)

### Find a setting (restored 2026-11-12, gn0.5; not walked yet)
- [ ] `Cmd+,` then `Cmd+F` puts the cursor in **Search settings**, and find-in-page
      does not open behind the sheet. Type `archive` → **Archive Inactive Tabs**
      ranks first; Return opens **General**, scrolls to that row and marks it
      for a moment.
- [ ] `mcp` opens **Agents**; `bookmark` opens **Bookmarks**; `routing` opens
      **Sites**; `suspend` lands on **Background Tabs**.
- [ ] `dark` shows the **Appearance** note tagged **Not a setting**; `qqq`
      names the query and **Clear Search** restores the panes.
- [ ] Esc clears the search first, and closes the sheet when the field is empty.
- [ ] The eight section tabs still fit without clipping, and every pane looks
      as it did (rows, dividers, spacing).

### Privacy & Data
- [x] `Cmd+,` opens the settings sheet
- [x] Privacy & Data shows cache / cookies / storage / history toggles
- [ ] Clearing **cache** frees disk without signing out (manual A/B)
- [ ] Clearing **cookies** signs you out of a logged-in site, in every Space
- [ ] Clearing **history** empties the command-bar history suggestions
- [x] Clear Data asks for confirmation before acting (irreversible)

### Extensions
- [x] **Add Extension…** opens a file picker; a `.crx`/`.xpi` installs and lists
      (verified live: AdBlock + Enhancer for YouTube, both MV3, listed)
- [x] The **Enabled** switch loads/unloads the extension in the active Space
- [x] **Enabling prompts for host access** (verified live 2026-07-25: enabling
      Enhancer for YouTube showed a sheet listing its real requested patterns —
      `*://www.youtube.com/*`, `/embed/`, `/shorts/`, `youtube-nocookie` — read
      from the loaded `WKWebExtension`; Allow granted + the tab reloaded)
- [ ] Enabling in Space A does not enable it in Space B (per-Space)
- [ ] The trash button uninstalls (gone from every Space + the library)
- [x] An enabled extension's toolbar button appears in the sidebar header
      (verified live 2026-10-27: uBlock Origin Lite, Bitwarden, Tampermonkey,
      1Password, Claude and Figma all had actions; uBlock and Tampermonkey
      popups rendered — see M9e matrix in CHECKPOINT)
- [x] **M9e:** a store CRX3 verifies as `.verified`, not `.unsupported`
      (verified live 2026-10-27 after the signing-payload fix; automated:
      `ExtensionSignatureVerifierTests`, `RealExtensionProbeTests`)
- [x] **M9e:** the manager shows a localized manifest name and version, not the
      32-letter id (verified live 2026-10-27; automated:
      `resolvesLocalisedManifestName`)
- [x] **M9f:** Bitwarden's popup renders its onboarding screen, not a spinner,
      after enabling it from the store; the log has no
      `No runtime.onConnect listeners found` (verified live 2026-10-27;
      automated: `ExtensionWorkerRecoveryTests`)
- [x] **M9f:** Bitwarden accepts a correct master password, and autofill works
      on Google's sign-in page (verified live 2026-10-27)
- [x] **M9f:** Bitwarden vault passkeys work: webauthn.io registers and then
      authenticates with a passkey Bitwarden keeps, its passkey prompt opening
      as a small window of its own (verified live 2026-10-29). System passkeys
      stay blocked on the `com.apple.developer.web-browser.public-key-credential`
      entitlement (`40q`).
- [x] **M9f:** Bitwarden's action popup opens at full height, not half
      (verified live 2026-10-29)
- [x] **M9f:** After removing and reinstalling Bitwarden its popup loads clean,
      not a spinner or a black page (verified live 2026-10-29; automated:
      `removeForgetsWhatItKeptInPersistentSpaces`)
- [x] **M9f:** Bitwarden's inline icon and menu appear on login fields once
      enabled in its Autofill settings (verified live 2026-10-29)
- [x] **M9f:** "Unlock with biometrics" shows Touch ID at once, not after
      ~5-10 s (verified live 2026-10-29; automated:
      `theShimsWordsAreTheBrowsersNotTheHosts`)
- [x] **M9f:** Bitwarden's popup logs no `levelOfControl` error (verified live
      2026-10-29; automated: `privacySettingsAnswerAsChromeSettings`)
- [x] A folded sidebar hides again after closing an extension popup
      (verified live 2026-10-29)
- [x] **M9d:** `chrome.identity.launchWebAuthFlow` opens a sign-in window from
      the Space's cookies and returns only the extension's
      `https://<id>.chromiumapp.org/…` redirect (automated:
      `ExtensionAuthWindowTests`; live provider flow still manual)
- [x] **M9d:** `chrome.windows.create` opens the requested URLs as tabs in the
      active Space and `chrome.tabs.move` reorders/relocates them (automated:
      `windowsCreateOpensTheRequestedTab`, `tabsMoveByPlaceReachesTheTabModel`,
      `extensionMoveTab`; live OAuth/2FA flow still manual)
- [x] **M9d:** a page listed in an extension’s `externally_connectable` gets
      `chrome.runtime` and can message it; unlisted ids fail Chrome-style
      (automated: `ExtensionExternalTests`; live claude.ai flow still manual)
- [x] **M9d:** extension action popups render in Chord’s own popover, not
      WebKit’s (verified live with uBlock Origin Lite; Bitwarden recheck
      pending)
- [x] **M9b:** `chrome.downloads.download` starts an HTTP(S) download and
      `downloads.open`/`show` act on it (automated: `ExtensionShimServiceTests`;
      a real extension download is manual)
- [x] **M9b:** `chrome.readingList` query/add/remove/update round-trip through
      `reading-list.json` (automated: `ExtensionShimServiceTests`)
- [x] **M9c:** a store update or same-version signature repair shows a toast,
      and old `.unsupported` sidecars are refreshed on launch
- [x] **M9c:** store page’s disabled Chrome button becomes **Add to Chord**;
      clicking it installs/enables the id read from the tab address
      (automated: `ChromeWebStoreRelayTests`; live click-through manual)
- [x] **M9d:** extension popups/panels allow `getDisplayMedia` and camera/mic;
      the Mac picks the screen (live check pending)
- [x] **M9d:** `desktopCapture.chooseDesktopMedia` + `getUserMedia` desktop
      constraints work from a worker or page; stream ids are one-use/60 s;
      `tabCapture` refuses (automated: `ExtensionCaptureTests`; live Loom /
      Awesome Screenshot still manual)
- [ ] **M9d (manual):** record with Loom and Awesome Screenshot in a throwaway
      `CFFIXED_USER_HOME`; the Mac's picker appears, the stream starts, and a
      second use of the same id fails
- [x] **M9b:** Settings › Bookmarks lists/adds/opens/deletes the same store as
      `chrome.bookmarks`
- [x] **M9b:** `sidePanel.setOptions`/`setPanelBehavior` persist across
      launches (`UserDefaults` per Chrome id)
- [x] **M9e:** prepush uses serial tests and accepts
      `CHORD_REAL_EXTENSIONS=1` for the real-store probe
- [x] **M9b:** `chrome.sidePanel.open` opens a docked column, not a tab;
      closing it releases the page (automated: `sidePanelOpenPrefersTheDockedPanel`;
      a real extension using `sidePanel.open` is still manual)
- [x] **M9b:** Store-answered APIs require their manifest permission
      (automated: `storeApiWithoutItsManifestPermissionIsRefused`)
- [ ] Enhancer for YouTube's on-page controls render after grant (last mile —
      mechanism verified, extension-specific UI not screenshot-confirmed)
- [ ] AdBlock actually blocks (WebKit's `declarativeNetRequest` is partial —
      expect limited blocking; not a full replacement for built-in blocking)
- [ ] **M8:** a bundle installed after 2026-10-26 runs from
      `Extensions/<slug>.prepared`, keeps `<slug>.zip` beside it, and its
      extension page's origin is `chrome-extension://<32-letter-id>/`
      (automated: `ExtensionPreparedBundleTests`, `loadUsesTheChromeIdentifierAndOrigin`)
- [ ] **M8:** an extension declaring `offscreen` can create and close one
      (`chrome.offscreen.createDocument` / `hasDocument` / `closeDocument`);
      the page is a hidden `WKWebView` with no tab (automated:
      `ExtensionOffscreenTests`)
- [ ] **M8:** a Chrome native-messaging host whose `allowed_origins` names the
      extension runs; one naming another id is refused (automated:
      `ExtensionNativeTests`)
- [ ] **M8:** an extension with a real native host still cannot reach it after
      Chord adds `nativeMessaging` for its shim (`asksForNative` test)
- [ ] **M9:** paste a Chrome Web Store link/id in Settings → Add; it downloads,
      verifies, prepares, and enables in the active Space
      (automated: `CrxTests`; store network is manual)
- [ ] **M9:** a Search-answered API permission (`history`, `bookmarks`, …) shows
      the same grant sheet and is remembered per extension
      (automated: `ExtensionShimPermissionTests`)
- [ ] **M9:** a `userScripts` extension writes `_chord/us-*.js` and its script
      runs on matching pages (automated: `ExtensionUserScriptTests`; page-run is
      manual)

**Note on why they "didn't work" before:** enabling loaded the extension but
never granted host access (WebKit does not prompt for required `host_permissions`),
and tabs open before enabling had no controller attached. Both fixed 2026-07-25 —
see CHECKPOINT "Extensions-not-working fix".

Automated coverage: `ClearBrowsingDataTests` (Store fan-out), `BrowsingDataType`
+ `WebsiteDataTypeMapping` (type mapping), `HistoryClearTests` (deleteAll),
`ExtensionsServiceTests.removeUnloadsFromAllSpacesAndDeletesFromDisk`.

## M2 — Spaces

### Switching

- [ ] The Space strip appears at the top of the sidebar
- [ ] Clicking a Space switches the tab list to that Space's tabs
- [ ] `Cmd+1`…`Cmd+9` select Spaces by position
- [ ] A shortcut for a Space that does not exist does nothing
- [ ] Switching back to a Space returns to the tab you were last on
- [ ] Switching to an empty Space opens a new tab in it
- [x] The sidebar gradient changes with the active Space (the _animation_
      itself still needs an eye — stills cannot show it)
- [ ] Reduce Motion collapses the animation without breaking the switch

### Isolation — the M2 done-when

- [ ] Log into Google in Space A
- [ ] Switch to Space B, open the same site: **you are logged out there**
- [ ] Log into a _second_ Google account in Space B
- [ ] Switch back to Space A: still the first account, no re-auth
- [ ] Quit and relaunch: both sessions survive independently

### Managing Spaces

- [ ] "+" adds a Space with a distinct gradient, and activates it
- [ ] Right-click a Space → Delete asks for confirmation first
- [ ] Deleting removes its tabs and its cookies (log in, delete, recreate a
      Space, confirm you are logged out)
- [ ] The last remaining Space cannot be deleted
- [ ] Right-click a tab → Move to Space moves it, and the page reloads clean
      (it must not carry the old Space's session)

### Migration from v1

- [ ] A profile created before M2 opens with all its tabs in a "Personal" Space
- [ ] A pre-migration backup exists in `Backups/`

## M3 — Command bar + ephemeral tabs

### Command bar

> Verified live via accessibility automation: open, focus, type, Enter,
> Cmd+Enter, and Esc all confirmed against the running app. The unticked items
> below still need a human eye.

- [x] `Cmd+T` opens the bar, input focused and accepting keystrokes
- [x] Enter opens the highlighted result and dismisses the bar
- [x] `Cmd+Enter` forces a new tab instead of navigating the current one
- [x] Esc dismisses
- [x] `Cmd+N` still opens a plain new tab
- [x] An already-open tab outranks history for the same term (§4.4)
- [x] The bar is visually centred and legible over the window
- [ ] The bar is **tinted with the active Space's colour** (border and a wash of
      the gradient, matching the sidebar), not a neutral grey panel; switching
      Space changes the tint (2026-09-17)
- [ ] The **highlighted suggestion row** is picked with the Space colour — the
      same fill as a selected sidebar tab — not the system blue/selection
- [x] The result list is actually visible — the panel grows to fit its rows
      (it did not, for all of M3: the panel was a fixed 60 pt tall)
- [x] The app behind it does not visibly activate or lose its selection
- [ ] Typing filters with no perceptible lag
- [x] Up/down arrows move the highlight and wrap at the ends
- [x] An open tab in _another_ Space is findable, and its row names the Space
- [x] Commands ("new space", "close tab") are reachable by name

## M5 — Split view + Little Chord

### Split view

- [x] `Cmd+Shift+D` splits the focused tab into two panes of equal width
- [x] The focused pane is visibly marked; the ring only appears when split
- [x] **Dragging a divider tracks the cursor smoothly** and resizes the two
      adjacent panes only — verified with `cliclick`: a 100 pt drag over a
      663 pt content area moved the split 0.5 → 0.3492, exactly the cursor
      delta
- [ ] The resize cursor appears over a divider

### Drag a tab into a split (§4.5)

Verified 2026-07-23 by driving the real app with `cliclick` and reading the
result from screenshots and `chord.sqlite` — not from the test suite, which
cannot stage an AppKit drag session. Use `dm:` between `dd:` and `du:`.

- [x] Dragging a sidebar row over the content area highlights the pane it would
      land in
- [x] Dropping adds it as a pane, and the dragged row disappears from the
      sidebar (it is moved, not copied)
- [x] Dropping onto a tab that already has 4 panes is refused, and the dragged
      tab is still in the sidebar afterwards — confirmed against the database
      (`4` panes before and after, source tab row still present)
- [x] Dragging a row onto itself does nothing
- [x] **A cancelled drag** (released away from a pane) leaves the page
      clickable — the drop layer is torn down, so a link under the cursor still
      follows. This is the one that regresses silently: a stale flag leaves an
      invisible layer over the web view eating every click
- [x] **Ending a drag does not select the row that was dragged.** Found here,
      not in tests: the drag source cleared its own flag when the session ended,
      so the mouse-up that sometimes arrives afterwards read as a plain click
- [x] Clicking an unfocused pane focuses it _and_ the click still reaches the
      page (a link under the cursor should follow)
- [x] Splitting four times stops at four panes
- [x] `Cmd+Shift+Opt+D` closes the focused pane; down to one converts the tab
      back to a normal tab with no divider
- [x] Pane widths survive quit and relaunch (a 4-pane tab restored equal-width,
      and lazily — no web view until it was shown)
- [ ] On a 2-pane split, `Cmd+W` (and the sidebar close button) close only the
      **focused pane** — the tab survives with the other pane
- [ ] Swiping a pane of a split closes just that pane; swiping a single-pane tab
      still closes the tab
- [ ] `Cmd+Shift+T` reopens a closed pane at its **previous position** with its
      web content (not a blank page) — close the left pane, reopen, it is back on
      the left
- [ ] Close a pane, then close the tab: first `Cmd+Shift+T` restores the tab,
      the second restores the pane into it (LIFO)

### Little Chord (§4.6)

- [x] A web link from another app opens the floating panel, not a tab
- [x] The panel appears at the cursor, borderless, over the main window
- [ ] The panel can be moved by dragging its header (macOS 27 regression fix,
      2026-10-02)
- [x] `Cmd+O` promotes it into a real tab in the active Space, and the panel
      closes
- [x] Esc dismisses without creating a tab, and tears the web view down
- [ ] The panel appears even when the main window is closed, and the app does
      not quit while it is up
- [ ] A link arrives already logged in to the active Space's session
- [ ] Opening a second link replaces the first panel rather than stacking
- [ ] The scale-and-fade entry reads well, and Reduce Motion skips it
- [ ] Browsing inside the panel and _then_ promoting keeps where you got to
- [ ] Promoting does not reload the page: scroll position, typed text and a
      playing video carry over, and the tab has its title and icon at once

### Sites — routing rules & site overrides (2026-10-23)

- [ ] **Settings → Sites** shows both lists, and adds a rule with a host and a
      Space; a bad host (`chrome`, empty) is refused with a hint
- [ ] A link from another app to a ruled site lands in the target Space and the
      window **switches** to it with the tab selected
- [ ] A ⌘-click on a ruled site's link opens the tab in the target Space
      **without** switching Space, and the toast names that Space
- [ ] Clicking that toast switches to the Space and selects the tab
- [ ] Unticking **New tabs** on a rule routes external launches only
- [ ] A rule covers `www.` and other subdomains; a lookalike (`notfigma.com`)
      does not match
- [ ] A private window ignores rules (an external link still opens Little Chord)
- [ ] Deleting the target Space removes its rules from Settings
- [ ] A popup (`window.open`, e.g. an OAuth login) stays in its own Space
- [ ] An override's **CSS** changes the page on the next reload, and not before
- [ ] **JavaScript** runs on the next load; a throwing script does not break the
      page
- [ ] **Pick on Page** highlights the element under the cursor; a click hides it
      immediately and survives a page re-render; Escape cancels
- [ ] A pick made after navigating to another site is refused with a toast
- [ ] Overrides are disabled by their toggle without deleting the text, and the
      disabled override no longer applies after a reload
- [ ] Overrides and rules survive quit and relaunch

### Window chrome

- [x] No dead band above the web content — the card starts at the top inset,
      not below a reserved titlebar strip
- [x] Traffic lights clear the Space switcher without overlapping it
- [x] The window is still draggable by its top edge
- [ ] **Known broken:** double-clicking the top edge no longer zooms the window.
      The content runs under the titlebar strip since the dead-band fix, so the
      double-click never reaches it. Deferred to M6 polish; the fix is a real
      drag/zoom region rather than reverting the layout.

### Visual sweep — 2026-07-23

Screen recording is granted, so these were checked by screenshot rather than
left to a human eye. It is how the clipped result list was found; everything
below had passed its _behavioural_ check for two milestones while never once
being looked at.

Two things the sweep turned up, neither fixed:

- **The fuzzy matcher is very loose.** Typing `goo` matched "WKDownloadDelegate
  | Apple Developer Documentation", because `FuzzyMatch` accepts any
  subsequence and those letters appear scattered across it. It ranks last, so
  it is noise rather than a wrong answer, but it fills the list with results a
  user would not call matches. Wants a minimum-quality floor, not just a score.
- **History records interstitials.** A Cloudflare "Just a moment…" page is in
  history with its challenge URL. `recordVisit` skips blank and error pages but
  has no notion of a challenge page.

Still not covered, and still needing a human: the gradient _animation_ and
sidebar scroll smoothness (stills cannot show motion), Reduce Motion (a system
setting this sweep did not change), and whether typing "feels" lag-free.

### Cmd+T vs Cmd+L (§4.4, changed after M4 review)

- [x] `Cmd+T` + Enter opens the result in a **new** tab, leaving the current one
- [x] `Cmd+L` + Enter navigates the **current** tab, opening nothing new
- [x] `Cmd+L` opens the bar **pre-filled with the current tab's URL, all
      selected** — the first keystroke replaces it (driven 2026-08-13)
- [x] The bar takes keyboard focus **every** time it opens — including when the
      sidebar **New Tab** button re-presents over an already-open bar; typing
      lands in the field (driven 2026-08-13)
- [ ] `Cmd+Enter` forces a new tab from either mode
- [ ] Typing a complete address (`github.com`) with that page already open
      highlights the **open tab** ("Switch to Tab"), not a new navigation; arrow
      down to the address says "Go to Page" (Arc order, changed 2026-09-17)
- [ ] Typing a word (`github`) with matching tabs open highlights up to **two**
      open tabs, with the search fallback ("Search") directly below them
- [ ] With three or more matching tabs, only the **two best** lead — the
      fallback is still the third row, and the other matches sit below it
- [ ] With **no** matching open tab, the URL/search fallback still holds the top
      slot — Return acts on what you typed without scrolling to the bottom
- [ ] With nothing typed, the list is **this Space only** — its open tabs and top
      sites, nothing from another Space (changed 2026-09-17)
- [ ] Typing a term that matches a tab in **another** Space does **not** offer it
      (the whole bar is per-Space); switch Space first, or the tab is not listed
- [x] Every row shows what Return will do — a matching tab reads "Switch to Tab"
      _before_ you press it

### Ephemeral sweep

- [ ] A tab left idle past the window is closed automatically
- [ ] The tab you are looking at is never closed
- [ ] A pinned tab is never closed
- [ ] A tab playing audio is not closed (open a video, leave it playing)
- [ ] Setting the idle window to "never" disables sweeping entirely
- [ ] Swept tabs are findable in the command bar and reopen correctly
- [ ] The archive survives quit and relaunch
- [ ] Minimise the window: no sweeping happens while it is hidden

### Migration from v2

- [ ] An existing profile opens with history and archive tables added, tabs intact

## M4 — Session restore + downloads

### Restore

> `interactionState` is written on tab _deactivation_, on occlusion, and on
> quit. A force-quit still loses whatever happened since the last switch — there
> is no way around that, which is exactly why capture is not left to quit alone.

- [x] Quit and relaunch: a tab's back/forward history still works (verified e2e —
      a tab that merely reloaded its URL cannot go back, so this distinguishes
      real restore from a reload)
- [x] After relaunch, no tab has loaded until it is clicked
- [x] `paneInteractionState` has rows after a normal quit (it had none before M4;
      check with `sqlite3 chord.sqlite "select count(*) from paneInteractionState"`)
- [ ] Scroll position comes back on a long page
- [ ] Text typed into a form comes back
- [ ] Switch tabs, then force-quit: the tab you switched _away_ from restores,
      the one you were looking at may not
- [ ] Closing a tab drops its stored state (count above goes down after a save)

### Downloads

- [x] A link to a non-renderable file downloads instead of doing nothing
- [x] The file lands in ~/Downloads and is byte-for-byte correct (verified in the
      real sandboxed app — `swift test` runs unsandboxed and cannot prove this)
- [x] A second download of the same name becomes `name-1`, it does not overwrite
- [x] The progress bar advances on a large, slow download
- [ ] A download with no `Content-Length` shows an indeterminate bar, not 0%
- [x] Cancel actually stops the transfer
- [ ] Clearing a finished row leaves the file on disk
- [x] The downloads button is hidden until there is something to show

## M6 — Polish

### Find-in-page (§8, M6)

- [x] `Cmd+F` opens the bar with focus in the field
- [x] Typing searches as you go; `Cmd+G` / `Cmd+Shift+G` step matches
- [x] A miss says "Not found" and outlines the bar; an _emptied_ field says
      nothing rather than flashing "Not found" on every backspace
- [x] Esc and the close button dismiss it and clear the page's highlight
- [x] In a split, Cmd+F searches only the focused pane (unit-tested; confirm by
      hand that the other pane does not scroll)

### Command bar as the way in (§4.4)

- [x] The sidebar's **New Tab** button opens the command bar, not a blank tab —
      and the field is focused, even when the bar was already open
      (re-present, verified 2026-08-13)
- [x] **`Cmd+Shift+D`** opens the command bar, and Return puts the result in a
      new _pane_ — the tab count does not change
- [x] In split mode the rows read "Move to Split" / "Open in Split", not
      "Switch to Tab"
- [x] A plain blank tab is still one keystroke away — **`Cmd+Shift+N`** since
      multi-window took `Cmd+N` for New Window (was `Cmd+N`; verified there)
- [ ] `Cmd+Enter` from split mode forces a new tab rather than a pane
      (unit-tested; confirm by hand)
- [x] `Cmd+Shift+D` on a tab that already has 4 panes — the store declines, so
      check the bar does not leave you with a dismissed panel and no feedback

### Sidebar: hide and reveal (§4.1)

Verified 2026-07-23 by driving the app. Read the state without a screenshot by
sampling a pixel that is sidebar when revealed and page when hidden
(`screencapture -x -R560,400,4,4`). Get the window's real frame from
`osascript ... get position of window 1` rather than estimating it off a
screenshot — a 6-point strip does not survive a guess.

- [x] `Cmd+S` and the sidebar button hide it **completely** — no rail, content
      fills the window
- [x] **Reaching the window's left edge reveals it** over the page, as a
      floating card, without shifting web content
- [x] Leaving hides it again after a delay; re-entering cancels that
- [x] The traffic lights are hidden while the sidebar is, and return with it
- [x] The hidden state survives relaunch
- [ ] The reveal strip does not swallow clicks. Note it currently overlaps only
      the content card's 8-point inset, not the web view, so this is untested
      in practice — it will matter if the inset ever goes away

### Favourites (§4.1)

- [x] "Pin to Favourites" moves a tab from the list into the grid
- [x] The grid is 4 tiles per row, favicon only, and selection is visible
- [x] Unpin returns it to the ephemeral list
- [x] A Space's favourites do not appear in another Space
- [ ] Favourites survive relaunch (the placement is persisted from M1; confirm)
- [ ] Double-click a favourite tile returns it to its home URL
- [ ] "Set Current Page as Pinned URL" re-homes a favourite to the current page
- [ ] Closing a favourite (Cmd+W) unloads it but keeps the tile and its favicon

### Pinned tabs (§4.1a)

- [ ] "Pin Tab" moves an ephemeral tab into the Pinned list (above New Tab)
- [ ] Clicking an already-selected Pinned row returns it to its home URL
- [ ] "Set Current Page as Pinned URL" re-homes a Pinned tab
- [ ] Closing a Pinned tab keeps the row and returns it to its home URL, favicon intact
- [ ] The Pinned header collapses/expands the list; the count shows while collapsed
- [ ] With a Pinned tab selected, collapsing the section keeps that tab's row
      visible (highlighted) rather than hiding the tab the window is on
- [ ] Collapse state is per-Space and survives relaunch
- [ ] A Pinned tab is exempt from the idle sweep
- [ ] Drag a tab onto the Pinned section to pin it; drag out to unpin
- [ ] Drag a loose tab onto the Favourites grid to pin it (regression guard for
      the 1.10.2 Liquid Glass background fix — the drag source and drop targets
      must stay above the glass layer)

### 30-minute soak

- [x] 20 tabs open, cycle through them repeatedly for 30 minutes
- [x] Record footprint at start and end (debug overlay, `Cmd+Ctrl+P`)
- [x] Growth over the soak means a leak — investigate before moving on

Start: **70** MB End: **62** MB

Run 2026-07-23 on Apple Silicon: 3 Spaces, 22 tabs, 12 live web views (the pool
cap), Space switched every 4 s for 30 minutes, sampled every 60 s.

|                          | start  | end    | range         |
| ------------------------ | ------ | ------ | ------------- |
| App `phys_footprint`     | 70 MB  | 62 MB  | 59–72 MB      |
| App + all WebKit helpers | 720 MB | 727 MB | 654–775 MB    |
| Live web views           | 12     | 12     | 12 throughout |

No growth over 30 minutes — the app process finished _lower_ than it started,
and the total oscillates around a flat mean. No leak signal.

#### M5 re-run, 2026-07-23

§8 gates every milestone on this, and the run above predates split view and
Little Chord — both of which add live web views (a 4-pane tab is 4 at once).
Re-run with `scripts/soak.sh`, which did not exist before and is why the soak
had been run exactly once: `seed` writes the fixture, `run` drives and samples.

3 Spaces, 21 tabs (one per Space is a 4-pane split), 12 live web views, Space
switched every 4 s for 30 minutes, sampled every 60 s. Started from a
_restored_ session, so lazy restore is on the path.

|                          | start  | end    | range         |
| ------------------------ | ------ | ------ | ------------- |
| App `phys_footprint`     | 60 MB  | 58 MB  | 58–60 MB      |
| App + all WebKit helpers | 555 MB | 498 MB | 497–555 MB    |
| Live web views           | 12     | 12     | 12 throughout |

| §6.1 budget        | measured | target   | ceiling |
| ------------------ | -------- | -------- | ------- |
| App RSS            | 58 MB    | < 150 MB | 250 MB  |
| Total footprint    | 498 MB   | < 1.2 GB | 1.8 GB  |
| Idle CPU, visible  | 0.083%   | < 0.5%   | 1%      |
| Idle CPU, occluded | 0.006%   | ~0%      | 0.2%    |

No leak: both figures end _below_ where they started, the total declining
monotonically as WebKit reclaims. Split view costs nothing structural — a
4-pane tab is four panes against the same 12-view cap, not four extra.

#### Post-M7 Pinned-tabs re-run, 2026-07-26

Exercises the three-tier model (§4.1a) and, separately, real heavyweight sites.
Seed spans all tiers: 3 Favourites + 3 Pinned (both homed) + 15 ephemeral, one
4-pane split per Space. Space switched every 4 s, sampled every 60 s, from a
_restored_ session.

Light fixture (`example.com`-class), 5 min:

|                          | start  | plateau (min 1–4) |
| ------------------------ | ------ | ----------------- |
| App `phys_footprint`     | 54 MB  | 67 MB (flat)      |
| App + all WebKit helpers | 109 MB | 727 MB (flat)     |

Mainstream fixture (top-16 of the Wikipedia most-visited list — google,
youtube, facebook, instagram, chatgpt, x, reddit, bing, tiktok, wikipedia,
yahoo, amazon, linkedin, baidu, naver, yandex), 7 min, via
`SOAK_URLS="…" scripts/soak.sh seed`:

|                          | start  | peak (min 2) | settled (min 3–6) |
| ------------------------ | ------ | ------------ | ----------------- |
| App `phys_footprint`     | 38 MB  | 68 MB        | 68 MB (flat)      |
| App + all WebKit helpers | 302 MB | 779 MB       | ~660 MB (flat)    |

No leak on either: the app process is flat, and the total warms to a transient
peak while every Space's SPAs load at once, then WebKit reclaims to a flat band.
Both runs were shorter than the §8 gate of 30 minutes (run budget) — the plateau
is clear, but do a full 30-min pass by hand before treating this as shippable.

### How to re-run the measurements

Footprint was read with `footprint -p <pid>`, which reports the same
`phys_footprint` the debug overlay shows, so the two are comparable.

Idle CPU must be measured as a **CPU-time delta** over a window
(`ps -o cputime=`), not with `ps %cpu` — the latter is an average over the
process's whole lifetime and will happily report a healthy number for an app
that has been spinning for the last minute.

**Parse `cputime` by field count, never by assuming a shape.** It prints
`MM:SS.ss` under an hour of CPU and `HH:MM:SS` over it. Reading the short form
as the long one multiplies the answer by 60: the M5 run first measured 8.67%
visible idle — nearly 9x the ceiling — and it was 0.083%. What caught it was
`sample`, which put the main thread in `mach_msg2_trap` for 13030 of 13031
samples, i.e. doing nothing at all. **Confirm a budget failure with `sample`
before believing it**, in both directions: the same tool cleared the transient
below and this false alarm.

Measure idle only after letting the app **settle for 3–4 minutes**. Sampled
immediately after the soak, the occluded app process read 0.29% — over its 0.2%
ceiling — and settled to 0.01% once WebKit finished reclaiming. The transient is
JavaScriptCore's `libpas` scavenger thread, not app-layer work: a 20-second
`sample` of the process while occluded put the main thread in `mach_msg2_trap`
for 17397 of 17398 samples. Do not chase this one without re-measuring settled.

Override the seed's URL set for a realistic run with `SOAK_URLS` (space-separated,
read by `seed`): `SOAK_URLS="https://a https://b" scripts/soak.sh seed`. The app
is now **Chord** — `scripts/soak.sh` drives and samples the `Chord` process, but
the profile still lives under the `Chord` Application Support folder (the rename
is display-only; bundle id `com.rizal.chord` is unchanged).


## Multiple windows, added 2026-07-27

Covers the three commits that split `WindowState` out of `TabStore`, turned
`Window` into `WindowGroup`, and made a tab draggable between windows.

Open a second window with **File ▸ New Window** before starting §B onward. Where a
check says "window A" and "window B", A is the one that launched.

### The bug this checklist found — one tab, one window

Keep this at the top: it is the failure mode multi-window invites, and it is
silent.

A `WKWebView` is an `NSView`, and an `NSView` has exactly one superview. A tab
selected in two windows renders in whichever drew last and leaves the other
**blank** — no crash, no log, just an empty content area with a perfectly working
sidebar. Three windows all landed on one tab and two of them were empty.

The DEBUG overlay (**⌃⌘P**) exists to make this visible: per window it shows the
window's identity, Space, selection, and **`also showing it`**. That last number
must stay **0**; anything higher is that many windows fighting over one web view.

Screenshots alone could not diagnose it — windows shuffle z-order between
captures, and a blank window looks exactly like one whose page has not loaded.
Turn the overlay on in every window before investigating anything here.

### A. Driven end-to-end on 2026-07-27

Exercised with `cliclick` against the real app. Still listed as checks because
they are worth repeating after any change to how a selection is assigned.

- [x] **⌘N** opens a second window. The keystroke *does* work — an earlier
      AppleScript `keystroke` probe failed to fire it and I wrongly suspected the
      binding. Distrust `osascript keystroke` for this; `cliclick` is reliable.
- [x] The second window **paints its content**. This genuinely failed first time
      — see above.
- [ ] **⌘⇧N** opens a new blank tab in the focused window (it moved off ⌘N).

### B. Per-window independence

A single cause — `claimWindow()` handing out the same object — would fail all of
these at once. Report them as one finding, not ten.

- [ ] ⌘S in window A collapses **only A's** sidebar
- [ ] Dragging A's sidebar edge resizes **only A**
- [ ] ⌘2 in A switches **only A's** Space; B stays where it is
- [ ] With A and B in different Spaces, each sidebar lists only its own Space's
      tabs, and the window tint differs
- [ ] Selecting a tab in A does not move B's selection
- [ ] ⌘F and a query in A leaves B's find bar closed and empty
- [ ] Collapsing the Pinned section in A leaves B's expanded (per-window *and*
      per-Space)

### C. Cross-window tab drag

**Aim at an actual drop target.** The empty area *below* the tab list is not one
— a drop there is silently ignored, which reads exactly like the drag being
broken. Drop onto the favourites row, a tab row, or the list itself.

- [ ] **Same Space**, A → B: the tab reorders and is selected in B, with **no
      dialog** (both windows show the same list)
- [ ] **Different Spaces**, A → B: prompts *"Move "<title>" to <Space>?"* with the
      separate-profile / signed-out warning
- [ ] Confirming: the tab appears in B, is selected there, and is gone from A.
      The page **reloads** — expected, it is a different cookie store
- [ ] Cancelling: nothing moves, the tab stays in A
- [ ] Dropping across Spaces into B's **favourites grid** lands it as a favourite,
      not a loose tab
- [ ] **Drag into B's content area** (drag-to-split) from another Space: same
      prompt; confirming makes it a second pane and consumes the source tab;
      cancelling leaves both tabs untouched
- [ ] Same-Space drag-to-split still merges immediately, no prompt

The split case is the one worth the most attention: it was unreachable across
Spaces before a second window existed, and without the prompt it would change a
page's data store silently.

### D. Menu commands act on the focused window

These moved from `NSApp.mainWindow` (a guess) to `@FocusedValue`.

- [ ] ⌘T / ⌘L with B focused: the command bar opens over **B** and its result
      lands in B
- [ ] ⌘Y (History) and ⌘, (Settings) present on the **focused** window
- [ ] ⌘W closes a tab in the focused window only
- [x] ⌘D (pin) and ⌘⇧D (split) act on the focused window's selected tab —
      driven 2026-07-27. With B focused, ⌘D pinned **B's** selected tab and left
      A's selection untouched; ⌘⇧D opened the Split command bar over **B** and
      the chosen tab became a second pane in B. Overlay `also showing it` stayed
      0 in both throughout.

### E. Regressions — one window must behave exactly as before

- [x] Closing the second window leaves the first fully working — driven
      2026-07-27. After closing B, A rendered, switched tabs, overlay clean
      (`windows open 1`, `also showing it 0`).
- [x] Quit and relaunch restores the session. **macOS restores the windows
      itself** — relaunch with two open and you get two back, even though Chord
      persists no layout of its own. (The note here used to say "expect one
      window"; that was wrong. Chord stores nothing, AppKit scene restoration
      does it.) What Chord does *not* restore is which Space or tab each had.
      Driven 2026-07-27: quit with two windows, relaunched, both came back and
      **both painted** (this is the blank-window bug's exact scenario) with
      distinct selections and `also showing it 0` in each.
- [x] Deleting a Space that B is sitting in **re-homes B** to a surviving Space
      instead of blanking it — driven 2026-07-27 with a *throwaway* Space (New
      Space → moved a window into it → Delete Space and Its Data). The window
      re-homed to a surviving Space with a valid selection and rendered content;
      `also showing it 0`. Use a throwaway Space for this — deleting a real one
      destroys its tabs and cookies permanently.
- [~] Two windows in different Spaces, each signed into a different Google
      account, stay signed in independently — the M2 done-when, now under two
      windows. Mechanism verified 2026-07-27: two windows showing `google.com`
      in different Spaces at the same time had **independent** login state (one
      logged in as the Personal account, a fresh Space's `google.com` showed
      "Sign in"). The literal two-*accounts* form needs a second real Google
      sign-in (credentials), so it is left to the operator; the per-Space data
      store isolation it rests on is what was checked here and holds across two
      windows.
- [ ] Extensions load and their toolbar actions work with two windows open —
      **not exercised 2026-07-27**: this profile has no extensions installed
      (`extensionEnablement` is empty, no manifests on disk), so there is
      nothing to load. Install an extension first, then re-run. Logic is
      unit-tested.

### Known limitations — expected, do not file

**Corrected 2026-07-31:** the three limitations that used to be listed here
(Little Chord landing in the first window, app-opened URLs likewise, and a
Space-button drag not prompting) were **fixed** in the post-multi-window batch —
the store now tracks the last-focused window, and a Space-button drop routes
through the same cross-Space prompt as every other path. Verify them as checks
rather than accepting them as limits:

- [ ] With B focused, a **Little Chord** panel promotes into **B**
- [ ] `open -a Chord https://example.com` with B focused opens in **B**
- [ ] Dragging a tab onto a **Space button** for a *different* Space prompts,
      exactly like a cross-Space drag into another window

Still true: with no window key at all, both fall back to the first window.

### Not worth doing by hand

- **The sweep skipping a tab that is visible in another window.** The shortest
  idle preset is 1 hour. Covered by `sweepSkipsTabsVisibleElsewhere`; the failure
  it guards against is a tab being archived out from under a window that is
  showing it.
- Window-close reconciliation — covered by tests, and windows are held weakly, so
  a stale entry compacts itself.

---

## Password vault (added 2026-07-31)

Save and fill are verified live on github.com; the rest of this list is what a
change to the vault should re-check. Use a throwaway account — never a real
password — since a failed sign-in is fine for exercising capture.

The app is signed with a stable Apple Development identity (not ad-hoc), so the
code signature survives rebuilds and the vault's Keychain item keeps matching —
no per-rebuild login-keychain dialog is expected. Items created before the
2026-08-20 signing fix may prompt once while the ACL re-matches; re-save the
credential if a read fails.

### Save

- [x] Signing in offers **Save password?** with Save / Not Now / Never
      (verified live 2026-07-31 on github.com)
- [x] **Not Now** saves nothing (`SELECT COUNT(*) FROM credential` stays 0)
- [ ] **Save** stores it; Settings → Passwords lists it
- [ ] Signing in again with the **same** password offers nothing
- [ ] Signing in with a **changed** password offers **Update**, and does not
      create a second entry
- [ ] **Never** silences the site; it appears under Settings → Passwords →
      Never Saved, and **Ask Again** un-silences it
- [ ] A **multi-step** login (Google: email page, then password page) saves with
      the username from the *first* step, not blank

### Fill

- [x] A **key button** appears in the sidebar next to reload, only on a page with
      a saved login (verified live 2026-07-31)
- [x] Clicking it fills the form (verified live)
- [ ] With **two** accounts saved for one site, the key opens a menu and the
      chosen account is the one filled
- [ ] Nothing fills on page load or on focus — only on the click
- [ ] After filling, submitting actually signs in (the values are really in the
      form, not just painted into it)
- [ ] The key does **not** appear on a site with nothing saved, nor on a page
      with no login form

### Manage

- [ ] Settings → Passwords lists site, account, and last use
- [ ] **Reveal** prompts for Touch ID and then shows the password; cancelling
      shows nothing
- [ ] **Trash** deletes it after a confirmation, and it disappears from the list
- [ ] A deleted credential no longer offers to fill on its site

### Refusals — none of these may fill

- [ ] A saved password is **not** offered on a subdomain
      (`https://sub.example.com` for something saved at `https://example.com`)
- [ ] Nor on plain **http://**
- [ ] Nor after the page navigates elsewhere between the offer and the click

## Site permissions — camera, microphone, location, notifications (added 2026-07-31)

None of this is reachable from `swift test`: the media path needs entitlements
and a real TCC grant, and notifications need the OS permission. It has to be
driven by hand. See ADR 014 / ADR 015.

**Do this in a throwaway Space where practical**, and remember there are two
layers: Chord's per-site decision, and macOS's per-app grant in System Settings →
Privacy & Security. A site allowed in Chord with the app denied in macOS gets
nothing, and that is the expected behaviour, not a bug.

### Camera and microphone

- [ ] A site calling `getUserMedia` (Google Meet, `webcamtests.com`) prompts
      **once**, naming the host, with camera and microphone in one sheet when it
      asks for both
- [ ] **Allow** → capture starts. macOS's own TCC prompt appears the first time
      for the app as a whole
- [ ] Revisiting the same site in the same Space **does not prompt again**
- [ ] A link opened in the **Peek / Little Chord panel** (a Meet invite from a
      pinned Gmail/Calendar tab) prompts once and is then remembered too — open
      the same link again and there is no second prompt, and the site is listed
      in Settings → Privacy & Data. A panel page belongs to no tab, so its Space
      comes from the engine (ADR 014, updated 2026-10-15)
- [ ] Quit and relaunch → still no prompt (the decision is on disk, not in memory)
- [ ] The **same site in another Space prompts again** — this is the property the
      per-Space scoping exists for
- [ ] **Deny** → the page's promise rejects and the site shows its own error;
      revisiting does not re-prompt
- [ ] Settings → Privacy & Data → **Site Permissions** lists the decision with the
      Space name; **×** removes it and the site asks again next time
- [ ] **Both Debug and Release**: camera and mic actually work. Both configs
      carry `device.camera`, `device.microphone`, and `device.audio-input` plus
      Hardened Runtime — WebKit's WebContent child process needs those host
      entitlements to open the devices at all, even though the app is unsandboxed
      (2026-08-20). A green camera and a dead mic is the exact signature of a
      mic-entitlement key going missing

### Notifications

- [ ] A site calling `Notification.requestPermission()` (`bennish.net`) prompts
      once; **Allow** → a banner appears in Notification Center
- [ ] Clicking the banner **focuses the tab that posted it** and runs the page's
      `onclick`
- [ ] Reloading the page does **not** re-prompt, and `Notification.permission`
      reads `granted` immediately (the shim queries the stored decision at load —
      this is the fix for Slack re-asking on every visit)
- [ ] A second site prompts on its own behalf
- [ ] Notifications from a **backgrounded/occluded** tab still arrive
- [ ] Closing the tab stops delivery — expected, this is not Web Push

### Geolocation (added 2026-08-22)

Same two layers as camera/mic: Chord's per-site decision, then macOS's per-app
TCC grant in System Settings → Privacy & Security → Location Services. macOS
WKWebView has no CoreLocation provider, so `navigator.geolocation` is shimmed
and served from the host's `CLLocationManager` (see `GeolocationBridge` /
`ChordLocationProvider`).

- [ ] A site calling `navigator.geolocation.getCurrentPosition()` (Google Maps
      `google.com/maps`, Apple Maps `maps.apple.com`, or
      `webcamtests.com`-style geolocation test pages) prompts **once**, naming the
      host, with a location sheet
- [ ] **Allow** → macOS's own TCC prompt appears the first time for the app as a
      whole; allow it → the page gets coordinates and maps shows the blue dot
- [ ] Revisiting the same site in the same Space **does not prompt again**
- [ ] Quit and relaunch → still no prompt (the decision is on disk)
- [ ] The **same site in another Space prompts again** — per-Space scoping, as
      with camera/mic
- [ ] **Deny** at the site layer → the page's callback rejects with
      `PERMISSION_DENIED`; revisiting does not re-prompt
- [ ] **Deny at the OS layer** → site is allowed in Chord but the page still gets
      no coordinates — expected, not a bug (the app cannot read TCC)
- [ ] `navigator.permissions.query({name:'geolocation'})` reports
      `granted`/`denied`/`prompt` to match the remembered decision
- [ ] Settings → Privacy & Data → **Site Permissions** lists the location
      decision with the Space name; **×** removes it and the site asks again
- [ ] **Both Debug and Release** deliver coordinates; both configs carry
      `com.apple.security.personal-information.location` so WebKit's WebContent
      child can reach CoreLocation

## Extension popups vs. the collapsed sidebar (added 2026-07-31)

The popup is anchored to the sidebar-header button, so anything that removes the
sidebar removes the popup. Regression-tested in `ExtensionPopupSidebarTests`, but
the AppKit half only exists in the real app.

- [x] With the sidebar **collapsed**, reveal it, click an extension's toolbar
      button, then **move the pointer into the popup** — the sidebar stays put and
      the popup stays open (verified live 2026-07-31; before the fix it vanished
      the instant the pointer left the sidebar)
- [ ] Closing the popup lets the sidebar auto-hide again a moment later
- [ ] Clicking the page, or `Esc`, still dismisses the popup
- [ ] With the sidebar **docked**, the popup behaves as before
- [ ] With two windows open, a popup in window B does **not** pin window A's
      sidebar (the notification is filtered on window identity)

## User-Agent setting (added 2026-07-31)

- [ ] Settings → General → User Agent offers Default / Chrome / Firefox /
      Safari-iPhone / Custom; picking Custom pre-fills the current UA
- [ ] `postman-echo.com/get` (or `whatismybrowser.com`) reports the chosen string
      after a reload — the setting takes effect on the **next load**, not live
- [ ] Safari — iPhone gives a phone layout on a site that serves one
- [ ] An emptied custom field falls back to the default rather than sending blank
- [ ] **Default** UA is byte-identical to Safari's (`…Version/XX.Y
      Safari/605.1.15`). If a site misbehaves, check this before blaming anything
      else — **Google Meet fails under the Firefox UA** with "Couldn't start video
      call", which reads as a permissions bug and is not one

## YouTube ad skipping (added 2026-07-31)

Best-effort by design (ADR 013) — YouTube changes its page constantly, so a miss
here is a selector to update, not a regression in the browser. The recurring
selector check is the `chord-browser-youtube-ads` skill
(`.agents/skills/`); these items are the user-visible pass-fail.

- [ ] A video with a **skippable** pre-roll: the ad is skipped essentially
      immediately, no click needed
- [ ] An **unskippable** ad clears in a fraction of a second (the playback-rate
      blast, not just a seek) — including on a page with an ambient/background
      video, where the blast must still reach the ad's element
- [ ] After the ad, the content video plays at **1× speed** — the shared `<video>`
      makes a leaked playback rate the failure mode to watch for
- [ ] Clearing an ad does **not skip the content** — a stitched/SSAI ad must end
      at the ad, not jump the video to its end
- [ ] Masthead / promoted rows / in-feed ad slots are gone from the home feed
- [ ] **YouTube Music** ad slots are hidden and audio ads are skipped
- [x] **No audio blasts** while an ad fast-forwards — the ad is silent even at
      10× speed (verified live 2026-08-11)
- [x] Per-tab **mute** survives the ad: a tab muted before the ad is still muted
      after it, and an unmuted tab is audible again once the ad clears — the
      ad's mute must not leak into content (verified live 2026-08-11)

## Media / codecs (diagnostic, not a pass-fail)

- [ ] `Cmd+Ctrl+P` (DEBUG) reports per-codec `hw`/`sw`/`no` for the active tab.
      Expected today: **AV1 `sw`**, VP9 / HEVC / H.264 `hw`. If AV1 ever reads
      `hw` on a future macOS, YouTube should start serving AV1 and the Reels
      softness should go — worth re-checking after an OS update

## Private windows (added 2026-07-31)

⌘⇧N. Every item below was checked in the real app when the feature landed; the
`sqlite3` ones are the point of the feature, so re-run them after touching any
persistence path.

- [x] File ▸ **New Private Window** exists and its key equivalents are right —
      New Window ⌘N, New Private Window ⌘⇧N, New Blank Tab ⌘⌥N (read back from
      `AXMenuItemCmdChar` / `AXMenuItemCmdModifiers`; the ⌘⇧N *keystroke* is not
      synthesizable, same as ⌘N — see the multi-window notes)
- [x] The private window's sidebar has **no Space switcher, no favourites, no
      Pinned section**, and shows the "Private window" footer with its honest
      copy
- [x] **Signed out**: Google in the private window offers "Sign in" while a
      normal window is signed into the same account — the `.nonPersistent()`
      store, live
- [x] The private Space appears in **no other window's** Space switcher
- [x] Nothing on disk, checked while the window was open:
      `select count(*) from space where isPrivate=1` → **0**,
      no `pane` row for the private page, no `historyEntry` for it, and
      `windowLayout` counts only the normal windows
- [x] Closing the private window leaves every other window **painting**, with
      the switcher unchanged
- [ ] Quit with a private window open, relaunch → only the normal windows come
      back. Not re-run by hand; nothing private is on disk (above), and the
      restore-side filter is unit-tested
- [ ] A sign-in in a private window raises **no save bar**, while the fill key
      still works (unit-tested; not driven live)

## Link context menu (added 2026-07-31)

Driven live on 2026-08-01.

- [x] Right-click a link → **Open Link in New Tab**, **Open Link in New Private
      Window**, **Open in Little Chord**, then a separator, above WebKit's own items
- [ ] Right-click on a *non-link* → none of the three appear (not re-checked; the
      visibility test is WebKit's own menu-item identifiers, unchanged since
      Little Chord shipped)
- [x] Open Link in New Tab lands in **the same window**, in the **background**
      (you stay on the page you were reading). **Check the DB, not the sidebar**:
      if the current page is a favourite it renders in the grid, and a background
      tab has no title or favicon until it is selected — that combination looks
      like nothing happened
- [ ] The same item inside a private window keeps the link **in that private
      window** (unit-tested; not driven)
- [x] Open Link in New Private Window opens **the link**, not the new-tab page

## Per-domain User-Agent rules (added 2026-08-01)

Driven live against `postman-echo.com/get`, which echoes the request headers back
— the only way to see what was actually sent. Keep the global setting on Default
while doing this, or you cannot tell which layer answered.

- [x] Settings → General → **Per-Site Rules**: add `postman-echo.com` → Google
      Chrome, load the echo, and the reported `user-agent` is Chrome's
- [x] Switch that rule to **Safari — iPhone**, reload → the echo reports the
      iPhone UA
- [x] **Delete** the rule, reload → back to the browser's own
      `Version/26.5 Safari/605.1.15`
- [ ] The real motivating case: global UA **Firefox** + a rule of
      `meet.google.com` → **Default**, then start a Meet call. Not run — it needs
      a real call
- **Watch out:** the General section is long enough to scroll now. If a new
  setting seems missing, scroll — and never end that view in a greedy `Spacer`,
  which silently eats the overflow inside the sheet's `ScrollView`

## 30-minute soak — 2026-08-01 (first since content blocking)

The §8/§6.1 gate, re-run after a long gap: notifications, per-site permissions,
the whole password vault including the V7 lock, private windows, and per-domain
UA rules had all landed since the last one (2026-07-25), so the previous numbers
had stopped meaning anything.

`scripts/soak.sh seed` → launch → `run` → `restore`. Fixture: **3 Spaces, 21
tabs, 40 panes**, spanning both pinned tiers and a 4-pane split, driven with
⌘1–3 Space switches for 30 minutes.

| Budget (§6.1) | Target | Ceiling | Measured |
|---|---|---|---|
| App process RSS | < 150 MB | 250 MB | **42 MB at start, 51–72 MB during, 51 MB at end** |
| Total footprint | < 1.2 GB | 1.8 GB | **~694–716 MB, flat, 695 MB at end** |
| Idle CPU, window visible | < 0.5% | 1% | **0.78%** over a 120 s cputime delta |

- **No leak.** The app process ends *below* where it spent most of the run, and
  the total is within 1 MB of its minute-1 value 29 minutes later.
- The 51/72 MB oscillation tracks which Space is showing — the Spaces differ in
  how many panes go live, and the 4-pane split is the expensive one. It is not
  drift: both values recur throughout and the run ends on the lower one.
- Idle CPU sits between the 0.5% target and the 1% ceiling, as it did in the M7
  and content-blocking soaks. The target is a no-animation baseline; this
  fixture has live pages in it.
- Samples: `/tmp/soak-022741.tsv`.

## 30-minute soak — 2026-08-07 (security pass)

Re-run for the §8/§6.1 gate after the 2026-08-07 security pass: extension
signature verification (`ChordCrypto`, runs once at install), per-list
content-blocker refresh, and the shared Safari UA token. None add a steady-state
memory path, but the gate is the gate.

`scripts/soak.sh seed` → launch → `run` → `restore`. Fixture: **3 Spaces, 21
tabs, 42 panes** (one more than the 08-01 run — the seed's split counts 42 this
time), spanning both pinned tiers and a 4-pane split, driven with ⌘1–3 Space
switches for 30 minutes.

| Budget (§6.1) | Target | Ceiling | Measured |
|---|---|---|---|
| App process RSS | < 150 MB | 250 MB | **44 MB at start, 69 MB steady, 69 MB at end** |
| Total footprint | < 1.2 GB | 1.8 GB | **576–577 MB, flat after minute 2** |
| Idle CPU, window visible | < 0.5% | 1% | not re-measured this run (see 2026-08-01) |

- **No leak.** The app process is 44 MB at minute 0 (lazy restore settling in),
  reaches 69 MB by minute 1 as panes revive, and is still 69 MB at minute 29. The
  total sits at 576–577 MB from minute 2 to the end — within 1 MB over 28 minutes.
- The 576 MB total is below the 08-01 run's ~695 MB despite the extra panes; the
  cheap-site fixture this run used has lighter content processes than 08-01's
  live-page mix. Same conclusion, either way: flat, no leak.
- Idle CPU was not re-measured (needs a separate cputime delta with the window
  settled and occluded); the 08-01 figure (0.78%, between target and ceiling)
  stands — nothing in this pass adds a timer or per-view JS.
- Samples: `/tmp/soak-185505.tsv`.

## 30-minute soak — 2026-08-21 (engine state hygiene + split close)

Re-run for the §8/§6.1 gate after the 2026-08-21 session: `engine.forget`
(closed tabs stop leaking `interactionState`), the `interactionStates` LRU cap
(20), `closeAllMediaPresentations` on teardown, and the Arc-style split-close +
pane-undo changes. **The soak script's data path was also fixed this run** — it
still pointed at the old sandbox container
(`~/Library/Containers/com.rizal.chord/Data/...`, empty since the app went
unsandboxed); it now reads the real `~/Library/Application Support/Chord/`. Its
`restore()` also switched from `cp` to `.backup` (the WAL-corruption trap).

`scripts/soak.sh seed` → launch the **Debug** build → `run` → `restore`. Fixture:
**3 Spaces, 21 tabs, 39 panes**, both pinned tiers + a 4-pane split, driven with
⌘1–3 Space switches for 30 minutes.

| Budget (§6.1) | Target | Ceiling | Measured |
|---|---|---|---|
| App process RSS | < 150 MB | 250 MB | **59–65 MB, flat from minute 6** |
| Total footprint | < 1.2 GB | 1.8 GB | **108 → 1169 MB, but plateaus when idle** |
| Idle CPU, window visible | < 0.5% | 1% | not re-measured (see 2026-08-01) |

- **App process flat — the state hygiene fixes hold.** 59 MB at minute 0, 65 MB
  by minute 6, **still 65 MB at minute 29**: closed tabs no longer grow the app
  process (`forget` + LRU cap working).
- **The total grows only while actively switching Spaces, then plateaus.** 108 →
  1169 MB across the 30 min of ⌘1–3 switching, but measured idle afterwards it is
  **flat** (1136 → 1134 → 1127 MB; the single 955 MB WebContent process held
  steady over 90 s). This is WebKit's **process-reuse cache** accumulating as the
  3-Space fixture repeatedly tears down and revives web views — the behaviour
  documented in the 2026-08-21 session (WebKit keeps content processes alive for
  reuse; not an app leak, and not addressable without the private-SPI kill that
  was explicitly skipped).
- Samples: `/tmp/soak-205211.tsv`.

## 30-minute soak — 2026-09-18 (mainstream-SPA fixture, v1.13.0 build 30)

The §8/§6.1 gate, re-run on the released **v1.13.0 (build 30)** (schema v15,
blank-Space persistence). First soak driven with the **`SOAK_URLS` mainstream
override** instead of the curated cheap-site list, so the numbers reflect what a
daily-use browser actually carries rather than a benchmark set.

`SOAK_URLS=… scripts/soak.sh seed` → launch the **release** build → `run` →
`restore`. Fixture: **3 Spaces, 21 tabs**, both pinned tiers + a 4-pane split,
driven with ⌘1–3 Space switches for 30 minutes. Sites (20, cycled across panes):
Google, YouTube, Gmail, Facebook, Instagram, X, Reddit, Wikipedia, Amazon, GitHub,
WhatsApp Web, ChatGPT, Netflix, LinkedIn, TikTok, Yahoo, Bing, Stack Overflow,
NYT, Spotify.

| Budget (§6.1) | Target | Ceiling | Measured |
|---|---|---|---|
| App process RSS | < 150 MB | 250 MB | **58 MB start, 61 MB flat through min 13, peak 122 MB, 99 MB idle** |
| Total footprint | < 1.2 GB | 1.8 GB | **311 → 611 MB peak → 492 MB idle** |
| Idle CPU, window visible | < 0.5% | 1% | **0.075%** (0.09 s cputime over a 120 s post-soak delta) |

- **All budgets pass, wide margins. No leak.** The app process growth (61 → 122 MB)
  begins only once the heavy SPAs are live, **releases on idle** (126 → 99 MB
  within 2 min), and idle CPU falls to ~0.08% — a load-driven cache, not
  monotonic drift.
- **Headroom shrank vs the curated-list soaks.** App peak 122 MB versus the
  2026-08-21 run's flat 59–65 MB: mainstream JS-heavy sites retain more state
  (interaction-state blobs, thumbnails, favicons). Still under the 150 MB target,
  and the isolated 30 s `footprint` samples before the run were 59 MB.
- **Total peaked at 611 MB** (prior runs 410–720 MB) — under 1.2 GB. The six
  WebKit helper processes seen at rest are WebKit's process-reuse cache, not an
  app leak (no public API reclaims them).
- Samples: `/tmp/soak-175842.tsv`.

Caveats from the run:

- `seed` reported **49 pane rows** versus ~30 expected: the `sqlite3` CLI does not
  enable foreign-key cascade, so the real session's `pane` rows orphan on
  `delete from tab`. Harmless — the app ignores orphan rows and `restore` is a
  clean `.backup` — but the fixture is dirtier than intended.
- An optimization review followed (occlusion-based view eviction, lower live-view
  / interaction-state caps, shared data stores, script consolidation, rule-list
  trim). **All were declined**, the first because it tears down background
  audio/chat/upload/call state the user relies on, the rest because every budget
  already clears with margin well below comparable Chromium browsers. Re-open
  only if a future feature pushes a ceiling.

## Peek (link click in a favourite/pinned tab) — 2026-08-08

Peek was reworked from the ⌘-hover preview into Arc-style: clicking a link
inside a Favourite or Pinned tab lifts the click into the floating panel instead
of navigating the protected page away. The panel is the same one Little Chord uses
(promote with ⌘O, dismiss with Esc). Driving this by hand needs a page with a
link inside a `.pinned`/`.bookmarked` tab.

- [ ] Plain-click a link in a Favourite → the panel opens with the link's page,
      and the Favourite's own page **does not move**
- [ ] The panel arrives logged in to the Space the Favourite lives in
- [ ] Click a link inside the panel → the panel browses; ⌘O promotes where you
      actually got to
- [ ] Esc dismisses the panel
- [ ] Plain-click a link in a Pinned (`.bookmarked`) tab → same lift
- [ ] Plain-click a link in an ordinary (ephemeral) tab → **no panel**, the tab
      navigates as before
- [ ] Plain-click a `target="_blank"` link (as Gmail renders external links) in a
      Favourite → the panel opens, **no new tab**; ⌘O promotes
- [ ] Click a Gmail message-body link (Gmail's JS opens it via `window.open`,
      so WebKit reports `navigationType == .other`) in a Favourite → the panel
      opens, **no new tab** — the Braincup/GitHub link case
- [ ] A scripted `window.open` (no click) in an **ephemeral** tab → still opens
      a new tab, no panel
- [ ] `⌘`-click / `⌥`-click / `⌃`-click / `⇧`-click and middle-click on a link in
      a Favourite → no panel, ordinary behaviour preserved
- [ ] Click a non-renderable link (`application/octet-stream`) in a Favourite →
      the panel downloads it (a click can consent to a download)
- [ ] Resize the panel → dismiss → re-open → it comes back at the resized size
      (and survives a relaunch); it can never shrink below 560×400

**Verified live 2026-08-08:** Gmail message-body links — LinkedIn job links and
the Braincup/GitHub link (both `target="_blank"` *and* Gmail's `window.open`
path) — peek instead of opening a new tab, and the panel holds its resized size
across opens. Remaining unverified by hand: modifier clicks, the non-renderable
download case, and the ephemeral-tab negatives.

**Fixed 2026-08-01:** downloads land in the real `~/Downloads` again (they were
going to the sandbox container). Re-check by downloading a file in the real app
and looking in Finder — `swift test` runs unsandboxed and cannot see this.
The popover reports the real size ("Completed — 66 kB" for a 64 KiB file).
The macOS "access your Downloads folder" prompt appears once per app; since the
2026-08-20 signing fix the signature is stable, so a rebuild no longer re-prompts.
An unanswered prompt makes that download time out; click Allow and retry.

## Space-switch animation (added 2026-08-01)

All three paths share one driver (`spaceSwipeProgress`), so if one of these is
wrong they are all wrong.

- [x] ⌘1…9 slides the sidebar's Space-scoped sections out and the next Space in
- [x] Clicking a Space in the switcher does the same
- [x] A committed two-finger swipe now *finishes* the movement — the next Space
      arrives rather than appearing
- [ ] Direction matches the switcher order (a later Space comes in from the
      right) — checked by eye during development, not re-run
- [ ] Reduce Motion collapses it to near-instant (routed through
      `Motion.respectingReduceMotion`, never toggled live — the standing gap)
- **Photographing it:** `screencapture` is far too slow for a 0.32 s spring; the
  first still already shows the destination. Slow `Motion.spaceSwitch` to ~2.4 s,
  capture, then **restore it**.

## Self-updates from GitHub releases (added 2026-08-22)

The **Settings → Updates** section drives a Foundation-only `ChordUpdater`
package; a `ditto`-extracted zip gets swapped into `/Applications`. Everything
is manual — check on open, but download and install only on a click.

- [ ] `Cmd+,` → **Updates** → the section shows the installed version
- [ ] With the installed version **equal to or newer than** the latest GitHub
      release (the standing case: 1.3.0 installed, v1.2.0 latest) it shows
      "up to date" — no network error, no download button
- [ ] A newer release (or a test tag) shows **Download & Install**, not "up to
      date"
- [ ] **Download & Install** shows a progress bar, then "installed. Restart to
      finish."
- [ ] **Restart Now** quits and relaunches the new version via LaunchServices
      (tabs/Spaces restored, as after a normal quit) — the detached helper
      waits for this process to exit first
- [ ] A release with a non-SemVer tag (or no `.zip` asset) fails gracefully:
      an orange message, never a crash
- [ ] Offline: the check fails gracefully with the error message, and
      **Check for Updates** re-runs
- [ ] (added 2026-11-10) A real update still installs with the bundle checks
      in place, and `ls -a /Applications | grep previous` shows nothing after.
- [ ] (added 2026-11-10) A release whose zip holds a different or damaged app
      shows "The update was not installed: …" and `/Applications/Chord.app` is
      unchanged.

**Development note:** the pipeline was verified live against the real
`Chord.zip` into a temporary directory (not `/Applications`). The update path
replaces the app in `/Applications`, so testing end-to-end here means publishing
a release — verify by eyeballing that an installed copy newer than the latest
release reports "up to date".

## Background tabs, extension recording, sounds, script errors (2026-11-01, 1.20.0)

- [ ] Fresh profile: Settings → General → Background Tabs shows **Suspend
      tabs you can't see** unchecked. Seven tabs, window in front, idle 5 min:
      no spin (`ps`/Activity Monitor: Chord near idle).
- [ ] Bitwarden (signed out) in a Space, 25 min: `log stream --predicate
      'process == "Chord"' | grep worker` shows one "holding worker" then
      "holding worker … again: still being woken" every 10 min, no "let go".
- [ ] An extension that records the screen (Loom / Awesome Screenshot): the
      pill names it at the bottom of the window; **Stop** ends the recording.
- [ ] An extension with a chime from its offscreen document is heard.
- [ ] Settings → Extensions: an extension that throws shows "N script
      errors"; the popover lists them and **Copy** copies them.
- [ ] Speedometer 3.1 (`?startAutomatically`) runs and scores (≈52 on the
      2026-11-01 Mac).

## Sidebar top and bottom rows, Arc layout (2026-11-01, 1.21.0)

- [ ] Top row: traffic lights, hide-sidebar button right after them, back /
      forward / reload at the right; reload becomes stop while loading.
- [ ] Address field full width below with air above it; empty shows the glass
      and "Search or Enter URL…"; click opens the command bar.
- [ ] Pointing at the field shows extension buttons at its end; a popup or the
      manage panel keeps them; an extension's own shortcut still opens its popup.
- [ ] Bottom row: Downloads (always there; fills while downloading; empty list
      says "No downloads"), Spaces centred, scrolling with many Spaces, + at right.
- [ ] Private window: Downloads at the end of the "Private window" heading.

## Extension pinning (2026-11-04, 1.24.0)

- [x] After updating, every extension already installed is still pinned — the
      address field looks the same.
- [x] Right-click an extension button → Unpin from Address Bar hides it; the …
      panel's Open still runs it (popup from the field's end).
- [x] Pin icon in the … panel and "Show in address bar" in Settings → Extensions
      pin and unpin; the choice survives relaunch.
- [ ] Many pinned extensions never squeeze the address below its minimum; the
      overflow is reachable from the … panel.
- [ ] A newly installed extension starts unpinned.
- [x] Floating sidebar: the … panel stays while the pointer is in it; Open's
      popup stays too; the sidebar hides once both are gone.

## Native messaging pipe leak (2026-11-05, 1.24.1)

- [ ] With Bitwarden (desktop app linked) enabled for a few hours,
      `lsof -p $(pgrep -f Chord.app/Contents/MacOS/Chord) | grep -c PIPE` stays
      small (tens, not thousands), and Check for Updates installs.

## Error page, link destinations, button labels (added 2026-11-10, 1.25.0)

Unticked: written with the code, not walked yet.

- [ ] `https://no-such-host.invalid` shows "Chord can’t find no-such-host.invalid",
      the address field still shows that address, and the tab is titled with
      the host.
- [ ] A local port with nothing on it (`http://127.0.0.1:59999`) shows "can’t
      connect"; **Try Again** retries; `Cmd+R` retries too.
- [ ] `https://expired.badssl.com` shows "This connection is not private", with
      no way to proceed.
- [ ] From a working page, click a link to a dead host: the error page shows,
      Back returns to the working page, and after a successful Try Again the
      error is not in the back list.
- [ ] A failed address is not in History, and after quitting on an error page
      the tab comes back at the failed address, not at `chord-error://`.
- [ ] Offline (Wi-Fi off) still shows the game, not the error page.
- [ ] A link that downloads a file, and a `mailto:` link, leave the page alone.
- [ ] Pointing at a link shows its destination at the bottom-left of the pane;
      it goes when the pointer leaves, on scroll, and on clicking through.
- [ ] The label never blocks a click on a link under it, and shows per pane in
      a split.
- [ ] Links inside an iframe (an embedded post, an ad) show too.
- [ ] Moving the pointer over a page full of links does not raise CPU
      noticeably (Activity Monitor, the WebContent and Chord processes).
- [ ] VoiceOver (Cmd+F5): the trash and x buttons in Settings (Sites, General
      rules, Passwords, Privacy, Bookmarks, Extensions), in Downloads, the
      folder rename pencil and New Folder are read with what they act on.

## Local agents / MCP (added 2026-11-10, 1.26.0)

Unticked: this list was written from ADR 027 and has not been walked yet.

- [ ] Fresh profile: Settings → Agents has **Allow local agents (MCP)** off, and
      no socket exists at `~/Library/Application Support/Chord/MCP/chord.sock`.
- [ ] Switch it on with every Space Off: the Claude Code command connects, and
      `list_spaces` returns nothing.
- [ ] Set one Space to Read: `list_tabs` shows only that Space's tabs;
      `read_page` returns text between BEGIN/END markers; a tab id from another
      Space is answered like a tab that does not exist.
- [ ] A private window's tabs never appear, whatever the settings.
- [ ] `read_page` on an unloaded (lazily restored) tab reports it and does not
      load it. `screenshot` works for a pane on screen only.
- [ ] While connected, every window shows the agent pill; **Disconnect** drops
      the agent; the pill lingers about 5 s after it goes.
- [ ] Read Space: `click` is refused and the refusal names the setting.
- [ ] Read & Act Space: `open_url`, `navigate`, `switch_tab`, `close_tab`,
      `list_elements`, `click`, `type`, `scroll`, `wait_for` all work on a
      plain page, and the pill says what the agent last did.
- [ ] `type` into a password field is refused without a sheet.
- [ ] A sign-in submit, a non-search POST form, and a button labelled "Delete"
      each raise the sheet with Deny as the default; Deny refuses the action.
- [ ] `eval_js` is refused until **Let agents run JavaScript** is on; then the
      sheet shows the whole script on every run; "Allow on <site> Until Quit"
      stops the asking for that site, and turning the switch off clears it.
- [ ] In `eval_js`, `document.cookie` reads empty and `localStorage` throws; a
      run is refused while a password field has a value.
- [ ] `ls -ld` shows the `MCP` directory at `drwx------` and the socket at
      `srw-------`. A dev build's `--mcp-stdio` helper is refused by the
      installed app.
- [ ] Quit Chord with an agent connected, relaunch: the stale socket is
      replaced and the agent can reconnect.

## 2026-11-12 batch: c1k and gn0 work (branch `feat/c1k-gn0`, unreleased)

Unticked: written with the code, not walked yet.

### VoiceOver actions on tab rows (gn0.9)

- [ ] VoiceOver on (Cmd+F5), cursor on a tab row that is not selected: the
      Actions menu (VO+Cmd+Space) offers **Close Tab**, and it closes that tab
      without selecting it.
- [ ] A tab playing audio also offers **Mute Tab**; a muted one **Unmute Tab**;
      one with a sleep timer **Cancel Sleep Timer**.
- [ ] A favourite tile offers **Remove from Favourites**, mute and **Close Tab**.
- [ ] Without VoiceOver nothing looks different: the x still shows only on
      hover, and click, drag-to-split and the context menu behave as before.
## Import from Arc (added 2026-10-25)

Arc's `StorableSidebar.json` is undocumented and changes between builds, so
this check runs against a **copy** of a real Arc data folder — never the live
one, and never with Arc running.

- [ ] `File ▸ Import from Arc…` opens a picker that accepts a folder or
      `StorableSidebar.json`; choosing `~/Library/Application Support/Arc`
      finds the file
- [ ] The dry-run alert lists each Arc Space with its pinned / favourite /
      folder counts **before** anything is written
- [ ] Cancel, and closing the panel, leave the profile exactly as it was
- [ ] Import creates one Chord Space per Arc Space, with the same names and
      every Arc Pinned tab in the **Pinned** section, homed at its Arc URL
- [ ] Arc top apps appear in the **favourites** grid (not in Pinned)
- [ ] A nested Arc folder appears as one flat folder named `Parent / Child`,
      and its tabs are inside it
- [ ] An empty Arc folder still exists after import
- [ ] Importing the same folder again reports "Nothing new to import" and
      leaves the Space/tab counts unchanged — no twin Spaces or tabs
- [ ] An existing Chord Space of the same name (any capitalisation) is reused,
      not duplicated
- [ ] `arc://`, `chrome-extension://`, `file:`, `javascript:` and `data:`
      items are absent, and the alert says how many were skipped
- [ ] A corrupt or unrelated `.json` shows "Not an Arc sidebar" and writes
      nothing (no partial Space, pin, or favourite)
- [ ] The menu item is disabled in a private window (`Cmd+Shift+N`)
- [ ] The archive list is unchanged after an import

## Import passwords from a Chromium browser (added 2026-10-25)

Use a **throwaway Chrome profile**, never your main one. Create and use it with:

```bash
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --user-data-dir=/tmp/chord-passwords-smoke
```

Sign in somewhere that offers to save a password (a throwaway account on a real
site is fine), then quit Chrome so its `Login Data` is settled. The database is
only read, never changed — but the Keychain prompt and the delete step are easier
to reason about with a profile you can throw away.

- [ ] `File ▸ Import Passwords…` opens a picker that accepts a file; choosing
      `/tmp/chord-passwords-smoke/Default/Login Data` asks **"Which browser saved
      these passwords?"** (the path is not a standard Chrome folder); choose
      Google Chrome, and the dry run names Google Chrome / Default
- [ ] macOS asks for access to **Chrome Safe Storage**; **Always Allow** lets the
      import proceed, and **Deny** shows "Could not read the browser's encryption
      key" and imports nothing
- [ ] The dry-run alert names the browser and profile and shows counts for
      imported / username-only / already present / skipped / undecryptable
- [ ] **Cancel** leaves Settings → Passwords exactly as it was
- [ ] Confirming shows a toast; the imported logins appear in Settings →
      Passwords, and **Reveal** (after Touch ID) shows the exact saved password
- [ ] The imported login fills on the exact HTTPS origin, and not on a
      look-alike host, a subdomain, or plain HTTP
- [ ] Importing the same file again reports those logins as already present and
      does not overwrite a password changed in Chord since the first import
- [ ] A profile containing a `file:`, `javascript:`, `chrome-extension:`, or
      plain-`http` login has those rows absent from the vault, and the dry run
      counts them as skipped
- [ ] A login saved with a username and **no** password appears in Settings with
      no password stored (no Keychain item is created)
- [ ] A profile with a missing Safe Storage item is a clear error, not a partial
      import; after any failure Settings is unchanged
- [ ] The menu item is disabled in a private window (`Cmd+Shift+N`)
- [ ] No temporary copy survives: `find "$TMPDIR" -maxdepth 1 -name
      'chord-password-import-*'` prints nothing after both a successful and a
      failed import
- [ ] No path logs a password, key, or ciphertext: search Console for
      `Chord`/`passwords` around the import and find only ordinary UI messages
- [ ] Delete the throwaway profile when done:
      `rm -rf /tmp/chord-passwords-smoke` (Chrome may recreate it if it is still
      running)

## Address at rest (added 2026-10-25)

The sidebar row and the (hidden) window title show the registrable domain — the
part a look-alike cannot register under — instead of the page title. The page
title comes back under the pointer. Display only: history, sessions, and the
command bar keep the real title.

- [ ] A normal https page (`https://www.cloudflare.com/…`) shows `www.` dim and
      `cloudflare.com` in ink; the row is not the page title at rest
- [ ] Hovering that row crossfades to the real page title **in place** — the
      favicon, row height, close button, and every row below it stay put
- [ ] Moving the pointer away crossfades back to the address
- [ ] The selected tab also shows its address at rest; selecting it does not
      reveal the title (hover does)
- [ ] Mission Control / the screen-share picker label the window
      `Chord — cloudflare.com`, not the page title or the subdomain
- [ ] `http://example.com` shows an open-lock "Not secure" marker (tooltip and
      VoiceOver say "Not secure"); the same site over https does not
- [ ] `https://example.com:8443` keeps `:8443`; `https://example.com:443` and
      `http://example.com:80` do not show a port
- [ ] `https://a.b.co.uk` shows `a.` dim and `b.co.uk` in ink (not `co.uk` in
      ink); `https://user.github.io` is a site of its own
- [ ] A punycode look-alike (`https://xn--80ak6aa92e.com`) still reads
      `xn--80ak6aa92e.com`; it never renders as `аррӏе.com`
- [ ] A legitimate IDN (`https://xn--wgv71a119e.jp`, 日本語.jp) renders in
      Unicode; one with a Latin-confusable script stays punycode
- [ ] An IP literal keeps its address (`https://127.0.0.1:8080` → `127.0.0.1`
      and `:8080`), as does `localhost`
- [ ] A `file://` tab shows its file name; `about:blank` and extension pages
      still show their own title
- [ ] Right-click → **Rename Tab…** and the custom name still shows at rest
- [ ] Reduce Motion: the hover crossfade is near-instant and nothing moves
## Sleeping tabs (added 2026-10-25)

A tab left alone gives its page back while keeping its row, title, favicon,
scroll position, and back/forward history. Design note:
`docs/design/tab-sleep.md`. The automatic rule is 30 minutes; **Sleep Tab Now** in
a row's right-click menu is there so this can be checked without waiting.

- [ ] Open three pages in one Space, then right-click the second → **Sleep Tab
      Now**: the row dims and shows a `zzz`, stays in place, and the tab is not
      selected
- [ ] Select it: the card shows the sleeping placeholder (thumbnail or favicon +
      title) for a moment, then the page comes back **at the same URL, scrolled
      where you left it**, with **Back** still working — not the site's home page
- [ ] Scroll a page, sleep it, wake it: the scroll position is the same (this is
      `interactionState`, not a reload)
- [ ] Type a few words into a page's search box, leave it, right-click → **Sleep
      Tab Now**: nothing happens (a page holding unsent text never sleeps)
- [ ] Play audio in a background tab: it never sleeps, however long it is idle
- [ ] The tab on screen can never be slept (the menu item is disabled); neither
      can a favourite or Pinned tab
- [ ] Private window: **Sleep Tab Now** is disabled, and a private tab is never
      slept by the timer either
- [ ] Quit and relaunch with a slept tab in the sidebar: it comes back slept
      (`zzz`, still no page), and clicking it restores as above
- [ ] Settings → General → **Put idle tabs to sleep** off: no new sleeps. Back
      on: the next pass sleeps idle tabs again
- [ ] The archive still works: a tab that was *never opened this session* is
      archived normally after the archive window, while a tab that was opened
      and slept is still in the sidebar

### Memory, measured 2026-10-25

Ten real pages through the E2E harness, before/after sleeping nine of them
(`footprint -p` for the app and every WebKit XPC service):

| State | Live views | WebKit processes | Total footprint |
|---|---|---|---|
| 10 tabs open | 10 | 12 | **172 MB** |
| 9 asleep, 1 on screen | 1 | 3 | **54 MB** |
| 8 asleep, 2 woken | 2 | 4 | **67 MB** |

~13 MB per page for trivial local pages (no JS, no images); a real site costs
more. Reproduce with the disabled suite:
`swift test --package-path Packages --filter SleepFootprintMeasure` (delete the
`.disabled` first, and check `ps -Ao comm | grep -i WebKit` shows nothing else
using WebKit). In the app, `scripts/soak.sh`'s `total_mb` helper sums the same
processes: open ten tabs, let them settle, sample, sleep nine by hand, sample
again.
## Chrome API shims — `chrome.offscreen` + `chrome.privacy` (899.18, added 2026-10-25)

WebKit has no `chrome.offscreen` and no `chrome.privacy` (measured: `docs/notes/webkit-ext-api-probe.md`),
so Chord prepends `chord-shim.js` to an installed extension and answers it over
native messaging. Automated coverage: `ExtensionShimInjectionTests` (12),
`ExtensionMessageRouterTests` (17), `ExtensionOffscreenTests` (7),
`ExtensionShimLiveTests` (5). The rest needs a human and a real extension.

Preparation — pick an MV3 password manager. Bitwarden's `.crx`/`.xpi` is the
reference case (it is the extension that dies on `chrome.offscreen`).

- [ ] Install it (**Settings → Extensions → Add Extension…**), then look inside
      `~/Library/Application Support/Chord/Extensions/<slug>/`: `chord-shim.js`
      is there, the worker's first line is `/* chord-shim:begin <fp> */`, and
      `manifest.json` has `nativeMessaging` in `permissions`
- [ ] `<slug>.chord-added` sits **beside** the folder (not inside it) and lists
      `nativeMessaging` — that is what the UI must subtract when it shows what
      the extension asked for
- [ ] Install the **same** bundle twice, then check the worker file: exactly
      **one** `chord-shim:begin` line, no stacked copy; `<slug>.chord-added` is
      rewritten, not duplicated
- [ ] Enable it, quit, relaunch: still enabled, still one shim block, and no
      second hidden document (watch Memory/Activity Monitor: one extension
      content process per Space, as before)

The unlock/autofill path — the reason this ticket exists:

- [ ] Enabling starts the worker: the popup opens (not "the menu had trouble
      loading"), the vault asks for the master password
- [ ] Unlock with the **master password** → the item list renders
- [ ] On a real login page, the inline autofill menu appears and a click fills
      both fields; submitting signs in
- [ ] **No document window, tab, or sidebar item appears** at any point — the
      offscreen document is invisible by construction
- [ ] Lock the vault, unlock again, autofill again (the offscreen document's
      close/recreate path is what this exercises)
- [ ] Disabling the extension while its vault is unlocked leaves **no** running
      hidden page (Activity Monitor: the extension's content process goes away
      with the rest of the Space's extensions)
- [ ] Uninstalling it removes the folder, `<slug>.chord-added`, and any offscreen
      document

Expected refusals (not bugs):

- [ ] Bitwarden's **"unlock with Touch ID / desktop app"** fails: that is
      `chrome.runtime.connectNative("com.8bit.bitwarden")`, and Chord only
      answers the app id `chord`. The error should name the id it refused
- [ ] An extension that reads `chrome.privacy.chord.contentBlockingEnabled`
      gets `{value: true}`; any `set` is refused (`read_only`), and a read of a
      standard Chrome pref (`chrome.privacy.network.…`) is `undefined` — Chord
      does not invent settings it cannot change
- [ ] An extension with no worker/content scripts is untouched by the install
      (no `chord-shim.js` in its folder)

Regression — extensions that were fine before must stay fine:

- [ ] AdBlock and Enhancer for YouTube still install, enable, prompt for host
      access, and show their toolbar buttons (the shim adds a permission; it
      must not change what those extensions see)
- [ ] A content script on a page still runs (the shim is prepended to it), and
      `chrome.offscreen` stays **undefined** in the content-script world — it
      cannot reach the app there

### Sidebar follows the system text size (gn0.10)

- [ ] At the default text size nothing moved: rows are 30 pt, titles 12 pt,
      favourites and the address field look as in 1.26.0.
- [ ] System Settings → Accessibility → Display → Text size, moved to the
      largest setting: sidebar titles, row heights, favicons, the address
      field and the command bar grow together; nothing clips or overlaps.
      **If nothing changes, macOS is not passing the setting to Chord** (see
      CHECKPOINT) and the bead reopens.
- [ ] Smallest setting: the same, shrunk; rows stay readable.
- [ ] Scrolling a long tab list is as smooth as before.

### First-run welcome (gn0.6)

Needs an empty profile. **Do not run `scripts/reset-data.sh` on your everyday
profile**: it wipes everything. Use a spare macOS user account, or back up
`~/Library/Application Support/Chord` first.

- [ ] First launch on an empty profile: after the window paints, the
      **Welcome to Chord** sheet appears once.
- [ ] **Make Default** raises the macOS confirmation; after confirming, the row
      shows a tick.
- [ ] **Edit Space…** closes the welcome and opens the Space editor.
- [ ] **Get Started** (or Return) closes it. Quit and relaunch: it does not
      come back, with or without tabs open.
- [ ] Your everyday profile, updating to this build: the sheet never appears.
- [ ] A private window never shows it.

### Indonesian (gn0.7)

Run one build in Indonesian without changing the system language:
`open -n <Chord.app> --args -AppleLanguages '(id)'` (quit Chord first).

- [ ] Menus, the sidebar's context menus, Settings (all eight sections, the
      search field and its results), History, Downloads and the welcome sheet
      read in Indonesian.
- [ ] Nothing clips or wraps badly in Settings, the sidebar or the sheets.
- [ ] Strings with a number or a name fill it in ("5 Menit", "Buka <name>").
- [ ] In English nothing changed.
- [ ] Known to stay English for now (bead `gn0.12`): import dry-run summaries,
      some toasts, the error page and the offline game, macOS permission
      prompts.

### Suspend only while hidden (c1k.16, experimental, off by default)

- [ ] Settings → General → Background Tabs has a second checkbox, **Suspend
      them only while Chord is hidden or minimized (experimental)**, off, and
      greyed out when the first checkbox is on.
- [ ] `scripts/perf-hidden.sh 900` on a Release build with the TABSET tabs,
      once with it off and once on. With it on: hidden and minimized total CPU
      falls well below the off run (aim: within ~2x of Safari's ~4 ms/s), and
      in both "front after" phases the window process stays under ~30
      wakeups/s. Hundreds there means the display-link spin: leave it off and
      record that.
- [ ] With it on, music in a background tab keeps playing through Cmd-H, and a
      chat tab reconnects after Chord comes back.

### Sidebar keyboard navigation (gn0.11)

Needs System Settings → Keyboard → **Keyboard navigation** on, so Tab moves
focus between controls.

- [ ] Tab reaches the sidebar's tab list. Down and Up move a ring from row to
      row (Pinned rows, open folders' tabs, then the rest) without switching
      tab or loading anything.
- [ ] Return (or Space) selects the ringed row; Delete closes it and the ring
      moves to the next row; Esc removes the ring.
- [ ] Clicking a row, dragging one to split, and typing in a page are all
      unchanged; the ring never appears from mouse use alone.
