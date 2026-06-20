import SwiftUI

struct AddChannelView: View {
    @Environment(\.dismiss) private var dismiss
    let friendId: UUID
    let channelRepo: ChannelRepositoryProtocol
    @State private var selectedPlatform: Platform = .telegram
    @State private var contactId = ""
    @State private var displayName = ""
    @State private var isPrimary = false

    private var canSave: Bool { !contactId.trimmingCharacters(in: .whitespaces).isEmpty }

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
        .navigationTitle("Add Channel")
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
            var channel = Channel(
                friendId: friendId,
                platform: selectedPlatform,
                contactId: contactId.trimmingCharacters(in: .whitespaces),
                displayName: displayName.isEmpty ? nil : displayName,
                isPrimary: isPrimary
            )
            try channelRepo.save(&channel)
            dismiss()
        } catch {
            print("Failed to save channel: \(error)")
        }
    }
}
