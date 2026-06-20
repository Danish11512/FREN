import SwiftUI

struct AddChannelView: View {
    @Environment(\.dismiss) private var dismiss
    let friendId: UUID
    let channelRepo: ChannelRepositoryProtocol
    var existingChannel: Channel?  // nil = create, non-nil = edit
    @State private var selectedPlatform: Platform = .telegram
    @State private var contactId = ""
    @State private var displayName = ""
    @State private var isPrimary = false

    private var canSave: Bool { !contactId.trimmingCharacters(in: .whitespaces).isEmpty }
    private var isEditing: Bool { existingChannel != nil }

    init(friendId: UUID, channelRepo: ChannelRepositoryProtocol, existingChannel: Channel? = nil) {
        self.friendId = friendId
        self.channelRepo = channelRepo
        self.existingChannel = existingChannel
        if let channel = existingChannel {
            self._selectedPlatform = State(initialValue: channel.platform)
            self._contactId = State(initialValue: channel.contactId)
            self._displayName = State(initialValue: channel.displayName ?? "")
            self._isPrimary = State(initialValue: channel.isPrimary)
        }
    }

    var body: some View {
        Form {
            Section("Platform") {
                Picker("Platform", selection: $selectedPlatform) {
                    ForEach(Platform.allCases, id: \.self) { platform in
                        Label(platform.displayName, systemImage: platform.iconName)
                            .tag(platform)
                    }
                }
            }
            Section("Contact Info") {
                TextField("Username / Phone / ID", text: $contactId)
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    #endif
                TextField("Display Name (optional)", text: $displayName)
            }
            Section {
                Toggle("Primary Channel", isOn: $isPrimary)
            }
        }
        .navigationTitle(isEditing ? "Edit Channel" : "Add Channel")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }
                    .disabled(!canSave)
            }
        }
    }

    private func save() {
        do {
            var channel: Channel
            if let existing = existingChannel {
                channel = Channel(
                    id: existing.id,  // preserve ID for update
                    friendId: existing.friendId,
                    platform: selectedPlatform,
                    contactId: contactId.trimmingCharacters(in: .whitespaces),
                    displayName: displayName.isEmpty ? nil : displayName,
                    isPrimary: isPrimary,
                    createdAt: existing.createdAt,  // preserve original creation date
                    updatedAt: Date()
                )
            } else {
                channel = Channel(
                    friendId: friendId,
                    platform: selectedPlatform,
                    contactId: contactId.trimmingCharacters(in: .whitespaces),
                    displayName: displayName.isEmpty ? nil : displayName,
                    isPrimary: isPrimary
                )
            }
            try channelRepo.save(&channel)
            dismiss()
        } catch {
            print("Failed to save channel: \(error)")
        }
    }
}
