# 029 — Cross-device sync is an encrypted user-carried pack, not a session sync

**Status:** accepted (2026-12-12). Supersedes BROWSER_SPEC §1's former
no-sync non-goal. Implementation is tracked by epic
`webkit-arc-like-browser-2c0`; the contract is
`docs/design/cross-device-sync.md`.

## Context

BROWSER_SPEC §1 originally ruled out cross-device sync (removed 2026-12-12),
and ADR 016 still excludes it for the password vault. The original reason was
scope, not impossibility: Chord is a macOS-only, single-profile browser whose
important state is a live WebKit session, not a library of records. Two Macs are
still a normal setup, and the useful part of sync — the sidebar and history — is
small enough to merge.

Mihon's sync is the proven reference. It ships an encrypted pack, a timestamp per
field, last-write-wins with tombstones, and exchange by file or direct
LAN/Tailscale socket. None of its code transfers: it is Kotlin/Android over a
mobile library database. The shape does transfer, and this ADR adopts that shape
while rejecting the parts of a browser that cannot be merged.

The load-bearing split is between **user state** and **WebKit session**. Spaces,
folders, pinned tabs, titles and history are records we own; cookies,
localStorage, cache, service workers and `WKWebsiteDataStore` are opaque stores
owned by WebKit. The former can be merged record by record. The latter cannot be
merged at all, and copying them between Macs would be a security decision, not a
sync feature.

## Decision

- **Zero server, zero account.** The user carries a 128-bit key between devices.
  Packs are gzip-compressed JSON sealed with AES-256-GCM; the key lives in the
  Keychain (`ThisDeviceOnly`), never in SQLite, logs or state. Native code is
  Swift; the existing `ChordCrypto` package owns the cipher, `ChordSecrets` owns
  the key item.
- **Scope is the mergeable sidebar and history.** Sync non-private Spaces,
  folders, pinned/favourite tabs (single-pane in v1), and history. Do **not**
  sync ephemeral tabs, cookies/sessions/localStorage, credentials, settings, site
  permissions, extension bundles or downloads. The complete matrix is in
  `docs/design/cross-device-sync.md`.
- **Snapshot-diff, per-field LWW, tombstones.** The sync engine does not parse
  the SQLite file and does not replace it. It snapshots the app's own models,
  diffs against a sidecar state file, and merges records by a hybrid logical
  clock with a device-ID tiebreak. Deletions are `value == nil` tombstones; a
  legitimate empty field is `""`.
- **`TabStore` remains the sole in-memory owner.** Snapshot and apply run through
  the store on the main actor, like every other mutation. The engine is pure and
  testable; only the thin applier touches GRDB/TabStore. A whole-database or
  whole-profile copy is rejected.
- **Delivery order: file first, socket second.** Phase 1 is an encrypted
  `.mhsync` file through `fileExporter`/`fileImporter`. Phase 2 adds direct
  Tailscale/LAN exchange behind the same pack and state. A background daemon is
  not in v1: Chord syncs on launch and on demand; the listener runs only while
  the app is running and the feature is enabled.
- **No WebKit session sync.** Cross-device logins are not promised. Users get
  the sidebar and history, not their cookies.

## Consequences

- BROWSER_SPEC §1 is amended; the design doc and this ADR become the source of
  truth for scope.
- First pairing between two populated Macs can duplicate independently-created
  Spaces or pinned tabs. V1 accepts duplicates and does not auto-merge by name;
  pairing UI says so and the user can clean up. A later pairing mode can adopt a
  remote profile instead.
- Ordering and history counts need explicit rules. Orders are normalised after
  every apply; `visitCount` is `max(local, peer)` rather than a sum, because a
  sum double-counts records that return in every pack. True additive counts need
  per-device counters and are deliberately deferred.
- Deletions need a tombstone store and a history clear-watermark. This is more
  code than "export JSON", and it is the reason a naive file copy is not an
  acceptable alternative.
- The sync state file contains browsing history URLs and titles in plaintext, on
  the same disk as `chord.sqlite`. It is protected by FileVault and the app
  container, not by a second encryption layer. Packs are always encrypted.
- A new surface ships with tests, l10n strings, feature-guard entries, a smoke
  checklist and docs. The main risk is merge semantics, not crypto or sockets.

## Alternatives considered

- **CloudKit / iCloud Drive / a sync server.** Rejected for v1. CloudKit needs
  provisioning and an account; a server is the thing this design is avoiding; a
  user-chosen iCloud Drive folder is a reasonable later transport, but it does
  not change the pack/merge engine.
- **Copy `chord.sqlite` or the whole Application Support directory.** Rejected.
  It clobbers machine-local `dataStoreID`s, window layouts, extension state and
  credentials metadata, and one device's file replaces the other's rather than
  merging.
- **Copy `WKWebsiteDataStore`.** Rejected. There is no merge API, the store is
  opaque, and moving cookies/login state between machines is a security decision
  this feature is not making.
- **Port Mihon's sync package.** Rejected. Kotlin/Android, different data model,
  foreground-service and SAF assumptions. Only the pack shape, clock and merge
  rules carry over.
- **Chrome sync protocol.** Rejected. It requires an account, a server and
  Chrome-specific entity semantics, and Chord is not Chrome.

The implementation contract, entity field lists, conflict matrix, test plan and
task breakdown are in `docs/design/cross-device-sync.md`.
