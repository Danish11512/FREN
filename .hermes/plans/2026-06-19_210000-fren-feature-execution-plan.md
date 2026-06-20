# FREN — Feature Execution Plan with Ingestion Pipeline

**Architecture split:** CRUD half (MVVM + Repository, synchronous) + Ingestion half (Actor Pipeline, async concurrent). Both share Models and Repositories. Each feature is a vertical slice: back (data), middle (logic), front (UI + visuals).

---

## 1. Ingestion Pipeline Architecture (New)

```
                        ┌─────────────────────────┐
                        │    SyncEngine (Actor)    │
                        │                         │
Platform A ──► ConnA ──┤                         │
                        │   withThrowingTaskGroup  │
Platform B ──► ConnB ──┤     { Task { A },        │
                        │       Task { B },       │
Platform C ──► ConnC ──┤       Task { C } }      │
                        │           │             │
                        │           ▼             │
                        │   MergeStream           │
                        │   (dedup + normalize)   │
                        │           │             │
                        │           ▼             │
                        │   BatchWriter            │
                        │   (50 at a time)        │
                        │           │             │
                        └───────────┼─────────────┘
                                    ▼
                            ┌──────────────┐
                            │   GRDB       │
                            │  (repos)     │
                            └──────┬───────┘
                                   │
                                   ▼ ValueObservation
                            ┌──────────────┐
                            │   UI         │
                            │  (SwiftUI)   │
                            └──────────────┘
```

### Key types to add

```
Sources/FRENCore/
  SyncEngine/
    PlatformConnector.swift    ← Actor protocol (one per platform)
    SyncEngine.swift           ← Orchestrator actor
    MergePolicy.swift          ← Dedup + conflict resolution
    Normalizer.swift           ← Raw platform data → Activity/Interaction
    BatchWriter.swift          ← Chunked DB writes
```

### Connector actor contract

```swift
actor TwitterConnector: PlatformConnector {
    nonisolated let platform: Platform = .twitter
    var accessToken: String?
    var rateLimitRemaining: Int
    var cursor: String?

    func fetchUpdates() async throws -> AsyncStream<RawActivity>
    func normalize(_ raw: RawActivity) throws -> Interaction
}
```

### SyncEngine flow

```swift
actor SyncEngine {
    func syncAll(for friendId: UUID) async throws {
        try await withThrowingTaskGroup(of: SyncResult.self) { group in
            for connector in activeConnectors {
                group.addTask { try await connector.sync(friendId) }
            }
            for try await result in group {
                let deduped = MergePolicy.deduplicate(result.activities)
                try await BatchWriter.write(deduped, to: db)
            }
        }
    }
}
```

### Failure isolation

Individual connector failures don't affect others. Twitter rate-limited? Telegram and GitHub still complete. Each connector handles its own retries and backoff.

---

## 2. Feature B: Platform Channels + Deep Links

**Scope:** Add/manage platform handles per friend. Tap "Message" → opens native app via URL scheme.

### Visual layout

```
┌─────────────────────────────────────────────┐
│  Channels                         [+ Add]   │
│                                             │
│  ┌──────────────────────────────────────┐   │
│  │ [T] Telegram                          │   │
│  │  @john_doe              [Message]  ⭐ │   │
│  └──────────────────────────────────────┘   │
│  ┌──────────────────────────────────────┐   │
│  │ [W] WhatsApp                          │   │
│  │  +1 (555) 123-4567       [Message]   │   │
│  └──────────────────────────────────────┘   │
└─────────────────────────────────────────────┘

  [T] = Telegram icon (blue circle, paperplane)
  [W] = WhatsApp icon (green circle, phone)
  ⭐  = Primary channel indicator
  [Message] = small bordered button → opens app
```

### Feature slices

| Layer | Status | What |
|---|---|---|
| **Models** | ✅ DONE | `Channel`, `Platform` enum with `deepLinkURL()` |
| **Data** | ✅ DONE | `ChannelRepository` (protocol + GRDB) |
| **Logic** | ✅ DONE | `DeepLinkRouter.url(for:contactId:)` |
| **Tests** | ✅ DONE | `DeepLinkRouterTests` (9 tests) |
| **UI: List** | ✅ DONE | `ChannelRow` in `FriendDetailView` (icons, message button, star) |
| **UI: Add** | ✅ DONE | `AddChannelView` (platform picker, contact ID field, primary toggle) |
| **Visuals** | ✅ DONE | Platform colors in `PlatformIcon`, SF Symbol icons |

**Remaining polish:**
- Edit channel (navigate from existing row)
- Delete channel (swipe on row)

---

## 3. Feature C: Interaction Tracking

**Scope:** Log conversation summaries with date and type. Friend detail shows a timeline.

### Visual layout

```
┌─────────────────────────────────────────────┐
│  Recent Conversations                       │
│                                             │
│  ┌──────────────────────────────────────┐   │
│  │ "Talked about their new role at      │   │
│  │  Apple, sounds like a great fit."    │   │
│  │ 💬 Yesterday                         │   │
│  └──────────────────────────────────────┘   │
│  ┌──────────────────────────────────────┐   │
│  │ "Caught up about Japan trip plans"   │   │
│  │ 📞 Jun 15                            │   │
│  └──────────────────────────────────────┘   │
│  ┌──────────────────────────────────────┐   │
│  │ "Met for coffee, discussed the       │   │
│  │  project timeline"                   │   │
│  │ 👥 May 28                            │   │
│  └──────────────────────────────────────┘   │
│                              [+ Log]        │
└─────────────────────────────────────────────┘

  💬 = chat  |  📞 = call  |  👥 = meetup
  Each row shows: summary, kind icon, relative date
```

### Feature slices

| Layer | Status | What |
|---|---|---|
| **Models** | ✅ DONE | `Interaction`, `InteractionKind` enum |
| **Data** | ✅ DONE | `InteractionRepository` (protocol + GRDB) |
| **Logic** | ✅ DONE | `LastContactUseCase` (days since, date) |
| **Tests** | ✅ DONE | `LastContactUseCaseTests` (4 tests) |
| **UI: Timeline** | ✅ DONE | `InteractionsSection` in `FriendDetailView` |
| **UI: Add** | ✅ DONE | `AddInteractionView` (summary, kind picker, date picker) |
| **Visuals** | ✅ DONE | Kind icons in `FriendDetailView` |

**Remaining polish:**
- Edit interaction (tap on existing row)
- Delete interaction (swipe)
- "No interactions" empty state

---

## 4. Feature D: Life Context

**Scope:** Track ongoing life updates. Active = current, can be marked done when outdated.

### Visual layout

```
┌─────────────────────────────────────────────┐
│  Life Context                                │
│                                             │
│  ┌──────────────────────────────────────┐   │
│  │ Started new job at Apple as          │   │
│  │ Senior Engineer                      │   │
│  │ WORK                          [✅]   │   │
│  └──────────────────────────────────────┘   │
│  ┌──────────────────────────────────────┐   │
│  │ Moved to Berlin last month            │   │
│  │ PERSONAL                       [✅]   │   │
│  └──────────────────────────────────────┘   │
│                              [+ Add]        │
└─────────────────────────────────────────────┘

  [WORK] = orange badge
  [PERSONAL] = blue badge
  [✅] = green checkmark → marks as past (moves to "Past" tab)
```

### Feature slices

| Layer | Status | What |
|---|---|---|
| **Models** | ✅ DONE | `LifeContext`, `LifeContextCategory` enum |
| **Data** | ✅ DONE | `LifeContextRepository` (protocol + GRDB) |
| **Logic** | ✅ DONE | `markInactive()` in repo |
| **Tests** | ✅ DONE | `MockLifeContextRepository` |
| **UI: Cards** | ✅ DONE | `LifeContextSection` in `FriendDetailView` |
| **UI: Add** | ✅ DONE | `AddLifeContextView` (content, category picker) |
| **Visuals** | ✅ DONE | Category badges, "Done" button |

**Remaining polish:**
- Past context section (collapsible)
- Edit context

---

## 5. Feature E: Dashboard & Intelligence

**Scope:** Overdue friends at list top. Catch-up brief per friend.

### Visual layout — Friend List

```
┌─────────────────────────────────────────────┐
│  FREN                               [+ Add] │
│                                             │
│  OVERDUE  (3 friends)                       │
│  ┌──────────────────────────────────────┐   │
│  │ 👤 Bob — 45 days since contact       │   │
│  └──────────────────────────────────────┘   │
│  ┌──────────────────────────────────────┐   │
│  │ 👤 Alice — 38 days since contact     │   │
│  └──────────────────────────────────────┘   │
│  ┌──────────────────────────────────────┐   │
│  │ 👤 Charlie — 32 days since contact   │   │
│  └──────────────────────────────────────┘   │
│                                             │
│  ALL FRIENDS                                │
│  ┌──────────────────────────────────────┐   │
│  │ 👤 Diana             Last: 2 days ago│   │
│  └──────────────────────────────────────┘   │
│  ┌──────────────────────────────────────┐   │
│  │ 👤 Eve               Last: 5 days ago│   │
│  └──────────────────────────────────────┘   │
└─────────────────────────────────────────────┘
```

### Visual layout — Friend Detail (Brief section)

```
┌─────────────────────────────────────────────┐
│                                       John  │
│                                             │
│  Last contact: 45 days ago                  │
│  Recent: Talked about new job at Apple ·    │
│  Moved to Berlin                            │
│                                             │
│  [Message on Telegram]  [Message on WA]     │
└─────────────────────────────────────────────┘
```

### Feature slices

| Layer | Status | What |
|---|---|---|
| **Data** | ✅ DONE | `getOverdue()`, `getAllSortedByLastContact()` in `FriendRepository` |
| **Logic** | ✅ DONE | `OverdueFriendsUseCase`, `FriendBriefUseCase` |
| **Tests** | ✅ DONE | `OverdueFriendsUseCaseTests` (5 tests), `FriendBriefUseCaseTests` (5 tests) |
| **UI: Overdue** | ✅ DONE | `overdueSection` in `FriendListView` |
| **UI: Brief** | ✅ DONE | `briefSection` in `FriendDetailView` |
| **Visuals** | ✅ DONE | "X days since contact" subtitle, brief paragraph |

**Remaining polish:**
- Search bar (filter friends by name)
- Sort toggle (by name, by last contact, manually)

---

## 6. Feature F: Platform Connectors + Sync Engine (New)

**Scope:** The ingestion pipeline. Each platform connector is an Actor that runs in parallel, feeds into a merge stream, normalizes to `Interaction`, and batch-writes to GRDB.

### Visual layout — Sync Status

```
┌─────────────────────────────────────────────┐
│                                       John  │
│                                             │
│  Connected platforms:                       │
│  [Twitter] [Telegram] [GitHub]              │
│  ● Syncing...                   ⏳ 3 new    │
│                                             │
│  RECENT ACTIVITY                            │
│  ┌──────────────────────────────────────┐   │
│  │ 🐦 John just posted about Swift      │   │
│  │    concurrency                       │   │
│  │    Twitter · 2h ago                  │   │
│  └──────────────────────────────────────┘   │
│  ┌──────────────────────────────────────┐   │
│  │ 📨 DMed about weekend plans           │   │
│  │    Telegram · 1d ago                  │   │
│  └──────────────────────────────────────┘   │
└─────────────────────────────────────────────┘

  🐦 = platform icon per activity
  ⏳ 3 new = badge count of unseen items
  ● Syncing... = animated indicator when active
```

### Feature slices

| Layer | Status | What |
|---|---|---|
| **Protocol** | ✅ DONE (stub) | `PlatformConnector` actor protocol |
| **Models** | ⬜ NEW | `SyncState` (lastSync, isSyncing, errorCount per friend+platform) |
| **Actor: SyncEngine** | ⬜ NEW | Fan-out orchestration, error isolation, retry |
| **Actor: BatchWriter** | ⬜ NEW | Chunked GRDB inserts (50 at a time) |
| **Logic: MergePolicy** | ⬜ NEW | Dedup by external ID + timestamp, last-write-wins |
| **Logic: Normalizer** | ⬜ NEW | Platform-specific JSON → `Interaction` |
| **UI: Activity Feed** | ⬜ NEW | Merged timeline in FriendDetailView (between brief and channels) |
| **UI: Sync Status** | ⬜ NEW | Last-synced timestamp, sync indicator |
| **Connector: Twitter** | ⬜ NEW | First platform connector (demonstrates pattern) |
| **Connector: iMessage** | ⬜ NEW | Local macOS iMessage history (if possible) |
| **Tests: SyncEngine** | ⬜ NEW | Mock connectors, verify fan-out |
| **Tests: MergePolicy** | ⬜ NEW | Overlapping activities, dedup verification |
| **Tests: Normalizer** | ⬜ NEW | Sample JSON → expected Interaction |
| **Visuals** | ⬜ NEW | Activity row design, platform icons in-line |

### New files

```
Sources/FRENCore/
  SyncEngine/
    PlatformConnector.swift    ← Protocol (exists as stub, flesh out)
    SyncEngine.swift           ← New: orchestrator actor
    MergePolicy.swift          ← New: dedup logic
    Normalizer.swift           ← New: RawData → Interaction
    BatchWriter.swift          ← New: chunked DB writes
    
  Database/
    SyncStateRepository.swift  ← New: track per-platform sync state
    SyncState.swift            ← New: model (friendId, platform, cursor, lastSyncAt)
```

---

## 7. Feature G: Cloud Sync + Parallel Workers (Future)

**Scope:** Cloud backend that runs platform connectors as cloud functions, pushes results to device.

```
Cloud Function trigger (push notification / schedule)
    │
    ▼
Orchestrator (fan-out)
    │
    ├── Worker: Twitter API ──────┐
    ├── Worker: Telegram API ─────┤  parallel
    ├── Worker: GitHub API ───────┘
    │
    ▼
Cloud DB upsert (dedup)
    │
    ▼
Push notification to device
    │
    ▼
Local GRDB sync → UI update
```

| Layer | Status | Notes |
|---|---|---|
| **Cloud worker template** | ⬜ FUTURE | One per platform, runs independently |
| **Push notification handler** | ⬜ FUTURE | Receives sync trigger from cloud |
| **Conflict resolution** | ⬜ FUTURE | Remote timestamp vs local timestamp |
| **Auth token management** | ⬜ FUTURE | Store OAuth tokens in Keychain, sync to cloud |

---

## 8. Execution Plan — Concrete Tasks

### Phase 1: Polish Existing UI (Current)

```
Task P1.1: Edit channel (tap existing row → edit form)
  Files:  AddChannelView.swift (modify init to accept optional Channel)
  Test:   Create channel, tap, edit, verify changed
  
Task P1.2: Delete channel (swipe on row)
  Files:  FriendDetailView.swift (add .swipeActions to channel rows)
  
Task P1.3: Edit/delete interaction (tap to edit, swipe to delete)
  Files:  AddInteractionView.swift, FriendDetailView.swift
  
Task P1.4: Past life context section (collapsible)
  Files:  FriendDetailView.swift (lifeContextSection)
  
Task P1.5: Search bar for friend list
  Files:  FriendListViewModel.swift, FriendListView.swift
```

### Phase 2: Ingestion Pipeline (New Architecture)

```
Task F2.1: SyncState model + repository
  Files:  SyncState.swift (New), SyncStateRepository.swift (New)
  Test:   Save + retrieve sync state
  
Task F2.2: PlatformConnector protocol (full version)
  Files:  PlatformConnector.swift (flesh out with AsyncStream, cursor, error types)
  
Task F2.3: MergePolicy (dedup logic)
  Files:  MergePolicy.swift (New)
  Test:   MergePolicyTests — overlapping activities, timestamp wins
  
Task F2.4: Normalizer (Twitter sample)
  Files:  Normalizer.swift (New)
  Test:   NormalizerTests — JSON → Interaction
  
Task F2.5: BatchWriter (chunked inserts)
  Files:  BatchWriter.swift (New)
  Test:   BatchWriterTests — 500 activities written in 10 chunks of 50
  
Task F2.6: SyncEngine (fan-out orchestrator)
  Files:  SyncEngine.swift (New)
  Test:   SyncEngineTests — 3 mock connectors, verify all batches land
          
Task F2.7: Activity feed UI section in FriendDetailView
  Files:  FriendDetailView.swift (activitySection between brief and channels)
  Visual: Platform icon + activity text + relative time per row
```

### Phase 3: First Real Connector (Twitter)

```
Task F3.1: TwitterConnector actor
  Files:  TwitterConnector.swift (New)
  Test:   Mock API responses, verify normalization
  
Task F3.2: Wire SyncEngine into app lifecycle
  Files:  FRENApp.swift (trigger sync on app foreground)
          SyncEngine.swift (background task scheduling)
```

### Phase 4: Cloud Sync (Future)

```
Task F4.1: Vapor server with fan-out workers
Task F4.2: Push notification handler
Task F4.3: Conflict resolution (remote wins / local wins)
```

---

## 9. Dependency Graph

```
Phase 1 (Polish UI) ───── independent, no ingestion dependency
│
Phase 2 (Ingestion Pipeline)
├── F2.1 SyncState  ──┐
├── F2.2 Connector   ──┤
├── F2.3 MergePolicy ──┤── parallel after SyncState
├── F2.4 Normalizer  ──┤
├── F2.5 BatchWriter ──┘
└── F2.6 SyncEngine ─── depends on all above
    │
    └── F2.7 Activity UI ─── depends on F2.6
│
Phase 3 (Twitter Connector) ─── depends on F2.6
```

---

## 10. Validation

After each task:
1. `swift test` passes (or relevant subset)
2. `xcodebuild build` succeeds
3. Run on simulator, verify visual + behavior
4. No regressions in existing features
