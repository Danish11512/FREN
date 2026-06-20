import SwiftUI

struct FriendDetailView: View {
    @State private var viewModel: FriendDetailViewModel
    let friendId: UUID

    init(friendRepo: FriendRepositoryProtocol, channelRepo: ChannelRepositoryProtocol,
         interactionRepo: InteractionRepositoryProtocol, lifeContextRepo: LifeContextRepositoryProtocol,
         friendId: UUID) {
        self._viewModel = State(
            initialValue: FriendDetailViewModel(
                friendRepo: friendRepo, channelRepo: channelRepo,
                interactionRepo: interactionRepo, lifeContextRepo: lifeContextRepo
            )
        )
        self.friendId = friendId
    }

    var body: some View {
        List {
            briefSection
            channelsSection
            interactionsSection
            lifeContextSection
        }
        .navigationTitle(viewModel.friend?.name ?? "Friend")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
        .onAppear { viewModel.load(friendId: friendId) }
    }

    // MARK: - Brief

    private var briefSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                if let date = viewModel.lastContactDate {
                    Label("Last contact: \(DateFormatter.relative.string(from: date))",
                          systemImage: "clock")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Text(viewModel.brief)
                    .font(.body)
            }
        }
    }

    // MARK: - Channels

    private var channelsSection: some View {
        Section {
            ForEach(viewModel.channels) { channel in
                NavigationLink {
                    AddChannelView(
                        friendId: friendId,
                        channelRepo: viewModel.channelRepo,
                        existingChannel: channel
                    )
                } label: {
                    ChannelRow(channel: channel)
                }
            }
            NavigationLink {
                AddChannelView(friendId: friendId, channelRepo: viewModel.channelRepo)
            } label: {
                Label("Add Channel", systemImage: "plus.circle")
            }
        }
    }

    // MARK: - Interactions

    private var interactionsSection: some View {
        Section("Recent Conversations") {
            if viewModel.interactions.isEmpty {
                Text("No interactions recorded")
                    .foregroundStyle(.secondary)
            }
            ForEach(viewModel.interactions) { interaction in
                VStack(alignment: .leading, spacing: 4) {
                    Text(interaction.summary)
                        .font(.body)
                    HStack {
                        Label(interaction.kind.rawValue.replacingOccurrences(of: "_", with: " "),
                              systemImage: icon(for: interaction.kind))
                            .font(.caption)
                        Spacer()
                        Text(DateFormatter.relative.string(from: interaction.occurredAt))
                            .font(.caption)
                    }
                    .foregroundStyle(.secondary)
                }
            }
            NavigationLink {
                AddInteractionView(friendId: friendId, interactionRepo: viewModel.interactionRepo)
            } label: {
                Label("Log Conversation", systemImage: "plus.circle")
            }
        }
    }

    // MARK: - Life Context

    private var lifeContextSection: some View {
        Section("Life Context") {
            if viewModel.activeContexts.isEmpty {
                Text("No context recorded")
                    .foregroundStyle(.secondary)
            }
            ForEach(viewModel.activeContexts) { context in
                HStack {
                    VStack(alignment: .leading) {
                        Text(context.content)
                            .font(.body)
                        Text(context.category.rawValue.capitalized)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Done", systemImage: "checkmark.circle") {
                        viewModel.markContextInactive(context.id)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.green)
                }
            }
            NavigationLink {
                AddLifeContextView(friendId: friendId, lifeContextRepo: viewModel.lifeContextRepo)
            } label: {
                Label("Add Context", systemImage: "plus.circle")
            }
        }
    }

    private func icon(for kind: InteractionKind) -> String {
        switch kind {
        case .chat:      return "bubble.left.fill"
        case .call:      return "phone.fill"
        case .meetup:    return "person.2.fill"
        case .voiceNote: return "waveform"
        case .other:     return "ellipsis"
        }
    }
}

// MARK: - Channel Row

struct ChannelRow: View {
    let channel: Channel

    var body: some View {
        HStack {
            Circle()
                .fill(channel.platform.color)
                .frame(width: 32, height: 32)
                .overlay {
                    Image(systemName: channel.platform.iconName)
                        .font(.caption)
                        .foregroundStyle(.white)
                }
            VStack(alignment: .leading) {
                Text(channel.displayName ?? channel.platform.displayName)
                    .font(.body)
                Text(channel.contactId)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if channel.isPrimary {
                Image(systemName: "star.fill")
                    .font(.caption)
                    .foregroundStyle(.yellow)
            }
            if let url = DeepLinkRouter.url(for: channel.platform, contactId: channel.contactId) {
                Link(destination: url) {
                    Label("Message", systemImage: "arrow.up.right")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
            }
        }
    }
}
