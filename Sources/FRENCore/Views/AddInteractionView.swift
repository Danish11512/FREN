import SwiftUI

struct AddInteractionView: View {
    @Environment(\.dismiss) private var dismiss
    let friendId: UUID
    let interactionRepo: InteractionRepositoryProtocol
    @State private var summary = ""
    @State private var kind: InteractionKind = .chat
    @State private var occurredAt = Date()

    private var canSave: Bool { !summary.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        Form {
            Section("What did you talk about?") {
                TextField("Summary", text: $summary, axis: .vertical)
                    .lineLimit(3...6)
            }
            Section {
                Picker("Type", selection: $kind) {
                    ForEach(InteractionKind.allCases, id: \.self) { k in
                        Text(k.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)
                            .tag(k)
                    }
                }
                DatePicker("Date", selection: $occurredAt, displayedComponents: .date)
            }
        }
        .navigationTitle("Log Conversation")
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
            var interaction = Interaction(
                friendId: friendId,
                summary: summary.trimmingCharacters(in: .whitespaces),
                kind: kind,
                occurredAt: occurredAt
            )
            try interactionRepo.save(&interaction)
            dismiss()
        } catch {
            print("Failed to save interaction: \(error)")
        }
    }
}
