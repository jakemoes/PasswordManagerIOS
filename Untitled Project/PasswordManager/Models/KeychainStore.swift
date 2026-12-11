//
//  KeychainStore.swift
//  PasswordManager
//
//  Created by Jakob Mösenbacher on 11.12.26.
//

import Foundation
import Security

enum KeychainError: Error {
    case status(OSStatus)
    case invalidData
    case accessControl
}

final class KeychainStore {
    private let service = "at.fhj.nmd.vault"

    private func baseQuery(account: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }

    func save(value: String, account: String) throws {
        var add = baseQuery(account: account)
        add[kSecValueData as String] = Data(value.utf8)
        add[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly

        let status = SecItemAdd(add as CFDictionary, nil)
        if status == errSecDuplicateItem {
            try update(value: value, account: account)
        } else if status != errSecSuccess {
            throw KeychainError.status(status)
        }
    }

    private func update(value: String, account: String) throws {
        let query = baseQuery(account: account)
        let changes: [String: Any] = [
            kSecValueData as String: Data(value.utf8)
        ]

        let status = SecItemUpdate(query as CFDictionary, changes as CFDictionary)
        guard status == errSecSuccess else {
            throw KeychainError.status(status)
        }
    }

    func load(account: String) throws -> String? {
        var query = baseQuery(account: account)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        if status == errSecItemNotFound {
            return nil
        }

        guard status == errSecSuccess else {
            throw KeychainError.status(status)
        }

        return try string(from: result)
    }

    private func string(from result: CFTypeRef?) throws -> String {
        guard let data = result as? Data,
              let text = String(data: data, encoding: .utf8) else {
            throw KeychainError.invalidData
        }
        return text
    }
    
    func delete(account: String) throws {
            let query = baseQuery(account: account)
            let status = SecItemDelete(query as CFDictionary)
            guard status == errSecSuccess || status == errSecItemNotFound else {
                throw KeychainError.status(status)
            }
        }
}
