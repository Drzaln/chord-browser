# Design — cross-device sync

**Status: accepted (2026-12-12).** Implementation is tracked by
`webkit-arc-like-browser-2c0`. This document is the implementation contract;
update it when a decision changes.

**Epic:** `webkit-arc-like-browser-2c0`
**ADR:** `docs/adr/029-cross-device-sync.md`

## 1. Why this exists

Chord is macOS-only and single-profile, and the original spec ruled out
cross-device sync. ADR 029 removed that non-goal on 2026-12-12. Two Macs are
still normal, and the mergeable part of Chord is small: the sidebar (Spaces,
folders, pinned/favourite tabs) and history. Mihon shipped the same idea without
a server: one encrypted pack, a timestamp per field, last-write-wins with
tombstones, exchanged by file or a direct socket.

The browser adds a hard boundary. Chord can merge records it owns. It cannot
merge a WebKit session: cookies, localStorage, IndexedDB, cache, service workers
and `WKWebsiteDataStore` are opaque, per-Space stores. Copying them is a security
decision and is explicitly out of scope.

## 2. Goals and non-goals

### Goals

- Two or more Macs converge on non-private Spaces, folders, pinned/favourite
  tabs and history.
- No account, no server, no telemetry. The user carries one key.
- Repeated syncs are idempotent. Deletes do not resurrect. A stale pack cannot
  beat a newer edit.
- Wrong key, tampered pack, corrupt state and a newer pack version fail without
  damaging local data.
- The engine is testable without WebKit and without a second Mac.

### Non-goals (permanent in v1)

- Cookies, sessions, localStorage, IndexedDB, service workers, cache.
- Credentials, password-vault metadata or Keychain items.
- Settings, site permissions, extension enablement/bundles, downloads.
- Ephemeral/open-tab session sync. Pinned tabs are sidebar data; loose tabs stay
  device-local.
- iOS, Windows, Linux, or a hosted Chord account.
- Real-time collaboration or background push. Sync happens on demand/launch.

### Deferred, not rejected

- Bookmarks JSON, archived tabs, split-pane layout, QR pairing, always-on helper.
  See §16 and Horizon 2 bead `webkit-arc-like-browser-2c0.9`.

## 3. What syncs

| Chord data | Sync? | Key | Notes |
|---|---|---|---|
| Space name/icon/gradient/order | Yes | Space UUID | Never sync `dataStoreID`; generate locally on apply. Exclude private Spaces. |
| Space existence | Yes | Space UUID | Tombstone deletes the Space and its synced children. |
| Folder name/order/collapsed | Yes | Folder UUID | A folder delete detaches its tabs, matching `TabStore.deleteFolder`. |
| Pinned/favourite tabs | Yes | Tab UUID | Single-pane only in v1. Sync URL, title, custom title, kind, order, home URL, folder. |
| Ephemeral tabs | No | — | Device session. Never serialise. |
| Split tabs | No in v1 | — | Skip and log once. Do not tombstone a split tab merely because it was skipped. |
| History | Yes | Space UUID + URL | Title, lastVisitedAt, visitCount. Per-Space. |
| History clear | Yes | `all` or Space UUID | Wall-clock watermark, not an HLC value. |
| Bookmarks | Deferred | Bookmark UUID | Stable UUIDs already exist; no UI yet. |
| Archived tabs | Deferred | Archived tab UUID | Sweep trim makes delete semantics noisy. |
| Site overrides, routing, UA rules | Deferred | — | UserDefaults; need a schema first. |
| Site permissions | No | — | Security decision per device (ADR 014). |
| Credentials / vault | No | — | ADR 016. |
| Window layout, zoom, settings | No | — | Machine-local. |
| Extension files/enablement | No | — | Per-device install. |

Chord's placement names matter here: `.pinned` is the **Favourites** grid at the
top of the sidebar; `.bookmarked` is the **Pinned** section below it;
`.ephemeral` is a loose tab and is never synced.

## 4. Package layout and boundaries

```
Packages/Sources/
  ChordCrypto/        add SyncPackCipher (AES-GCM + key derivation; the
                      CryptoKit boundary already lives here — ADR 017)
  ChordSync/          new, pure: pack models, record keys, HLC, merge planner,
                      frame codec. Foundation + Compression + ChordCore +
                      ChordCrypto only.
  ChordSecrets/       add SyncKeyStore (generic-password Keychain item)
  ChordPersistence/   no schema change in v1; add a history merge upsert if the
                      existing protocol has no exact setter
  ChordStore/         snapshot provider, applier, coordinator, state file;
                      TabStore+Sync.swift is the only MainActor apply surface
  ChordUI/            Settings → Sync, file import/export, key dialogs
```

Data flow:

```
TabStore + history repo
        │ snapshot
        ▼
refresh(state) ──► SyncPack ──► gzip ──► AES-GCM ──► file / socket
        ▲                                                │
        │                                                ▼
   save state ◄── apply winners ◄── merge(state, peer pack) ◄── decrypt
        │
        └── TabStore mutations (main actor) / history repo
```

Rules:

- `ChordSync` imports no GRDB, WebKit, AppKit, SwiftUI, Security or CryptoKit.
  Crypto is a small API in `ChordCrypto`; secret storage is in `ChordSecrets`.
- Suggested files: `SyncModels.swift`, `SyncClock.swift`, `SyncMerge.swift`,
  `SyncWire.swift`, `SyncState.swift` in `ChordSync`;
  `SyncPackCipher.swift` in `ChordCrypto`; `SyncKeyStore.swift` in
  `ChordSecrets`; `SyncSnapshot.swift`, `SyncCoordinator.swift`,
  `TabStore+Sync.swift` in `ChordStore`; `SyncSettings.swift` in `ChordUI`.
- Models in `ChordCore` stay the in-memory shape. Sync has its own versioned
  `Codable` records, not persisted app models (BROWSER_SPEC §7.2).
- `TabStore` stays the sole in-memory owner. The applier runs on the main actor
  through store methods; it must never write tabs/spaces behind the store.
- History has no in-memory store; its repository can be written directly, but
  the coordinator still owns merge ordering and state advancement.

Add to `Packages/Package.swift`: a `ChordSync` product/target, its test target,
and `ChordSync` dependencies on `ChordCore`/`ChordCrypto`. Add `ChordSecrets`
and `ChordSync` to `ChordStore`; `ChordUI` gets `ChordSync` only for models/types
it must display.

## 5. Identity, keys and device state

### Device

- `deviceID`: random UUID string, stored in `UserDefaults` under
  `sync.deviceID`. Never reset except by deleting all sync state.
- `deviceName`: `Host.current().localizedName` fallback to "Mac", sent in the
  pack (encrypted). Do not use it as an identity.
- No device registry, no approval list in v1. Possession of the key is the
  credential.

### Sync key

- 16 random bytes from `SecRandomCopyBytes`/`CryptoKit`, base64url without
  padding, minimum 16 characters when entered.
- Stored in Keychain via `ChordSecrets.SyncKeyStore`:
  - service `com.rizal.chord.sync`
  - account `sync-key`
  - `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` — never iCloud Keychain.
- Never in SQLite, UserDefaults, state JSON, logs or a SwiftUI `@State` that
  outlives the dialog. Clipboard copy is explicit and user-initiated.
- Changing/clearing the key deletes `state.json` and forces a fresh baseline.
  Warn: every device must enter the new key; old packs cannot be read.

### Key derivation and pack cipher

- `SyncPackCipher` in `ChordCrypto`:
  - key = SHA-256(UTF-8 `"chord-sync-v1"` + user key)
  - AES-256-GCM, 12-byte random nonce, 128-bit tag
  - output = ASCII magic `CHSYNC01` + nonce + ciphertext+tag
- No password stretching: the key is generated random, not human-chosen. If a
  user-entered passphrase is ever allowed, add Argon2/PBKDF2 and version it.
- Max plaintext/compressed pack 64 MB; reject before decrypt/allocate. After
  decompression, cap the output at the same 64 MB (a gzip bomb must not allocate
  unbounded memory); reject a truncated/oversized stream.

## 6. Pack and record model

```swift
struct SyncPack: Codable, Sendable {
    var version: Int          // 1
    var deviceID: String
    var deviceName: String
    var exportedAt: Int64     // wall-clock ms, informational only
    var records: [SyncRecord]
}

struct SyncRecord: Codable, Sendable {
    var entity: String
    var key: String
    var field: String
    var value: String?        // nil = tombstone
    var timestamp: Int64      // HLC, not wall time
    var deviceID: String
}
```

`recordKey` = `entity + SEP + key + SEP + field`, where `SEP` is U+001F (the
same control-character separator Mihon uses; URLs contain most printable
characters).

**Value encoding.** Everything is a string:

- boolean: `"1"` / `"0"`
- number/date/HLC: decimal string
- nullable string (`homeURL`, `folder`, `customTitle`, page title): `""` means
  "none"; `nil` is reserved for a tombstone
- `exists`: `"1"` while the entity belongs to the synced set; `nil` when it was
  deleted
- gradients keep the existing comma-separated hex representation

`SyncRecord.value == nil` is the only tombstone. Do not overload empty strings.

### Pack contents

The pack is self-contained: records carry every field needed to reconstruct a
Space, folder or tab. There is no separate `mangas`/`chapters` metadata list like
Mihon; Chord's entities are few and their fields are records. A pack with an
unknown `entity` or `field` is ignored field-by-field, and the whole pack is
accepted if `version <= current`.

## 7. Clock and merge

### Hybrid logical clock

```swift
struct SyncClock {
    var value: Int64 = 0
    mutating func next() -> Int64 {
        let wall = Int64(Date().timeIntervalSince1970 * 1000) << 20
        value = max(wall, value + 1)
        return value
    }
    mutating func observe(_ peer: Int64) { value = max(value, peer) }
}
```

20 low bits leave room for ~1M logical increments per millisecond. The value is
a total order, not a date; never display it as one.

### Winner rule

```
wins(peer, local):
  if peer.timestamp != local.timestamp:
      return peer.timestamp > local.timestamp
  return peer.deviceID > local.deviceID
```

Special cases:

- History `lastVisitedAt`: the newer wall-clock visit wins the title/date even
  if its HLC record is older; tie by deviceID. `visitCount` is `max`.
- `history_clear`: value is wall-clock millis. Apply deletes rows whose
  `lastVisitedAt <= clearedAt`. A later visit survives.
- A newer tombstone beats an older value. A newer value beats an older tombstone
  (deleted then re-created is a real re-creation).

### First sync and `stampNewAsOld`

On import, local values that have never been in state get timestamp `0`, so the
incoming pack wins initial conflicts (the Mihon rule). On export, a never-synced
local value gets a real timestamp. Consequence: pairing two populated Macs is
deterministic but not "newest wall-clock wins"; the first pack seeds conflicts.
Document this; do not pretend it is a full CRDT.

### Merge algorithm

1. Load state (`records` + `lastTimestamp`).
2. Build local snapshot from TabStore/repositories.
3. `refresh`: for every snapshot value, if state has no record or the value
   differs, create a record with `clock.next()`; if this is an import and the
   record is new, use `0`.
4. For state records whose entity is supported but absent from the snapshot,
   create a tombstone when the entity is known to be deleted (see §8); do not
   tombstone something merely because it was skipped or never watched. When a
   Space tombstone is created, drop that Space's child records instead of
   emitting a tombstone per tab/folder: the Space key is the cascade root.
5. For each pack record, call `clock.observe(record.timestamp)`, ignore
   unsupported entity/field, then put it in the local map if it wins.
6. Apply only winners to the app (idempotent), then save the merged state. If
   apply throws, do not advance `state.json`; a retry can re-apply.
7. Return counts for the UI (applied/changed, not "records scanned").

The merge planner is pure and returns a plan; the applier is the only side-effect
layer. Tests must show `merge(merge(state, A), A) == merge(state, A)` and that
arrival order of the same record set does not change the winner.

## 8. Entity rules and tombstones

### Space

Fields: `exists`, `name`, `icon`, `gradient`, `sort`.

- Snapshot only non-private Spaces. Private Spaces never enter state.
- Apply create: `Space(id: remoteID, dataStoreID: fresh UUID, ...)`, then create
  its `WKWebsiteDataStore` lazily through the existing engine path. Never copy
  the remote `dataStoreID`.
- Apply update: name/icon/gradient/sort. Normalise `sort` after all applies.
- Tombstone: delete the Space and its synced children. Child records are not
  individually tombstoned; the Space key is the cascade root.
- If a child record wins after its Space tombstone, skip it. On the next pack,
  the Space tombstone wins again.
- **Never leave zero visible Spaces.** `TabStore.deleteSpace(_:in:)` refuses to
  delete the last one. The sync applier needs a dedicated variant: if the
  tombstone would remove the last visible Space, create a fresh local default
  Space first (new UUID, new `dataStoreID`), then delete the old one. Log it;
  do not silently keep the deleted Space. This path is deliberately separate
  from the user-facing delete, which keeps its confirmation and last-Space guard.
- Deletion also has to re-home each `WindowState`; use the existing
  `reconcileWindows(excluding:)` and `selectSpace` behaviour rather than
  editing windows from the sync layer.

### Folder

Fields: `exists`, `space`, `name`, `sort`, `collapsed`.

- Apply create/update; deleting a folder detaches its tabs (`folder = ""` on
  each tab, matching `TabStore.deleteFolder`), then removes the folder.
- If the parent Space is tombstoned or absent, skip.

### Tab (pinned / bookmarked only)

Fields: `exists`, `space`, `kind` (`pinned` | `bookmarked`), `order`, `homeURL`,
`folder`, `url`, `title`, `customTitle`.

- Single-pane only in v1. A split tab is skipped, not tombstoned. Keep its last
  synced remote copy; log once per run. Split support is Horizon 2.
- `homeURL` is required for `.bookmarked`; `""` for a favourite without one.
- Apply create: create the tab with the remote UUID in the target Space, one
  pane with `url`/`title`, placement and folder. If the folder is missing, leave
  it loose.
- Apply update: URL/title/kind/order/folder/customTitle. A custom title of `""`
  clears the local rename.
- Closing or unpinning a synced tab removes it from the snapshot and emits
  `exists = nil`, so the other Mac closes its copy. This is the v1 decision:
  "removing a synced pinned tab removes it everywhere." It is not an
  auto-merge; it is a sidebar set.
- If the parent Space is tombstoned, skip; the Space delete closes its tabs.
- Normalise `order` per (Space, kind, folder) after apply, sorted by `order`,
  then UUID. Both sides run the same comparator, so the result converges; the
  next snapshot may emit the normalised orders once.
- Normalise Space `sort` by `sort`, then UUID, and folder `sort` by `sort`, then
  UUID. Do not use names as tiebreaks: names are editable and not unique.

### History

Fields: `exists`, `title`, `lastVisitedAt`, `visitCount`.

- Key: Space UUID + U+001F + URL string. One row per (Space, URL), matching the
  table's unique key.
- Merge: newer `lastVisitedAt` wins title/date; `visitCount = max`. Do not sum.
- Apply needs an exact upsert that sets `lastVisitedAt`/`visitCount` without
  incrementing. If `HistoryRepository` lacks it, add
  `upsertMergedVisit(url:title:spaceID:lastVisitedAt:visitCount:)` to the
  protocol and SQLite implementation; give test doubles a default no-op only if
  they do not exercise history.
- Individual delete: tombstone `exists`; applier deletes the row by
  `(spaceID, url)`. Add `deleteHistory(url:spaceID:)` (or an equivalent exact
  lookup) to `HistoryRepository`/SQLite if the existing id-based delete is not
  enough. Do not delete by title or by a stale in-memory id.
- Clear all / clear Space: `history_clear` records, not thousands of tombstones.
  - key `all` or Space UUID
  - field `clearedAt` (wall-clock millis)
  - snapshot skips rows at/below the applicable watermark
  - apply deletes rows at/below it; a later visit survives
  - a clear record never expires; keep the latest one
- The Settings "Clear Browsing Data" path writes the watermark **before** the
  repository delete, so a crash cannot clear locally without leaving a marker.
  The History window's "Clear All History" writes the per-Space marker.

## 9. Snapshot and apply

### Snapshot

`SyncSnapshotProvider` lives in `ChordStore`. It reads the in-memory models
(Spaces/folders/tabs) on the main actor, and reads history through the async
repository off the main actor. It returns plain records, not database rows, and
must be cheap enough to run on every sync: Spaces/folders/tabs are small;
history is capped to rows changed since the last watermark and can be read in one
query. Do not load page content, favicons, interactionState or WebKit data.

Snapshot must also return:

- `syncedTabIDs` — pinned/favourite, single-pane
- `skippedSplitTabIDs` — known split tabs, used to avoid a tombstone
- `knownSpaceIDs` / `knownFolderIDs` — to avoid tombstoning a record for an
  entity that was merely never watched
- `historyRows` — candidate rows for this run, not all history forever

### Apply

`TabStore+Sync` exposes a small MainActor API, for example:

```swift
func applySyncPlan(_ plan: SyncApplyPlan) async
```

The plan is computed off-main by the pure engine. Apply order:

1. Space creates/updates
2. Folder creates/updates
3. Tab creates/updates
4. Tab deletes
5. Folder deletes
6. Space deletes
7. Order normalisation
8. History upserts/deletes/watermarks

Rationale: do not create a child under a Space that is being deleted in the same
plan; deletions run after creations, then parents last. Every operation is
idempotent; a missing entity is a log, not a thrown error, so a partial earlier
attempt can be retried.

Do not call `TabStore.save` directly. Use the existing mutation methods plus a
new sync-only create path that accepts a caller-supplied UUID. Apply must not
change the user's active Space, selected tab, focus or window order: create and
update in the background. Only a remote close/delete of a tab that is currently
selected may use the normal close path to choose the next tab. Never open a new
window or bring one forward because of a sync. After apply, let the store's
normal persistence save. For tests, add a flush/wait helper rather than sleeping.

`reconcileWindows(excluding:)` after closing tabs/Spaces, as other mutations do.
Closing a tab that another window is showing must use the normal close path.
Apply updates the model; it must not force-load a page in the background. A
remote tab URL change loads when that tab is next selected, like any other model
restore, so sync does not manufacture history or network traffic for pages the
user is not looking at.

### State advancement

- Save state only after the applier reports success.
- If the app crashes mid-apply, state remains at the previous generation; the
  next sync re-applies, and idempotence makes that safe.
- Never advance state on a pack that failed authentication, version check or
  size check.
- `state.json` is a cache of what this device has seen. Deleting it is always
  safe: the next sync rebuilds a baseline and re-merges.

## 10. Transports

### v1: file

- Export: `fileExporter`, suggested name
  `chord-sync-yyyy-MM-dd-HH-mm-<device8>.mhsync`.
- Import: `fileImporter` accepting the custom type/data; decrypt, decode, merge.
- UI reports changed/applied counts and a typed error (wrong key, tampered,
  newer version, unreadable).
- File itself is encrypted; the filename leaks only time and device suffix.

### v2: direct

- `NWListener` + `NWBrowser` for Bonjour `_chord-sync._tcp`, or BSD sockets if
  Network.framework gets in the way. Default port `53317`.
- Peer address accepts `host`, `host:port`, a Tailscale MagicDNS name, a 100.x
  address or a LAN IP. Strip `http://`/`https://` and a trailing slash.
- One configured peer per device in the first direct release. Three or more Macs
  can exchange state by file; a direct mesh/peer registry is not in v1.
- Exchange: initiator sends one frame, responder merges then sends one frame
  back. One connection converges both sides. Response is built after merge so it
  includes the responder's view of the winner set.
- Timeouts: 5 s connect, 30 s read. One in-flight sync per device (actor/mutex).
- Listener only while the feature is enabled and the app is running. Enable
  starts it; disable stops it. It never starts before a key exists.
- Auto-sync once on launch when enabled and a peer is configured; failures are
  logged at debug and are not user-visible.
- macOS firewall will prompt for incoming connections. If macOS 15+ local
  network privacy requires it, add `NSLocalNetworkUsageDescription` and the
  Bonjour service key to Info.plist; verify on a clean account. Prefer Tailscale
  for cross-network use; a "Tailscale-only bind" is a follow-up.
- No QR in v1. The key is short enough to paste/AirDrop. A QR prefix can be
  `chord-sync:` later; do not invent a second format now.

## 11. State file, recovery and key rotation

Path: `<Application Support>/Chord/Sync/state.json` (resolve the existing app
support root; do not hardcode `~/Library` in Store).

```json
{"version":1,"deviceID":"...","lastTimestamp":123,"records":[...]}
```

- Atomic write: write `state.json.tmp`, fsync if available, rename.
- Corrupt/unknown version: log, rename to `state.corrupt-<stamp>.json` for
  diagnosis, start empty. Never delete `chord.sqlite`, backups or WebKit data.
- App version downgrade: a state version newer than the app is refused; a pack
  newer than the app is refused with "Update Chord".
- Key change/removal: delete state, stop any listener, clear in-memory caches;
  the next sync is a fresh baseline. Warn the user before doing it.
- If the app is uninstalled, the Keychain item and sync state may remain; the
  existing reset-data script should be checked and documented.

## 12. Security and threat model

**Defends against:** someone on the LAN speaking the protocol without the key;
tampered packs (AEAD tag); the key or pack plaintext appearing in logs, SQLite,
UserDefaults or crash reports; a pack being mistaken for another app's file
(magic + version); an old pack silently overwriting a newer local edit (LWW).

**Does not defend against:** malware running as the user with the key; a
compromised Mac; a user sharing the key with the wrong person; replay of an old
pack onto a *new* device that has never synced (it seeds old data — acceptable
and documented); traffic analysis of file size/timing; a future malicious
"sync peer" that has the key (it can read everything the pack contains). A lost
Mac that still has the key is the same case: rotate the key on every remaining
device; there is no per-device revocation in v1.

Additional rules:

- Listener binds only when enabled. Do not listen on a public interface by
  default beyond the user's LAN/Tailscale; document that the key is the only
  authentication.
- Cap connections/pack size; one sync at a time; close sockets in `defer`.
- Do not log record values, keys, device names in plaintext at info level.
- The state file is not a secret store; it contains browsing history and is
  protected like `chord.sqlite` (FileVault, user account). Packs are always
  encrypted.
- No password vault data is ever serialised. Add a test that scans a pack's
  plaintext for known credential strings and fails if any appear.

## 13. UI and strings

Add a `SettingsSection.sync` ("Sync") with rows:

- **Sync** — enable/disable; explains what syncs and what does not. The copy
  must say plainly: "Syncs Spaces, pinned tabs and history. Does not sync
  logins, cookies, settings or passwords."
- **Sync Key** — set/generate/change/copy; show only a masked status once set.
- **This Mac** — device name; editable display name is optional (identity stays
  the UUID).
- **File** — Export Sync File… / Import Sync File…
- **Direct** (v2) — listen toggle, peer address, Sync Now, last result.
- **Status** — last sync time/result, key fingerprint (optional; do not show the
  key), reset sync data with confirmation.

Rules:

- Every new string goes in `ChordApp/Localizable.xcstrings` with Indonesian.
  Run `scripts/l10n.py sync`, translate, then `scripts/l10n.py check`.
- Add the section/rows to `SettingsCatalog.swift`, `SettingsView.swift`, and
  `SettingsCatalogTests`; search must find "sync".
- Use the existing `toast`/status patterns; do not add a second notification
  system.
- The settings sheet is already a `Window`/sheet; do not create a second window.
- Key dialog text must say: "Anyone with this key can read your synced spaces,
  tabs and history." No marketing language.

## 14. Test plan

### ChordSyncTests

- Cipher: round trip, wrong key, tampered byte, empty/oversized payload, nonce
  uniqueness, key derivation vector pinned.
- Clock: monotonic under a frozen/backwards wall clock; observe future peer.
- Merge: new value, equal timestamps/device tie, tombstone vs value both ways,
  replay/idempotence, out-of-order records, unknown entity/field ignored,
  unsupported version rejected.
- History: newer visit wins title/date, `visitCount` max, clear watermark,
  later visit survives, per-Space isolation.
- Pack: encode/decode, gzip, max size, magic, truncated frame, state round trip.

### ChordStoreTests

- Snapshot/apply for Space, folder, pinned/favourite tab, custom title, order,
  delete, duplicate name, missing parent, split skip, private exclusion.
- History upsert/delete/watermark against an in-memory `ChordDatabase`.
- `TabStore` remains the in-memory owner; selected tab/window reconciliation.
- Apply twice is idempotent; a failed apply leaves state unadvanced.

### ChordE2ETests

- Two real databases and stores; export from A, import into B, export from B,
  import into A; both converge.
- Bidirectional edits, close/unpin, Space delete, clear all history, clear one
  Space, out-of-order packs, clock skew, key rotation, corrupt state, wrong key.
- Direct transport over loopback: one frame each way, responder returns merged.
- No main-thread database calls/assertions in perf budgets; sync off the UI path.

### Manual

`SMOKE.md`: two Macs (one clean), file sync, Tailscale sync, firewall prompt,
wrong key, key change, quit/relaunch, clear history, delete Space, quit while
listening. Record the exact macOS versions and whether local-network prompts
appeared.

### Guard

Run `scripts/feature-guard.py update` after adding tests; the lock must list
every new test. Do not retire an existing test. Update `scripts/feature-guard.lock.json`
with the feature commit.

## 15. Rollout and docs

1. **Done 2026-12-12.** BROWSER_SPEC §1 wording: "Cross-device sync is opt-in,
   zero-server, and limited to the records defined in ADR 029; it never syncs
   WebKit session data (cookies, storage, cache) or credentials." Link
   `docs/design/cross-device-sync.md` from the spec or ADR.
2. Core + crypto + tests.
3. Store snapshot/apply + tests.
4. History + tests.
5. File transport + Settings UI + l10n + guard.
6. Direct transport + tests.
7. E2E, hardening, docs, prepush.
8. Release minor version; CHANGELOG entry in user words (no "CRDT", "HLC",
   "tombstone" in the changelog). Update README, USER_GUIDE, CHECKPOINT,
   SMOKE, BROWSER_SPEC references, `chord-browser-architecture` and
   `chord-browser-maintenance` skills.

Do not ship the feature on by default. The owner turns it on; no network listener
starts before a key exists. Existing profiles must be able to ignore the feature
and behave exactly as today.

## 16. Bead map

Every ID below is prefixed `webkit-arc-like-browser-` in Beads.

| Bead | Work | Depends on | Est. |
|---|---|---|---|
| `2c0` | Epic and scope | — | — |
| `2c0.1` | Accept ADR + amend BROWSER_SPEC | — | 0.5 h |
| `2c0.2` | ChordSync core, cipher, HLC, merge | 2c0.1 | 4 h |
| `2c0.3` | Spaces/folders/pinned tabs snapshot+apply | 2c0.2 | 6 h |
| `2c0.4` | History + clear watermark | 2c0.2, 2c0.3 | 3 h |
| `2c0.5` | File transport + Settings → Sync | 2c0.3, 2c0.4 | 4 h |
| `2c0.6` | Direct Tailscale/LAN | 2c0.5 | 4 h |
| `2c0.7` | E2E, hardening, docs | 2c0.5, 2c0.6 | 4 h |
| `2c0.8` | Optional always-on helper | 2c0.6 | 2 h |
| `2c0.9` | Horizon 2: bookmarks/archive/split | 2c0.7 | 2 h |

## 17. Open questions, to settle before the affected task

1. **First pairing on two populated Macs.** V1 accepts duplicate Spaces/pinned
   tabs. Confirm, or add an "adopt remote" / dedupe-by-name mode before 2c0.3.
2. **Unpin semantics.** V1 closes the other Mac's copy when a synced tab is
   unpinned/closed. Confirm that "pinned tabs are a synced set" is acceptable.
3. **Visit count.** `max` in v1; per-device additive counters would need a
   schema/state change. Confirm undercount is acceptable.
4. **Settings placement.** A new Sync section vs a row in General. The design
   assumes a section; the owner may prefer one row.
5. **Tailscale-only mode.** Bind to the Tailscale interface / reject non-100.x
   peers, or accept any LAN peer with the key? Default plan: any interface, warn.
6. **QR pairing.** Deferred. Do not build until someone asks for a phone/QR flow.

## 18. References

Mihon reference (read, do not port):

- `~/perkodingan/mihonnnn/app/src/main/java/eu/kanade/tachiyomi/data/sync/SyncManager.kt`
- `.../SyncModels.kt`, `SyncCrypto.kt`, `SyncWire.kt`, `SyncServer.kt`,
  `SyncService.kt`, `SyncPreferences.kt`
- Commits `a3a16f09f`, `1c78bc50d`, `a12446fb5` (encrypted file, direct/LAN,
  QR key share).

Chord files this design touches:

- `BROWSER_SPEC.md` §1 (non-goals), §3.2 (data model), §6.5 (no main-thread DB),
  §7.2 (persistence/migrations), §7.4 (feature flags), §7.5 (ADRs)
- `Packages/Sources/ChordPersistence/Schema/Migrations.swift` (v15; no v16 in
  v1 unless history upsert needs a schema change)
- `Packages/Sources/ChordPersistence/SQLiteTabRepository.swift` (wholesale
  delete/reinsert; snapshot, do not observe writes)
- `Packages/Sources/ChordPersistence/SQLiteHistoryRepository.swift`
- `Packages/Sources/ChordStore/TabStore.swift`, `TabStore+Spaces.swift`,
  `TabStore+Folders.swift`, `TabStore+History.swift`
- `Packages/Sources/ChordStore/BookmarksStore.swift` (future JSON)
- `Packages/Sources/ChordSecrets/KeychainSecretStore.swift`
- `Packages/Sources/ChordCrypto/ExtensionSignatureVerifier.swift` (the CryptoKit
  boundary)
- `Packages/Sources/ChordUI/Settings/SettingsCatalog.swift`,
  `SettingsView.swift`, `PrivacyDataSettings.swift`
- `ChordApp/Info.plist` (camera already present; local-network/Bonjour keys may
  be needed for v2)
- ADR 011 (WebKit boundary), ADR 014 (site permissions), ADR 016 (vault),
  ADR 017 (extension signatures), ADR 028 (feature guard)

Doc conventions: `docs/design/password-vault.md` is the model for a long-form
design with "what it is / is not", threat model, code layout, tests and
consequences. Updates to `README.md`, `CHECKPOINT.md`, `docs/USER_GUIDE.md`,
`SMOKE.md`, `BROWSER_SPEC.md` and the project skills ship with the feature, not
after it.
