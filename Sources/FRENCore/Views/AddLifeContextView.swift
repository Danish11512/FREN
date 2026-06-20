import SwiftUI

struct AddLifeContextView: View {
    @Environment(\.dismiss) private var dismiss
    let friendId: UUID
    let lifeContextRepo: LifeContextRepositoryProtocol
    @State private var content = ""
    @State private var category: LifeContextCategory = .personal

    private var canSave: Bool { !content.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        Form {
            Section("What's going on?") {
                TextField("e.g. Started a new job at Apple", text: $content, axis: .vertical)
                    .lineLimit(3...6)
            }
            Section {
                Picker("Category", selection: $category) {
                    ForEach(LifeContextCategory.allCases, id: \.self) { cat in
                        Text(cat.rawValue.capitalized).tag(cat)
                    }
                }
            }
        }
        .navigationTitle("Add Context")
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
            var context = LifeContext(
                friendId: friendId,
                content: content.trimmingCharacters(in: .whitespaces),
                category: category
            )
            try lifeContextRepo.save(&context)
            dismiss()
        } catch {
            print("Failed to save life context: \(error)")
        }
    }
}
