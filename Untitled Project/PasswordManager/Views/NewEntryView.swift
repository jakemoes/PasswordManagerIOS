//
//  NewEntryView.swift
//  PasswordManager
//
//  Created by Jakob Mösenbacher on 11.12.26.
//

import SwiftUI

struct NewEntryView: View {
    @ObservedObject var viewModel: VaultViewModel
    var onSave: (PasswordItem) -> Void
    var onCancel: () -> Void = {}

    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var username = ""
    @State private var password = ""

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !password.isEmpty &&
        !viewModel.isBusy
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Eintrag") {
                    TextField("Titel (z. B. GitHub)", text: $title)
                        .disabled(viewModel.isBusy)

                    TextField("Benutzername (optional)", text: $username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .disabled(viewModel.isBusy)
                }

                Section("Geheimnis") {
                    SecureField("Passwort", text: $password)
                        .disabled(viewModel.isBusy)
                }

                if viewModel.isBusy {
                    Section {
                        HStack(spacing: 10) {
                            ProgressView()
                            Text("Speichere geschützt in Keychain…")
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                if let message = viewModel.statusMessage {
                    Section {
                        Text(message)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Neuer Eintrag")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Abbrechen") {
                        onCancel()
                        dismiss()
                    }
                    .disabled(viewModel.isBusy)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Speichern") {
                        Task {
                            if let item = await viewModel.saveEntry(
                                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                                username: username.trimmingCharacters(in: .whitespacesAndNewlines),
                                password: password
                            ) {
                                onSave(item)
                                dismiss()
                            }
                        }
                    }
                    .fontWeight(.semibold)
                    .disabled(!canSave)
                }
            }
        }
    }
}

#Preview {
    NewEntryView(viewModel: VaultViewModel()) { _ in }
}
