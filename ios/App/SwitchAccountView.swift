import PSNProfileKit
import SwiftUI

struct SwitchAccountView: View {
    private let onSwitched: () -> Void
    @State private var model: SwitchAccountModel
    @State private var psnId = ""

    init(repository: ProfileRepository, onSwitched: @escaping () -> Void) {
        _model = State(initialValue: SwitchAccountModel(repository: repository))
        self.onSwitched = onSwitched
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                TextField(model.currentUser ?? "PSN ID", text: $psnId)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .onSubmit(submit)
                    .frame(maxWidth: 260)

                Button("Switch PSN ID", action: submit)
                    .buttonStyle(.borderedProminent)
                    .disabled(psnId.trimmingCharacters(in: .whitespaces).isEmpty || model.isSwitching)

                if model.isSwitching {
                    ProgressView()
                }
            }
            .padding()
            .navigationTitle("Switch PSN Account")
            .navigationBarTitleDisplayMode(.inline)
            .task { await model.load() }
        }
    }

    private func submit() {
        Task {
            guard await model.switchAccount(to: psnId) else { return }
            psnId = ""
            onSwitched()
        }
    }
}
