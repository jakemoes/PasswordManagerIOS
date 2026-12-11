//
//  PasswordDetailView.swift
//  PasswordManager
//
//  Created by Jakob Mösenbacher on 11.12.26.
//

import SwiftUI

enum DetailAuthState: Equatable {
    case locked             // Screen 3: Vor/während Face ID
    case unlocked           // Screen 4: Nach erfolgreicher Face ID
    case cancelled          // Screen 5: Face ID abgebrochen
    case biometryChanged    // Screen 6: Face ID neu eingerichtet (unlesbar)
}

struct PasswordDetailView: View {
    @Environment(\.dismiss) private var dismiss

    let item: PasswordItem
    @State var authState: DetailAuthState = .locked
    @State private var isPasswordVisible = true
    @State private var isShowingRecreateSheet = false

    var onDelete: (PasswordItem) -> Void = { _ in }

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Benutzername")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(item.username.isEmpty ? "–" : item.username)
                        .font(.body)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Passwort")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack {
                        if authState == .unlocked && isPasswordVisible {
                            Text(item.password)
                                .font(.system(.body, design: .monospaced))
                        } else {
                            Text("••••••••••")
                                .font(.body)
                        }

                        Spacer()

                        if authState == .unlocked {
                            Button(isPasswordVisible ? "Verbergen" : "Anzeigen") {
                                isPasswordVisible.toggle()
                            }
                            .font(.subheadline)
                            .tint(.green)
                        }
                    }
                }
            }

            // Zustand 5: Face ID abgebrochen
            if authState == .cancelled {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Face ID abgebrochen")
                            .font(.subheadline.weight(.semibold))
                        Text("Das Passwort bleibt verborgen.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }

            // Zustand 6: Face ID neu eingerichtet -> Eintrag unlesbar
            if authState == .biometryChanged {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Eintrag nicht mehr lesbar")
                            .font(.subheadline.weight(.semibold))
                        Text("Face ID wurde am Gerät neu eingerichtet. Das gespeicherte Passwort ist dadurch verloren.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                .listRowBackground(Color.red.opacity(0.12))
            }
        }
        .navigationTitle(item.title)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                if authState == .cancelled {
                    Button {
                        authState = .unlocked
                        isPasswordVisible = true
                    } label: {
                        Text("Erneut versuchen")
                            .font(.headline)
                            .foregroundStyle(.green)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(.systemBackground))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.green, lineWidth: 1.5)
                            )
                    }
                }

                if authState == .biometryChanged {
                    Button {
                        isShowingRecreateSheet = true
                    } label: {
                        Text("Eintrag neu anlegen")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.green)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }

                if authState == .unlocked || authState == .biometryChanged {
                    Button(role: .destructive) {
                        onDelete(item)
                        dismiss()
                    } label: {
                        Text("Eintrag löschen")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
        .sheet(isPresented: $isShowingRecreateSheet) {
            NewEntryView { _ in
                authState = .unlocked
            }
        }
    }
}

#Preview("3 – Gesperrt") {
    NavigationStack {
        PasswordDetailView(
            item: PasswordItem(title: "GitHub", username: "mhuber", password: "••••"),
            authState: .locked
        )
    }
}

#Preview("4 – Entsperrt") {
    NavigationStack {
        PasswordDetailView(
            item: PasswordItem(title: "GitHub", username: "mhuber", password: "••••"),
            authState: .unlocked
        )
    }
}

#Preview("5 – Abgebrochen") {
    NavigationStack {
        PasswordDetailView(
            item: PasswordItem(title: "GitHub", username: "mhuber", password: "••••"),
            authState: .cancelled
        )
    }
}

#Preview("6 – Face ID neu") {
    NavigationStack {
        PasswordDetailView(
            item: PasswordItem(title: "GitHub", username: "mhuber", password: "••••"),
            authState: .biometryChanged
        )
    }
}
