import SwiftUI

public struct FriendListView: View {
    @State private var viewModel: FriendListViewModel
    @State private var showAddFriend = false
    let channelRepo: ChannelRepositoryProtocol
    let interactionRepo: InteractionRepositoryProtocol
    let lifeContextRepo: LifeContextRepositoryProtocol

    public init(friendRepo: FriendRepositoryProtocol, channelRepo: ChannelRepositoryProtocol,
         interactionRepo: InteractionRepositoryProtocol, lifeContextRepo: LifeContextRepositoryProtocol) {
        self._viewModel = State(
            initialValue: FriendListViewModel(friendRepo: friendRepo, interactionRepo: interactionRepo)
        )
        self.channelRepo = channelRepo
        self.interactionRepo = interactionRepo
        self.lifeContextRepo = lifeContextRepo
    }

    public var body: some View {
        NavigationStack {
            List {
                if !viewModel.overdueFriends.isEmpty {
                    overdueSection
                }
                friendsSection
            }
            .navigationTitle("FREN")
            .toolbar { toolbarContent }
            .sheet(isPresented: $showAddFriend) { addFriendSheet }
            .onAppear { viewModel.load() }
            .overlay { emptyOverlay }
        }
    }

    private var overdueSection: some View {
        Section("Overdue") {
            ForEach(viewModel.overdueFriends, id: \.friend.id) { item in
                NavigationLink {
                    FriendDetailView(
                        friendRepo: viewModel.friendRepo,
                        channelRepo: channelRepo,
                        interactionRepo: interactionRepo,
                        lifeContextRepo: lifeContextRepo,
                        friendId: item.friend.id
                    )
                } label: {
                    FriendRowView(friend: item.friend, subtitle: "\(item.daysSinceContact) days since contact")
                }
            }
        }
    }

    private var friendsSection: some View {
        Section("All Friends") {
            ForEach(viewModel.friends, id: \.friend.id) { item in
                NavigationLink {
                    FriendDetailView(
                        friendRepo: viewModel.friendRepo,
                        channelRepo: channelRepo,
                        interactionRepo: interactionRepo,
                        lifeContextRepo: lifeContextRepo,
                        friendId: item.friend.id
                    )
                } label: {
                    FriendRowView(friend: item.friend, lastContact: item.lastContact)
                }
                .swipeActions(edge: .trailing) {
                    Button("Delete", role: .destructive) {
                        viewModel.deleteFriend(item.friend.id)
                    }
                }
            }
        }
    }

    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button("Add", systemImage: "plus") { showAddFriend = true }
        }
    }

    private var addFriendSheet: some View {
        NavigationStack {
            AddFriendView(
                viewModel: AddFriendViewModel(friendRepo: viewModel.friendRepo),
                onSave: { viewModel.load() }
            )
        }
    }

    private var emptyOverlay: some View {
        Group {
            if viewModel.friends.isEmpty && !viewModel.isLoading {
                ContentUnavailableView(
                    "No Friends Yet",
                    systemImage: "person.slash",
                    description: Text("Add a friend to get started.")
                )
            }
        }
    }
}

// MARK: - Row

struct FriendRowView: View {
    let friend: Friend
    var lastContact: Date? = nil
    var subtitle: String? = nil

    var body: some View {
        HStack {
            Image(systemName: "person.circle.fill")
                .font(.title2)
                .foregroundStyle(.tint)
            VStack(alignment: .leading) {
                Text(friend.name)
                    .font(.body)
                if let sub = subtitle {
                    Text(sub)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else if let date = lastContact {
                    Text("Last contact: \(DateFormatter.relative.string(from: date))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("No recorded contact")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }
}
