# FREN — Architecture, Layers & Feature Slices

> **Solidification plan:** Defines scaffolding, architecture layers, vertical feature slices, DRY principles, and per-feature testability before any implementation begins.

**Goal:** Build FREN as a layered, testable iOS app where each feature is a self-contained vertical slice that can be developed, tested, and verified independently.

---

## 1. Scaffolding — Project Structure

```
FREN/
├── Package.swift                           # GRDB 7.11, iOS 18+
├── Sources/
│   ├── FRENApp.swift                       # @main, dependency assembly
│   │
│   ├── Models/                             # Domain entities = GRDB records (single source)
│   │   ├── Platform.swift                  # enum: platform types + URL schemes
│   │   ├── Friend.swift                    # Core entity + GRDB Codable
│   │   ├── Channel.swift                   # Platform contact + GRDB Codable
│   │   ├── Interaction.swift               # Conversation summary + GRDB Codable
│   │   └── LifeContext.swift               # Life update + GRDB Codable
│   │
│   ├── Database/                           # Data access layer
│   │   ├── AppDatabase.swift               # Connection, migrations, setup
│   │   ├── FriendRepository.swift          # Protocol + GRDB impl
│   │   ├── ChannelRepository.swift         # Protocol + GRDB impl
│   │   ├── InteractionRepository.swift     # Protocol + GRDB impl
│   │   └── LifeContextRepository.swift     # Protocol + GRDB impl
│   │
│   ├── UseCases/                           # Business logic (pure, testable)
│   │   ├── DeepLinkRouter.swift            # URL scheme construction per platform
│   │   ├── OverdueFriendsUseCase.swift     # Find friends past N days
│   │   ├── LastContactUseCase.swift        # Compute last interaction date
│   │   └── FriendBriefUseCase.swift        # Generate summary text (future: AI)
│   │
│   ├── ViewModels/                         # Presentation logic (@Observable)
│   │   ├── FriendListViewModel.swift
│   │   ├── FriendDetailViewModel.swift
│   │   └── AddFriendViewModel.swift
│   │
│   ├── Views/                              # SwiftUI
│   │   ├── FriendListView.swift
│   │   ├── FriendDetailView.swift
│   │   ├── AddFriendView.swift
│   │   ├── AddChannelView.swift
│   │   ├── AddInteractionView.swift
│   │   └── AddLifeContextView.swift
│   │
│   └── Utilities/
│       ├── DateFormatters.swift
│       └── PlatformIcon.swift
│
├── Tests/                                  # Per-feature test targets
│   ├── TestMocks/                          # Shared mock repositories
│   │   ├── MockFriendRepository.swift
│   │   ├── MockChannelRepository.swift
│   │   ├── MockInteractionRepository.swift
│   │   └── MockLifeContextRepository.swift
│   ├── Tests_DeepLinkRouter/
│   │   └── DeepLinkRouterTests.swift
│   ├── Tests_OverdueFriends/
│   │   └── OverdueFriendsUseCaseTests.swift
│   ├── Tests_LastContact/
│   │   └── LastContactUseCaseTests.swift
│   ├── Tests_FriendBrief/
│   │   └── FriendBriefUseCaseTests.swift
│   ├── Tests_ViewModels/
│   │   ├── FriendListViewModelTests.swift
│   │   └── FriendDetailViewModelTests.swift
│   └── Tests_Repositories/
│       └── FriendRepositoryTests.swift     # Integration: in-memory SQLite
│
├── run.sh                                  # Build + boot + launch
└── relaunch.sh                             # Quick rebuild + launch
```

**Key rule:** Models/ is the single source of truth. ViewModels and Views never import GRDB directly — they go through repositories. UseCases never import GRDB — they depend only on repository protocols.

---

## 2. Architecture Layers

```
┌─────────────────────────────────────────────────┐
│  Views (SwiftUI)                                 │
│  • Pure layout, no logic                         │
│  • Observes ViewModel via @State/@Environment    │
│  • Renders what it's told                        │
├─────────────────────────────────────────────────┤
│  ViewModels (@Observable)                        │
│  • State + presentation logic                    │
│  • Calls UseCases for business logic             │
│  • Formats data for views                        │
│  TESTABLE with mock repositories                 │
├─────────────────────────────────────────────────┤
│  UseCases (Pure Swift)                           │
│  • Business rules, computations, filters         │
│  • Zero SwiftUI imports                          │
│  • Depends only on RepositoryProtocols           │
│  TESTABLE with mock repositories                 │
├─────────────────────────────────────────────────┤
│  RepositoryProtocols ← Repository (GRDB)         │
│  • Protocol = contract (testability seam)        │
│  • Impl = GRDB queries, migrations, transactions  │
│  TESTABLE with in-memory SQLite                  │
├─────────────────────────────────────────────────┤
│  Models (GRDB Codable structs)                   │
│  • Domain entities = DB records                  │
│  • No database logic, just data                  │
└─────────────────────────────────────────────────┘
```

### Dependency Rule

```
View → ViewModel → UseCase → RepositoryProtocol
                                    ↑
                              Repository (GRDB)
                                    ↑
                              Models (structs)
```

No layer imports anything above it. ViewModels don't know about Views. UseCases don't know about ViewModels. Repositories implement protocols — replace the impl and the app still compiles.

---

## 3. Vertical Feature Slices

Each feature is a **vertical slice** across all layers. Every feature produces a visible, testable outcome.

### Feature 1: Friend CRUD

```
Sources/Models/Friend.swift                   ← Entity
Sources/Database/FriendRepository.swift       ← Data
Sources/UseCases/                              ← (thin for CRUD, no separate file)
Sources/ViewModels/FriendListViewModel.swift  ← State
Sources/ViewModels/AddFriendViewModel.swift   ← State
Sources/Views/FriendListView.swift            ← UI
Sources/Views/AddFriendView.swift             ← UI
Sources/Views/FriendDetailView.swift          ← UI
├── Tests/TestMocks/MockFriendRepository.swift
├── Tests_ViewModels/FriendListViewModelTests.swift
├── Tests_ViewModels/AddFriendViewModelTests.swift
└── Tests_Repositories/FriendRepositoryTests.swift
```

**Testable:** Create friend → save → read back → verify.
**Visible:** After Feature 1, you can add friends, see them in a list, tap to see a detail page, and delete.

### Feature 2: Channels + Deep Links

```
Sources/Models/Channel.swift                  ← Entity
Sources/Models/Platform.swift                 ← Enum with URL schemes
Sources/Database/ChannelRepository.swift      ← Data
Sources/UseCases/DeepLinkRouter.swift         ← Pure URL construction
Sources/ViewModels/FriendDetailViewModel.swift ← State (manages channels)
Sources/Views/AddChannelView.swift            ← UI
├── Tests/TestMocks/MockChannelRepository.swift
├── Tests_DeepLinkRouter/DeepLinkRouterTests.swift
└── Tests_Repositories/ChannelRepositoryTests.swift
```

**Testable:** Add channel → DeepLinkRouter constructs correct URL → UIApplication.open would work. Verify URL is well-formed per platform.
**Visible:** After Feature 2, each friend shows their platform channels with a "Message on [Platform]" button that opens the native app.

### Feature 3: Interaction Tracking

```
Sources/Models/Interaction.swift              ← Entity
Sources/Database/InteractionRepository.swift  ← Data
Sources/UseCases/LastContactUseCase.swift     ← Compute last interaction date
Sources/ViewModels/FriendDetailViewModel.swift ← State (manages timeline)
Sources/Views/AddInteractionView.swift        ← UI
├── Tests/TestMocks/MockInteractionRepository.swift
├── Tests_LastContact/LastContactUseCaseTests.swift
├── Tests_ViewModels/FriendDetailViewModelTests.swift
└── Tests_Repositories/InteractionRepositoryTests.swift
```

**Testable:** Log interaction → verify it appears in timeline → LastContactUseCase returns correct date.
**Visible:** After Feature 3, friend detail shows a timeline of past conversations with dates and summaries.

### Feature 4: Life Context

```
Sources/Models/LifeContext.swift              ← Entity
Sources/Database/LifeContextRepository.swift  ← Data
Sources/ViewModels/FriendDetailViewModel.swift ← State (manages context)
Sources/Views/AddLifeContextView.swift        ← UI
├── Tests/TestMocks/MockLifeContextRepository.swift
├── Tests_ViewModels/FriendDetailViewModelTests.swift
└── Tests_Repositories/LifeContextRepositoryTests.swift
```

**Testable:** Add context → toggle active/past → query active only.
**Visible:** After Feature 4, friend detail shows life context cards section.

### Feature 5: Dashboard & Intelligence

```
Sources/UseCases/OverdueFriendsUseCase.swift  ← Business logic
Sources/UseCases/FriendBriefUseCase.swift     ← Summary generation
Sources/ViewModels/FriendListViewModel.swift  ← State
Sources/Views/FriendListView.swift            ← UI (overdue section)
├── Tests_OverdueFriends/OverdueFriendsUseCaseTests.swift
├── Tests_FriendBrief/FriendBriefUseCaseTests.swift
└── Tests_ViewModels/FriendListViewModelTests.swift
```

**Testable:** Create friends with different last-contact dates → OverdueUseCase returns correct subset.
**Visible:** After Feature 5, friend list shows "Overdue" section at top with friends past N days.

---

## 4. Layer Contract Definitions

### Repository Protocols

```swift
protocol FriendRepositoryProtocol {
    func getAll() throws -> [Friend]
    func getAllSortedByLastContact() throws -> [(friend: Friend, lastContact: Date?)]
    func getOverdue(after days: Int) throws -> [(friend: Friend, daysSinceContact: Int)]
    func getByID(_ id: UUID) throws -> Friend?
    func save(_ friend: Friend) throws
    func delete(_ id: UUID) throws
}

protocol ChannelRepositoryProtocol {
    func getAll(for friendId: UUID) throws -> [Channel]
    func getPrimary(for friendId: UUID) throws -> Channel?
    func save(_ channel: Channel) throws
    func delete(_ id: UUID) throws
}

protocol InteractionRepositoryProtocol {
    func getAll(for friendId: UUID, limit: Int) throws -> [Interaction]
    func getLatest(for friendId: UUID) throws -> Interaction?
    func save(_ interaction: Interaction) throws
    func delete(_ id: UUID) throws
}

protocol LifeContextRepositoryProtocol {
    func getActive(for friendId: UUID) throws -> [LifeContext]
    func getAll(for friendId: UUID) throws -> [LifeContext]
    func save(_ context: LifeContext) throws
    func delete(_ id: UUID) throws
    func markInactive(_ id: UUID) throws
}
```

### UseCase Contracts (example)

```swift
struct DeepLinkRouter {
    /// Returns the URL that opens the platform app to the given contact.
    /// Returns nil if the platform doesn't support deep linking.
    static func url(for platform: Platform, contactId: String) -> URL?
}

struct OverdueFriendsUseCase {
    let friendRepo: FriendRepositoryProtocol
    /// Returns friends with no interaction in the last N days, sorted by most overdue.
    func execute(days: Int = 30) throws -> [(Friend, daysSinceContact: Int)]
}

struct LastContactUseCase {
    let interactionRepo: InteractionRepositoryProtocol
    /// Returns the date of the most recent interaction for a friend, or nil.
    func execute(friendId: UUID) throws -> Date?
}
```

---

## 5. DRY Principles Applied

| Principle | How FREN enforces it |
|---|---|
| Single source of truth | Models/ structs are both domain entities and DB records — no separate DTO layer |
| Repository abstraction | GRDB queries live in one place per entity, not scattered across ViewModels |
| Shared mocks | `Tests/TestMocks/` is shared by all test targets — one mock repo per entity |
| Date formatting | `DateFormatters.swift` — one import, used everywhere |
| Platform data | `Platform.swift` enum has both display names AND URL schemes — one switch to update when adding a platform |
| Navigation | Shared via SwiftUI NavigationStack — no per-feature navigation code duplication |

### Platform Enum — The DRY Heart of Channels

```swift
enum Platform: String, CaseIterable, Codable {
    case imessage
    case whatsapp
    case telegram
    case signal
    case discord
    case twitter
    case instagram
    case linkedin
    case other

    var displayName: String {
        switch self {
        case .imessage: return "iMessage"
        case .whatsapp: return "WhatsApp"
        case .telegram: return "Telegram"
        // ...
        }
    }

    var icon: String {  // SF Symbol name
        switch self {
        case .imessage: return "message.fill"
        case .whatsapp: return "phone.fill"  // or custom asset
        // ...
        }
    }

    /// URL scheme to open a conversation with a contact on this platform.
    func deepLinkURL(for contactId: String) -> URL? {
        switch self {
        case .whatsapp:  return URL(string: "https://wa.me/\(contactId)")
        case .telegram:  return URL(string: "tg://resolve?domain=\(contactId)")
        case .signal:    return URL(string: "signal://\(contactId)")
        case .discord:   return URL(string: "discord://users/\(contactId)")
        case .twitter:   return URL(string: "twitter://dm?recipient_id=\(contactId)")
        case .instagram: return URL(string: "instagram://user?username=\(contactId)")
        case .imessage:  return URL(string: "sms://\(contactId)")
        case .linkedin:  return URL(string: "linkedin://in/\(contactId)")
        case .other:     return nil
        }
    }
}
```

Adding a new platform means: 1) add the case, 2) fill switch cases in `displayName`, `icon`, `deepLinkURL`. That propagates everywhere — list, picker, message button. No code changes in views or view models.

---

## 6. Per-Feature Testability

### Test Level 1: UseCase Unit Tests

Pure logic, no dependencies that aren't mocked.

```swift
// Tests_OverdueFriends/OverdueFriendsUseCaseTests.swift
func test_returns_friends_with_no_recent_interaction() throws {
    let mockFriendRepo = MockFriendRepository()
    let mockInteractionRepo = MockInteractionRepository()
    let useCase = OverdueFriendsUseCase(friendRepo: mockFriendRepo, interactionRepo: mockInteractionRepo)

    let friendA = Friend(name: "Alice", ...)
    let friendB = Friend(name: "Bob", ...)
    try mockFriendRepo.save(friendA)
    try mockFriendRepo.save(friendB)
    try mockInteractionRepo.save(Interaction(friendId: friendB.id, occurredAt: Date(), ...))

    let overdue = try useCase.execute(days: 30)
    XCTAssertEqual(overdue.count, 1)
    XCTAssertEqual(overdue[0].0.name, "Alice")  // Bob has recent interaction
}
```

### Test Level 2: ViewModel Tests

Uses mock repos to simulate data without a database.

```swift
// Tests_ViewModels/FriendListViewModelTests.swift
func test_friend_list_orders_by_last_contact() throws {
    let mockRepo = MockFriendRepository()
    // ... pre-populate with friends at different last-contact dates
    let vm = FriendListViewModel(friendRepo: mockRepo)

    // VM calls getAllSortedByLastContact on init
    XCTAssertEqual(vm.friends.count, 3)
    XCTAssertEqual(vm.friends.first?.name, "Alice")  // most overdue
}
```

### Test Level 3: Repository Integration Tests

Tests the actual GRDB layer with an in-memory SQLite database.

```swift
// Tests_Repositories/FriendRepositoryTests.swift
func test_save_and_retrieve() throws {
    let db = try AppDatabase.inMemory()  // in-memory SQLite, no file I/O
    let repo = FriendRepository(db: db)
    let friend = Friend(name: "Alice")
    try repo.save(friend)
    let loaded = try repo.getByID(friend.id)
    XCTAssertEqual(loaded?.name, "Alice")
}
```

### Running Tests

```bash
# All tests
swift test --parallel

# Single feature test
swift test --filter DeepLinkRouterTests
```

---

## 7. Build Order — Feature-by-Feature

Each feature is independently testable and independently verifiable in the simulator.

```
Phase 1: Foundation
  └─ Scaffold project, Package.swift, FRENApp.swift
  └─ Model structs (Friend, Channel, Interaction, LifeContext, Platform)
  └─ AppDatabase (GRDB connection, migrations)
  └─ Repository protocols + GRDB implementations
  └─ Test infrastructure (Mock repos, shared setup)
  └─ Build check: app compiles, runs, shows blank screen

Phase 2: Feature — Friend CRUD
  └─ FriendRepository (tests pass)
  └─ FriendListViewModel + FriendDetailViewModel (tests pass)
  └─ FriendListView + FriendDetailView + AddFriendView
  └─ Simulator: add a friend, see it in list, tap to detail

Phase 3: Feature — Channels + Deep Links
  └─ ChannelRepository (tests pass)
  └─ DeepLinkRouter (tests pass: each platform URL scheme)
  └─ AddChannelView + channel section in FriendDetailView
  └─ "Message on [Platform]" button with UIApplication.open
  └─ Simulator: add channel to friend, tap message button

Phase 4: Feature — Interaction Tracking
  └─ InteractionRepository (tests pass)
  └─ LastContactUseCase (tests pass)
  └─ AddInteractionView + timeline in FriendDetailView
  └─ "Last contacted" indicator
  └─ Simulator: add interactions, see timeline

Phase 5: Feature — Life Context
  └─ LifeContextRepository (tests pass)
  └─ AddLifeContextView + context cards in FriendDetailView
  └─ Active/past toggle
  └─ Simulator: add life context, see in detail

Phase 6: Feature — Dashboard & Intelligence
  └─ OverdueFriendsUseCase (tests pass)
  └─ FriendBriefUseCase (tests pass)
  └─ Overdue section in FriendListView
  └─ Brief/summary per friend
  └─ Simulator: see overdue section populate

Phase 7: Feature — Cloud Sync (future)
  └─ Parallel platform connectors as cloud functions
  └─ Sync engine with fan-out workers
```

---

## 8. Implementation Rules

1. **One feature at a time.** Build Phase 1 fully, then Phase 2, then Phase 3, etc. Every phase produces working, testable code.
2. **Tests before implementation** for UseCases and Repositories (TDD light — write test, see it fail, implement, see it pass).
3. **No layer skipping.** Views never import GRDB. UseCases never import SwiftUI. ViewModels never import GRDB.
4. **Every Platform case has exactly one switch** — `Platform.swift`. Adding a platform means touching one file, not five.
5. **Each feature produces:** model changes (if any) → repository (with protocol) → use case → view model → view → tests.
6. **Commit per feature**, not per file. After Phase 2 completes (Feature: Friend CRUD), commit. After Phase 3, commit. Etc.
7. **Build check after every file change.** Don't stack 5 files then discover a compilation error.

---

## 9. Validation Checklist

After each phase, run through:

- [ ] `xcodebuild -scheme FREN ... clean build` → succeeds
- [ ] `./run.sh` → app launches on simulator, no crash
- [ ] `swift test --filter [PhaseName]` → all tests pass
- [ ] New feature visible and functional in simulator
- [ ] Existing features still work (regression)
- [ ] No new compiler warnings
