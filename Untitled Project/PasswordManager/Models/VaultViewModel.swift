//
//  VaultViewModel.swift
//  PasswordManager
//
//  Created by Jakob Mösenbacher on 11.12.26.
//

import Combine
import Foundation
import LocalAuthentication
import Security

enum DetailSecretState: Equatable {
    case locked
    case unlocked(String)
    case cancelled
    case biometryChanged
}

@MainActor
final class VaultViewModel: ObservableObject {
    @Published var isBusy = false
    @Published var statusMessage: String?
    @Published var detailState: DetailSecretState = .locked

    private let store: KeychainStore

    init(store: KeychainStore = KeychainStore()) {
        self.store = store
    }

    func saveEntry(title: String, username: String, password: String) async -> PasswordItem? {
        guard !isBusy else { return nil }
        isBusy = true
        statusMessage = nil
        defer { isBusy = false }

        let item = PasswordItem(title: title, username: username, password: "••••")

        do {
            try await store.saveProtected(password, account: item.id.uuidString)
            statusMessage = "Gespeichert"
            return item
        } catch let error as KeychainError {
            statusMessage = mapSaveError(error)
            return nil
        } catch {
            statusMessage = "Speichern fehlgeschlagen"
            return nil
        }
    }

    func unlock(item: PasswordItem) async {
        guard !isBusy else { return }
        isBusy = true
        statusMessage = nil
        defer { isBusy = false }

        do {
            let secret = try await store.loadProtected(account: item.id.uuidString)
            detailState = .unlocked(secret)
        } catch let error as KeychainError {
            handleLoadError(error)
        } catch {
            statusMessage = "Laden fehlgeschlagen"
        }
    }

    func resetDetailState() {
        detailState = .locked
        statusMessage = nil
    }

    func deleteEntry(_ item: PasswordItem) async -> Bool {
        guard !isBusy else { return false }
        isBusy = true
        statusMessage = nil
        defer { isBusy = false }

        do {
            try await store.delete(account: item.id.uuidString)
            statusMessage = "Gelöscht"
            return true
        } catch let error as KeychainError {
            statusMessage = "Fehler beim Löschen: \(error)"
            return false
        } catch {
            statusMessage = "Löschen fehlgeschlagen"
            return false
        }
    }

    private func handleLoadError(_ error: KeychainError) {
        switch error {
        case .status(let code) where code == errSecUserCanceled:
            detailState = .cancelled
        case .status(let code) where code == errSecItemNotFound || code == errSecAuthFailed:
            detailState = .biometryChanged
        case .accessControl, .invalidData:
            detailState = .biometryChanged
        case .status(let code):
            detailState = .biometryChanged
            statusMessage = "Fehler (\(code))"
        }
    }

    private func mapSaveError(_ error: KeychainError) -> String {
        switch error {
        case .status(let code) where code == errSecDuplicateItem:
            return "Eintrag existiert bereits"
        case .status(let code):
            return "Speichern fehlgeschlagen (\(code))"
        case .accessControl:
            return "Face-ID-Regel fehlgeschlagen"
        case .invalidData:
            return "Ungültige Daten"
        }
    }
}
