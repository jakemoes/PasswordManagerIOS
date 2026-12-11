//
//  PasswordItem.swift
//  PasswordManager
//
//  Created by Jakob Mösenbacher on 11.12.26.
//

import Foundation

struct PasswordItem: Identifiable, Hashable {
    let id: UUID
    var title: String
    var username: String
    var password: String

    init(id: UUID = UUID(), title: String, username: String, password: String) {
        self.id = id
        self.title = title
        self.username = username
        self.password = password
    }
}
