//
//  NewEntryView.swift
//  PasswordManager
//
//  Created by Jakob Mösenbacher on 11.12.26.
//

import SwiftUI

struct NewEntryView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var username = ""
    @State private var password = ""

    var onSave: (PasswordItem) -> Void = { _ in }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !password.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Titel")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        TextField("Titel eingeben", text: $title)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Benutzername")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        TextField("Benutzername eingeben", text: $username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Passwort")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        SecureField("Passwort eingeben", text: $password)
                    }
                } footer: {
                    Text("Das Passwort wird mit Face ID geschützt. Ein Gerätecode muss eingerichtet sein.")
                        .padding(.top, 4)
                }
            }
            .navigationTitle("Neuer Eintrag")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                    .tint(.green)
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    let item = PasswordItem(
                        title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                        username: username.trimmingCharacters(in: .whitespacesAndNewlines),
                        password: password
                    )
                    onSave(item)
                    dismiss()
                } label: {
                    Text("Speichern")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(canSave ? Color.green : Color.green.opacity(0.4))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(!canSave)
                .padding(.horizontal)
                .padding(.bottom, 8)
            }
        }
    }
}

#Preview {
    NewEntryView()
}
