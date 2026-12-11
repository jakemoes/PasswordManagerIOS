//
//  KeychainStore.swift
//  PasswordManager
//
//  Created by Jakob Mösenbacher on 11.12.26.
//

import Foundation
import LocalAuthentication
import Security

enum KeychainError: Error {
    case status(OSStatus)
    case invalidData
    case accessControl
}

actor KeychainStore {
    private let service = "at.fhj.msd.vault"

    private func baseQuery(account: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }

    private func string(from result: CFTypeRef?) throws -> String {
        guard let data = result as? Data,
              let value = String(data: data, encoding: .utf8)
        else {
            throw KeychainError.invalidData
        }
        return value
    }

    func delete(account: String) throws {
        let query = baseQuery(account: account)
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.status(status)
        }
    }

    private func faceIDAccess() throws -> SecAccessControl {
        var error: Unmanaged<CFError>?
        guard let access = SecAccessControlCreateWithFlags(
            nil,
            kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
            .biometryCurrentSet,
            &error
        ) else {
            _ = error?.takeRetainedValue()
            throw KeychainError.accessControl
        }
        return access
    }

    func saveProtected(_ value: String, account: String) throws {
        try delete(account: account)

        var add = baseQuery(account: account)
        add[kSecValueData as String] = Data(value.utf8)
        add[kSecAttrAccessControl as String] = try faceIDAccess()

        let status = SecItemAdd(add as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw KeychainError.status(status)
        }
    }

    private func protectedQuery(account: String) -> [String: Any] {
        let context = LAContext()
        context.localizedReason = "Passwort anzeigen"

        var query = baseQuery(account: account)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        query[kSecUseAuthenticationContext as String] = context
        return query
    }

    func loadProtected(account: String) throws -> String {
        let query = protectedQuery(account: account)
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess else {
            throw KeychainError.status(status)
        }
        return try string(from: result)
    }
}
