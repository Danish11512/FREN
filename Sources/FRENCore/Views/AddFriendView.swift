import SwiftUI

struct AddFriendView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: AddFriendViewModel
    var onSave: (() -> Void)?

    init(viewModel: AddFriendViewModel, onSave: (() -> Void)? = nil) {
        self._viewModel = State(initialValue: viewModel)
        self.onSave = onSave
    }

    var body: some View {
        Form {
            TextField("Name", text: $viewModel.name)
                .autocorrectionDisabled()
            TextField("Notes (optional)", text: $viewModel.notes, axis: .vertical)
                .lineLimit(3...6)
        }
        .navigationTitle("Add Friend")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    do {
                        _ = try viewModel.save()
                        onSave?()
                        dismiss()
                    } catch {
                        viewModel.error = error.localizedDescription
                    }
                }
                .disabled(!viewModel.canSave)
            }
        }
        .alert("Error", isPresented: .init(get: { viewModel.error != nil },
                                           set: { if !$0 { viewModel.error = nil } })) {
            Text(viewModel.error ?? "")
        }
    }
}
