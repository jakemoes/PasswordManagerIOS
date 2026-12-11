//
//  PasswordDetailView.swift
//  PasswordManager
//
//  Created by Jakob Mösenbacher on 11.12.26.
//

import SwiftUI

struct PasswordDetailView: View {
    let item: PasswordItem
    @ObservedObject var viewModel: VaultViewModel
    var onDelete: (PasswordItem) -> Void = { _ in }
    var onRecreate: ((PasswordItem, PasswordItem) -> Void)? = nil

    @Environment(\.dismiss) private var dismiss

    @State private var isPasswordVisible = true
    @State private var isShowingRecreateSheet = false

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
                        switch viewModel.detailState {
                        case .unlocked(let secret):
                            if isPasswordVisible {
                                Text(secret)
                                    .font(.system(.body, design: .monospaced))
                                    .textSelection(.enabled)
                            } else {
                                Text("••••••••••")
                                    .font(.body)
                            }

                            Spacer()

                            Button(isPasswordVisible ? "Verbergen" : "Anzeigen") {
                                isPasswordVisible.toggle()
                            }
                            .font(.subheadline)
                            .tint(.green)

                        default:
                            Text("••••••••••")
                                .font(.body)
                            Spacer()
                        }
                    }
                }
            }

            if viewModel.detailState == .cancelled {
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

            if viewModel.detailState == .biometryChanged {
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

            if viewModel.isBusy {
                Section {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text("Wird geprüft…")
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if let message = viewModel.statusMessage, viewModel.detailState != .cancelled {
                Section {
                    Text(message)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle(item.title)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                if viewModel.detailState == .cancelled {
                    Button {
                        Task {
                            await viewModel.unlock(item: item)
                        }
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
                    .disabled(viewModel.isBusy)
                }

                if viewModel.detailState == .biometryChanged {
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
                    .disabled(viewModel.isBusy)
                }

                switch viewModel.detailState {
                case .unlocked, .biometryChanged:
                    Button(role: .destructive) {
                        Task {
                            if await viewModel.deleteEntry(item) {
                                onDelete(item)
                                dismiss()
                            }
                        }
                    } label: {
                        Text("Eintrag löschen")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(viewModel.isBusy)

                case .locked, .cancelled:
                    EmptyView()
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
        .sheet(isPresented: $isShowingRecreateSheet) {
            NewEntryView(viewModel: viewModel) { newItem in
                Task {
                    _ = await viewModel.deleteEntry(item)
                    onRecreate?(item, newItem)
                    dismiss()
                }
            }
        }
        .onAppear {
            isPasswordVisible = true
            viewModel.resetDetailState()
        }
        .task(id: item.id) {
            await viewModel.unlock(item: item)
        }
    }
}

#Preview {
    NavigationStack {
        PasswordDetailView(
            item: PasswordItem(title: "GitHub", username: "mhuber", password: "••••"),
            viewModel: VaultViewModel()
        )
    }
}
