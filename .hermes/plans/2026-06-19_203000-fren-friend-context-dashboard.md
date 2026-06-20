# FREN — Friend Context Dashboard

> **Plan:** Comprehensive architecture, feature list, scaffolding, and parallelism strategy for the FREN iOS app.

**Goal:** Build an iOS app that aggregates a friend's information across platforms, tracks conversation summaries and life context, and reminds you when you haven't talked to someone — so you always know what's up before reaching out.

**Architecture:** Offline-first SwiftUI app using GRDB (SQLite) for local storage. Each friend has channels (platform handles), interactions (conversation summaries), and life context entries. Data flows platform connectors → sync engine → local DB → reactive UI. Cloud code provides parallel sync workers and push notifications.

**Constraints (from user):** No outbound messaging. No deep-link routing to message. Read-only aggregation of contact info, summaries, and context.

---

## 1. Project Scaffolding

```
FREN/
├── Package.swift                        # SwiftPM config (iOS 18+, GRDB 7.11)
├── Sources/
│   ├── FRENApp.swift                    # @main entry, wires DB environment
│   ├── Models/
│   │   ├── Friend.swift                 # Core entity
│   │   ├── Channel.swift                # Platform contact info
│   │   ├── Interaction.swift            # Conversation summary
│   │   └── LifeContext.swift            # Ongoing life updates
│   ├── Database/
│   │   └── AppDatabase.swift            # GRDB setup, migrations, repository
│   ├── ViewModels/
│   │   ├── FriendListViewModel.swift    # @Observable list of all friends
│   │   ├── FriendDetailViewModel.swift  # @Observable single friend + children
│   │   └── AddFriendViewModel.swift     # Form state for new/edit friend
│   ├── Views/
│   │   ├── FriendListView.swift         # Main list + overdue section
│   │   ├── FriendDetailView.swift       # Full context dashboard
│   │   ├── AddFriendView.swift          # Add/edit friend form
│   │   ├── AddChannelView.swift         # Add platform contact
│   │   ├── AddInteractionView.swift     # Log a conversation summary
│   │   └── AddLifeContextView.swift     # Add life update
│   ├── PlatformConnectors/
│   │   └── ConnectorProtocol.swift      # Protocol for future platform adapters
│   └── Utilities/
│       ├── DateFormatters.swift         # Shared date formatting
│       └── PlatformIcons.swift          # SF Symbols per platform
```

---

## 2. Data Model (GRDB Schema)

### Tables

```
friend
├── id: UUID (PK)
├── name: TEXT NOT NULL
├── photoPath: TEXT (optional, local file)
├── notes: TEXT (optional, free-text)
├── sortOrder: INTEGER (for manual reordering)
├── createdAt: DATETIME NOT NULL
└── updatedAt: DATETIME NOT NULL

channel
├── id: UUID (PK)
├── friendId: UUID (FK → friend, ON DELETE CASCADE)
├── platform: TEXT NOT NULL
│   // "imessage", "telegram", "whatsapp", "signal",
│   // "discord", "twitter", "instagram", "linkedin", "other"
├── contactId: TEXT NOT NULL (handle/phone/user ID)
├── displayName: TEXT (their name on that platform)
├── isPrimary: INTEGER (boolean, 0 or 1)
├── createdAt: DATETIME NOT NULL
└── updatedAt: DATETIME NOT NULL

interaction
├── id: UUID (PK)
├── friendId: UUID (FK → friend, ON DELETE CASCADE)
├── channelId: UUID (optional FK → channel)
├── summary: TEXT NOT NULL ("Talked about their new job at Apple")
├── kind: TEXT NOT NULL
│   // "chat", "call", "meetup", "voice_note", "other"
├── occurredAt: DATETIME NOT NULL
├── createdAt: DATETIME NOT NULL
└── updatedAt: DATETIME NOT NULL

life_context
├── id: UUID (PK)
├── friendId: UUID (FK → friend, ON DELETE CASCADE)
├── content: TEXT NOT NULL ("Got married", "Moved to Berlin")
├── category: TEXT NOT NULL
│   // "work", "personal", "health", "travel", "milestone", "other"
├── isActive: INTEGER (boolean, 1 = current, 0 = past)
├── createdAt: DATETIME NOT NULL
└── updatedAt: DATETIME NOT NULL
```

### Key Queries (AppDatabase)

```sql
-- All friends sorted by last contact
SELECT f.*, MAX(i.occurredAt) as lastContact
FROM friend f
LEFT JOIN interaction i ON i.friendId = f.id
GROUP BY f.id
ORDER BY lastContact ASC NULLS FIRST;

-- Single friend with all relations
SELECT channel.* FROM channel WHERE friendId = ? ORDER BY isPrimary DESC, platform ASC;
SELECT interaction.* FROM interaction WHERE friendId = ? ORDER BY occurredAt DESC LIMIT 50;
SELECT life_context.* FROM life_context WHERE friendId = ? AND isActive = 1;

-- Overdue friends (no contact in N days)
SELECT f.*, MAX(i.occurredAt) as lastContact,
       julianday('now') - julianday(MAX(i.occurredAt)) as daysSince
FROM friend f
LEFT JOIN interaction i ON i.friendId = f.id
GROUP BY f.id
HAVING daysSince > 30 OR daysSince IS NULL;
```

### Migration Plan

```swift
var migrator: DatabaseMigrator {
    var migrator = DatabaseMigrator()
    migrator.registerMigration("v1") { db in
        try db.create(table: "friend") ...
        try db.create(table: "channel", foreignKey: "friend") ...
        try db.create(table: "interaction", foreignKey: "friend") ...
        try db.create(table: "life_context", foreignKey: "friend") ...
        try db.create(index: "idx_interaction_friendId_occurredAt", on: "interaction", columns: ["friendId", "occurredAt"])
        try db.create(index: "idx_life_context_friendId_active", on: "life_context", columns: ["friendId", "isActive"])
    }
    return migrator
}
```

---

## 3. Feature List — Parallel Workstreams

Each workstream is independent after **Workstream A** completes. A → B/C/D/E can all be built in parallel.

### Workstream A: Data Layer (Foundation)
| # | Task | Est. |
|---|---|---|
| A1 | Package.swift with GRDB dependency | 5 min |
| A2 | Friend model + GRDB Codable conformance | 10 min |
| A3 | Channel model (platform enum, contact info) | 10 min |
| A4 | Interaction model (summary, kind, date) | 10 min |
| A5 | LifeContext model (content, category, isActive) | 10 min |
| A6 | AppDatabase: DB setup, migrator, connection | 15 min |
| A7 | AppDatabase: CRUD queries for Friend | 15 min |
| A8 | AppDatabase: CRUD queries for Channel | 15 min |
| A9 | AppDatabase: CRUD queries for Interaction | 15 min |
| A10 | AppDatabase: CRUD queries for LifeContext | 15 min |
| A11 | AppDatabase: computed queries (overdue friends, last contact, timeline) | 15 min |
| A12 | ValueObservation wiring for reactive UI updates | 10 min |
| A13 | Wire DB into FRENApp via environment | 10 min |

**Total:** ~2.5 hours | **Parallelizable:** No (sequential foundation)

### Workstream B: Friend CRUD UI
| # | Task | Est. |
|---|---|---|
| B1 | FriendListViewModel (@Observable, sorted list, delete) | 15 min |
| B2 | FriendListView (list rows, swipe delete, empty state) | 20 min |
| B3 | AddFriendViewModel (form state, validation) | 15 min |
| B4 | AddFriendView (form: name, notes, photo picker) | 20 min |
| B5 | Navigation: list → add → detail flow | 15 min |

**Total:** ~1.5 hours | **Depends on:** A1-A7

### Workstream C: Channels (Platform Contacts)
| # | Task | Est. |
|---|---|---|
| C1 | PlatformPicker view (grid of platform icons) | 15 min |
| C2 | AddChannelView (platform, contact ID, display name, primary toggle) | 20 min |
| C3 | Channel row display in FriendDetailView | 10 min |
| C4 | **Deep link routing: URL scheme per platform → opens native app** | 15 min |
| C5 | "Message on [Platform]" button in FriendDetailView (calls C4) | 10 min |
| C6 | Edit/delete channel | 10 min |

**Total:** ~1.5 hours | **Depends on:** A1-A3, A6-A8

### Workstream D: Interaction Tracking
| # | Task | Est. |
|---|---|---|
| D1 | AddInteractionView (date picker, summary field, kind picker) | 20 min |
| D2 | Interaction timeline in FriendDetailView (grouped by date) | 20 min |
| D3 | "Last contacted" badge/indicator | 10 min |
| D4 | Edit/delete interaction (swipe on timeline) | 10 min |

**Total:** ~1 hour | **Depends on:** A1-A2, A4, A6, A9

### Workstream E: Life Context
| # | Task | Est. |
|---|---|---|
| E1 | AddLifeContextView (content, category picker, active toggle) | 15 min |
| E2 | Life context section in FriendDetailView (cards, active/past tabs) | 20 min |
| E3 | Mark context as past / delete | 10 min |

**Total:** ~45 min | **Depends on:** A1-A2, A5-A6, A10

### Workstream F: Dashboard & Intelligence (Post-MVP)
| # | Task | Est. |
|---|---|---|
| F1 | Overdue friends section (FriendListView header) | 15 min |
| F2 | Friend list search/filter | 15 min |
| F3 | "Catch-Up Brief" per friend (AI-generated from interactions + context) | 30 min |
| F4 | Reminders / notifications for overdue contacts | 20 min |

**Total:** ~1.5 hours | **Depends on:** All prior workstreams

### Workstream G: Cloud Sync & Parallel Workers
| # | Task | Est. |
|---|---|---|
| G1 | Cloud DB schema (Vapor + PostgreSQL or Supabase) | 30 min |
| G2 | Sync engine: local → cloud → local merge | 45 min |
| G3 | Parallel platform connectors (iMessage, Telegram API) as cloud functions | 2 hours |
| G4 | Push notification delivery on new activity | 30 min |
| G5 | Conflict resolution (last-write-wins by timestamp) | 20 min |

**Total:** ~4 hours | **Depends on:** Workstreams A-E stable

---

## 4. Parallelism Strategy — Cloud Code

### Development Parallelism (Who builds what)

The workstreams form a DAG. After A is built, B/C/D/E are independent and can be built in parallel:

```
        ┌──► Workstream B (Friend CRUD) ──┐
        │                                  │
Workstream A (Data Layer) ──┼──► Workstream C (Channels) ──┤
        │                                  ├──► Workstream F (Dashboard)
        ├──► Workstream D (Interactions) ──┘
        │                                  │
        └──► Workstream E (Life Context) ──┘
                                              │
                                              └──► Workstream G (Cloud Sync)
```

When using `delegate_task` to build features in parallel, dispatch one subagent per workstream (B, C, D, E simultaneously) after A is done. Each gets:
- The shared data model spec (so they agree on field names and types)
- Their feature's exact task list
- The AppDatabase API they need to call

### Runtime Parallelism (How the app runs)

The cloud sync engine uses a **fan-out worker pattern**:

```
User opens FREN
    │
    ▼
Sync Orchestrator (cloud function)
    │
    ├──► Worker 1: Fetch iMessage history ──────┐
    ├──► Worker 2: Fetch Telegram activity ──────┤  (all in parallel,
    ├──► Worker 3: Fetch Twitter activity ───────┤   each handles own
    └──► Worker 4: Fetch GitHub activity ────────┘    rate limits)
    │
    ▼
Accumulator (merge + deduplicate by timestamp)
    │
    ▼
Upsert to Cloud DB
    │
    ▼
Push notification to device ──► Local DB updates ──► UI re-renders
```

Worker code:

```swift
// Cloud function — runs on Vapor / AWS Lambda
app.post("sync", ":userId") { req async throws in
    let userId = try req.parameters.require("userId")
    let platforms = try await db.query(userId: userId).activePlatforms()

    try await withThrowingTaskGroup(of: PlatformBatch.self) { group in
        for platform in platforms {
            group.addTask {
                // Each worker runs independently, manages its own rate limit
                return try await PlatformWorker.sync(platform: platform, for: userId)
            }
        }

        var allResults = [Activity]()
        for try await batch in group {
            allResults.append(contentsOf: batch.activities)
        }

        // Deduplicate by external ID + timestamp
        let deduped = deduplicate(allResults)
        try await db.upsertActivities(deduped, for: userId)
    }
}
```

### Connector Protocol (for future parallelism)

```swift
/// Each platform gets its own connector — they run in parallel via TaskGroup
protocol PlatformConnector {
    associatedtype RawData: Codable

    var platform: String { get }

    /// Fetch activity since the given cursor (incremental sync)
    func fetchUpdates(since cursor: String?) async throws -> ([RawData], nextCursor: String?)

    /// Full refresh (initial sync or reconnect)
    func fetchFullHistory() async throws -> ([RawData], cursor: String)

    /// Normalize platform-specific data to unified Activity model
    func normalize(_ raw: RawData, friendId: UUID) -> Activity
}
```

### Deep Link Routing — Outbound Channel Messages

Each channel stores a `contactId` and `platform`. Tapping "Message" on a channel constructs the platform's URL scheme and opens the native app:

```swift
/// On the Channel model
func openURL() -> URL? {
    switch platform {
    case .whatsapp:
        return URL(string: "https://wa.me/\(contactId)")
    case .telegram:
        return URL(string: "tg://resolve?domain=\(contactId)")
    case .signal:
        return URL(string: "signal://\(contactId)")
    case .discord:
        return URL(string: "discord://users/\(contactId)")
    case .twitter:
        return URL(string: "twitter://dm?recipient_id=\(contactId)")
    case .instagram:
        return URL(string: "instagram://user?username=\(contactId)")
    case .imessage:
        return URL(string: "sms://\(contactId)")
    case .linkedin:
        return URL(string: "linkedin://in/\(contactId)")
    case .other:
        return nil
    }
}
```

**URL scheme reference by platform:**

| Platform | URL Scheme | Format |
|---|---|---|
| WhatsApp | `https://wa.me/` | `wa.me/15551234567` |
| Telegram | `tg://resolve?domain=` | `tg://resolve?domain=username` |
| Signal | `signal://` | `signal://user/phone` |
| Discord | `discord://users/` | `discord://users/userid` |
| Twitter/X | `twitter://dm?recipient_id=` | `twitter://dm?recipient_id=12345` |
| Instagram | `instagram://user?username=` | `instagram://user?username=johndoe` |
| iMessage | `sms://` | `sms://15551234567` |

**Implementation in FriendDetailView:**

```swift
Button("Message on \(channel.platform.displayName)") {
    if let url = channel.openURL() {
        UIApplication.shared.open(url)
    }
}
```

The URL scheme approach means zero SDK integration, zero auth management for the outbound path. If the user has the app installed, it opens to the right conversation. If they don't, iOS shows an error — handled gracefully with a fallback toast.

---

## 5. Build Order — Recommended Sequence

```
Week 1: Data Foundation
  └── A1-A13 (all data layer)

Week 1-2: Core UI (parallel)
  ├── B1-B5 (Friend CRUD)         ← visible app: you can add/see friends
  ├── C1-C4 (Channels)            ← visible: associate platform handles
  ├── D1-D4 (Interactions)        ← visible: log conversations
  └── E1-E3 (Life Context)        ← visible: track life updates

Week 2-3: Dashboard
  └── F1-F4 (overdue, search, briefs)

Week 3-4: Cloud
  └── G1-G5 (sync, connectors, push)
```

**First milestone:** After Week 1, you can run the app, add friends, see an empty list.

**Second milestone:** After Week 1-2, each friend has a detail page showing channels, interactions, and life context. Everything is local-only but fully functional.

**Third milestone:** After Week 3, the dashboard highlights who's overdue and generates a catch-up brief.

**Fourth milestone:** Cloud sync runs in the background, platform connectors fetch data in parallel, and you get push notifications when something new happens.

---

## 6. Risks & Tradeoffs

| Risk | Mitigation |
|---|---|
| GRDB migrations schema changes mid-flight | Use PRAGMA user_version; write idempotent migrations |
| Platform connectors break (API changes) | ConnectorProtocol means only one file per platform needs updates; version-lock API clients |
| SQLite performance with 1000+ friends | Indexes on friendId + date; batch inserts of 50 rows; ValueObservation on filtered queries only |
| Cloud sync conflicts | Last-write-wins by modified timestamp; local DB always wins when offline |
| Photos take too much local storage | Store photo references (URLs) initially; local caching only on explicit save |
| App rejection for iMessage access without sending capability | Use `MSMessage` read access only, or start with platforms that have public read APIs (Telegram, GitHub) |

---

## 7. Files That Will Change

```
Create:
  Sources/Models/Friend.swift
  Sources/Models/Channel.swift
  Sources/Models/Interaction.swift
  Sources/Models/LifeContext.swift
  Sources/Database/AppDatabase.swift
  Sources/ViewModels/FriendListViewModel.swift
  Sources/ViewModels/FriendDetailViewModel.swift
  Sources/ViewModels/AddFriendViewModel.swift
  Sources/Views/FriendListView.swift
  Sources/Views/FriendDetailView.swift
  Sources/Views/AddFriendView.swift
  Sources/Views/AddChannelView.swift
  Sources/Views/AddInteractionView.swift
  Sources/Views/AddLifeContextView.swift
  Sources/PlatformConnectors/ConnectorProtocol.swift
  Sources/Utilities/DateFormatters.swift
  Sources/Utilities/PlatformIcons.swift

Modify:
  Package.swift                          ← add GRDB dependency
  Sources/FRENApp.swift                 ← inject DB
  Sources/ContentView.swift             ← replace with FriendListView
  run.sh                                 ← update Info.plist bundle ID
```

---

## 8. Validation

After each workstream:
1. Build: `xcodebuild -scheme FREN -destination 'generic/platform=iOS Simulator' -derivedDataPath .build clean build` → succeed
2. Run in simulator: `./run.sh` → app launches without crash
3. Manual: navigate every screen added in that workstream, verify no blank/error states
4. After Workstream A: write a test that creates a friend with channels/interactions/context and runs the overdue query
