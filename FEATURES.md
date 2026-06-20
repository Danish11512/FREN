# FREN — Feature Catalog

> How the app is organized: **CRUD half** (MVVM + Repository) for user-managed data, **Ingestion half** (Actor Pipeline) for platform-sourced data. All features are vertical slices spanning back (data), middle (logic), front (UI).

---

## Feature Map

```
┌─────────────────────────────────────────────────────────────────┐
│                         FREN APP                                 │
│                                                                  │
│  CRUD HALF (you drive it)         INGESTION HALF (auto-syncs)   │
│  ┌─────────────────────────┐     ┌────────────────────────────┐  │
│  │ A: Friend List    [MVP] │     │ F: Platform Connectors     │  │
│  │ B: Friend Detail  [MVP] │     │    (Actors, one per plat)  │  │
│  │ C: Channels       [MVP] │     │ G: SyncEngine (fan-out)   │  │
│  │ D: Interactions   [MVP] │     │ H: Activity Feed (merged) │  │
│  │ E: Life Context   [MVP] │     │ I: Cloud Sync (future)    │  │
│  └─────────────────────────┘     └────────────────────────────┘  │
│                                                                  │
│  SHARED LAYER                                                    │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │ Models (Friend, Channel, Interaction, LifeContext)       │   │
│  │ Repositories (GRDB)                                      │   │
│  │ UseCases (Overdue, Brief, LastContact, DeepLinkRouter)   │   │
│  └──────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

---

## Feature A — Friend List

The main screen. Shows all friends sorted by last contact (most overdue first). Overdue section at top.

### Architecture
```
FriendListView ──► FriendListViewModel ──► FriendRepository (GRDB)
                      │
                      └── OverdueFriendsUseCase
                      └── LastContactUseCase
```

### Visual
```
┌─────────────────────────────────────────┐
│  FREN                           [+ Add] │
│                                         │
│  OVERDUE  (3)                           │
│  ┌─ Bob — 45 days since contact ──────┐ │
│  └────────────────────────────────────┘ │
│                                         │
│  ALL FRIENDS                            │
│  ┌─ Diana          Last: 2 days ago ──┐ │
│  └────────────────────────────────────┘ │
│  ┌─ Eve            Last: 5 days ago ──┐ │
│  └────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### Actions
| Action | How | Layer |
|---|---|---|
| View list | Scroll | View |
| Tap friend | Navigate to detail | View |
| Delete friend | Swipe left → Delete | View → ViewModel → Repo |
| Add friend | Tap [+ Add] | View → Sheet |
| See overdue | Auto at top | ViewModel → UseCase |

---

## Feature B — Friend Detail

Full context dashboard for one friend: brief, channels, interactions, life context.

### Architecture
```
FriendDetailView ──► FriendDetailViewModel
                        │
                        ├── FriendRepository (get friend)
                        ├── ChannelRepository (get channels)
                        ├── InteractionRepository (get timeline)
                        ├── LifeContextRepository (get context)
                        ├── LastContactUseCase
                        └── FriendBriefUseCase
```

### Visual
```
┌─────────────────────────────────────────┐
│                               ← Friends │
│                                  Alice  │
│                                         │
│  Last contact: 12 days ago              │
│  Recent: Talked about new job ·         │
│  Moved to Berlin                        │
│                                         │
│  CHANNELS                     [+ Add]   │
│  ┌─ [T] @alice_tech  [Message] ──────┐ │
│  └────────────────────────────────────┘ │
│                                         │
│  RECENT CONVERSATIONS                   │
│  ┌─ "Talked about Swift concurrency" ─┐ │
│  │  💬 Yesterday                       │ │
│  └────────────────────────────────────┘ │
│  ┌─ "Met for coffee" ────────────────┐ │
│  │  👥 Jun 10                         │ │
│  └────────────────────────────────────┘ │
│                                         │
│  LIFE CONTEXT                  [+ Add]  │
│  ┌─ Started at Apple      [✅] ──────┐ │
│  │  WORK                               │ │
│  └────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### Actions
| Action | How | Layer |
|---|---|---|
| View brief | Auto at top | ViewModel → UseCase |
| Message friend | Tap [Message] on channel | View → DeepLinkRouter |
| Add channel | Tap [+ Add] | View → Sheet → Repo |
| Add interaction | Tap [+ Log] | View → Sheet → Repo |
| Add context | Tap [+ Add] | View → Sheet → Repo |
| Mark context done | Tap [✅] | View → ViewModel → Repo |

---

## Feature C — Platform Channels

Store how to reach a friend on each platform. Each channel has a "Message" link that opens the native app.

### Architecture
```
AddChannelView ──► ChannelRepository
ChannelRow ──► DeepLinkRouter.url(for:contactId:)
```

### Platform Support
| Platform | URL Scheme | Visual |
|---|---|---|
| iMessage | `sms://` | 🟢 Green message icon |
| WhatsApp | `https://wa.me/` | 🟢 Green phone icon |
| Telegram | `tg://resolve?domain=` | 🔵 Blue paperplane |
| Signal | `signal://` | 🔵 Blue lock icon |
| Discord | `discord://users/` | 🟣 Purple chat icon |
| Twitter/X | `twitter://dm?` | 🔵 Blue bird icon |
| Instagram | `instagram://user?` | 🟣 Purple camera icon |
| LinkedIn | `linkedin://in/` | 🔵 Blue briefcase icon |
| Other | (none) | ⚪ Gray ellipsis |

### Actions
| Action | How |
|---|---|
| Add channel | Pick platform, enter contact ID |
| Set primary | Toggle star |
| Open platform | Tap "Message" button |
| Delete channel | Swipe on row |

---

## Feature D — Interaction Tracking

Log summaries of conversations. Friend detail shows a reverse-chronological timeline with "last contacted" calculation.

### Architecture
```
AddInteractionView ──► InteractionRepository
Interaction timeline ──► LastContactUseCase
```

### Interaction Kinds
| Kind | Icon | Usage |
|---|---|---|
| Chat | 💬 `bubble.left.fill` | Text conversation |
| Call | 📞 `phone.fill` | Voice/video call |
| Meetup | 👥 `person.2.fill` | In-person meeting |
| Voice note | 🎤 `waveform` | Voice message |
| Other | ⚪ `ellipsis` | Uncategorized |

### Actions
| Action | How |
|---|---|
| Log conversation | Form: summary, kind, date |
| Edit interaction | Tap on timeline row |
| Delete interaction | Swipe on timeline row |

---

## Feature E — Life Context

Track ongoing life updates. Active items show in detail, can be marked done when outdated.

### Architecture
```
AddLifeContextView ──► LifeContextRepository
LifeContextSection ──► markInactive()
```

### Categories
| Category | Usage | Badge Color |
|---|---|---|
| Work | New job, promotion, project | 🟠 Orange |
| Personal | Relationship, hobby, pet | 🔵 Blue |
| Health | Surgery, recovery, wellness | 🟢 Green |
| Travel | Trip, move, vacation | 🟡 Yellow |
| Milestone | Birthday, wedding, graduation | 🟣 Purple |
| Other | Anything else | ⚪ Gray |

### Actions
| Action | How |
|---|---|
| Add context | Content + category picker |
| Mark done | Tap checkmark → moves to "Past" |
| View past | Expandable collapsed section |

---

## Feature F — Platform Connectors (New Architecture)

Actor-based ingestion pipeline. Each platform runs independently.

### Architecture
```
PlatformConnector (actor protocol)
    ↑
TwitterConnector ──┐
TelegramConnector ──┤──► SyncEngine (fan-out)
GitHubConnector  ──┘       │
                    ┌──────┴──────┐
                    ▼             ▼
              MergePolicy    BatchWriter
              (dedup)        (50-at-a-time)
                    │             │
                    └──────┬──────┘
                           ▼
                    InteractionRepository
                           │
                           ▼ ValueObservation
                    UI Activity Feed
```

### Visual — Activity Feed
```
┌─────────────────────────────────────────┐
│  RECENT ACTIVITY                         │
│                                         │
│  🐦 John posted "Swift concurrency     │
│      patterns"                          │
│      Twitter · 2h ago                   │
│  📨 DMed about weekend plans            │
│      Telegram · 1d ago                  │
│  ⭐ Starred your SwiftUI repo           │
│      GitHub · 2d ago                    │
└─────────────────────────────────────────┘
```

### Actions
| Action | How | Layer |
|---|---|---|
| Sync platforms | Auto on app foreground | SyncEngine |
| View merged activity | In friend detail | UI |
| Retry failed connector | Tap retry on error row | SyncEngine |

---

## Feature G — Cloud Sync (Future)

Parallel workers on the server. Fan-out to all platforms, dedup, push to device.

### Architecture
```
Cloud Sync Trigger
    │
    ▼
Orchestrator (Vapor/CloudKit)
    │
    ├── Worker: Twitter API
    ├── Worker: Telegram API
    └── Worker: GitHub API
    │
    ▼
Cloud DB upsert
    │
    ▼
Push notification → Device → Local DB
```

### Actions
| Action | How |
|---|---|
| Trigger sync | Push notification from cloud |
| View new items | Badge count on friend list |
| Offline fallback | Local DB always works |

---

## Architecture Reference

### Layer Diagram
```
┌─────────────────────────────────────────────┐
│  VIEWS (SwiftUI)                            │
│  FriendListView, FriendDetailView,          │
│  AddChannelView, AddInteractionView,        │
│  AddLifeContextView                          │
├─────────────────────────────────────────────┤
│  VIEWMODELS (@Observable)                   │
│  FriendListViewModel                        │
│  FriendDetailViewModel                      │
│  AddFriendViewModel                         │
├─────────────────────────────────────────────┤
│  USECASES (Pure Swift)                      │
│  OverdueFriendsUseCase                      │
│  FriendBriefUseCase                         │
│  LastContactUseCase                         │
│  DeepLinkRouter                             │
├─────────────────────────────────────────────┤
│  REPOSITORIES (Protocol ← GRDB Impl)        │
│  FriendRepository                           │
│  ChannelRepository                          │
│  InteractionRepository                      │
│  LifeContextRepository                      │
├─────────────────────────────────────────────┤
│  ACTORS (Ingestion only)                    │
│  SyncEngine (orchestrator)                  │
│  TwitterConnector (example)                 │
│  TelegramConnector (future)                 │
│  MergePolicy (dedup)                        │
│  BatchWriter (chunked writes)               │
├─────────────────────────────────────────────┤
│  MODELS (GRDB Codable Structs)              │
│  Friend, Channel, Interaction,              │
│  LifeContext, Platform, SyncState           │
└─────────────────────────────────────────────┘
```

### Data Flow — CRUD (existing)
```
User taps "Add Friend" → AddFriendView →
  AddFriendViewModel.save() →
    FriendRepository.save() →
      GRDB write →
        ValueObservation fires →
          FriendListView re-renders
```

### Data Flow — Ingestion (new)
```
App foreground → SyncEngine.syncAll() →
  withThrowingTaskGroup {
    TwitterConnector.fetchUpdates()  │
    TelegramConnector.fetchUpdates() │ ← parallel
    GitHubConnector.fetchUpdates()   │
  } →
  MergePolicy.deduplicate() →
  BatchWriter.write() →
  ValueObservation fires →
  UI re-renders
```

---

## Feature Status

| Feature | Status | Phase |
|---|---|---|
| A: Friend List | ✅ Built | MVP |
| B: Friend Detail | ✅ Built | MVP |
| C: Channels | ✅ Built | MVP |
| D: Interactions | ✅ Built | MVP |
| E: Life Context | ✅ Built | MVP |
| F: Connectors | 📝 Planned | Phase 2 |
| G: Cloud Sync | 🔮 Future | Phase 4 |

### Polish Remaining (Phase 1)
```
P1.1  Edit channel               (tap row → edit form)
P1.2  Delete channel              (swipe on row)
P1.3  Edit interaction            (tap on timeline row)
P1.4  Delete interaction          (swipe on timeline row)
P1.5  Past context section        (collapsible in detail)
P1.6  Search bar                  (filter friend list)
P1.7  Empty states                (no friends, no channels, etc.)
```
