//
//  PasswordListView.swift
//  PasswordManager
//
//  Created by Jakob Mösenbacher on 11.12.26.
//

import SwiftUI

struct PasswordListView: View {
    let items: [PasswordItem]
    var onAddTapped: () -> Void = {}
    var onSelectItem: (PasswordItem) -> Void = { _ in }

    var body: some View {
        List(items) { item in
            Button {
                onSelectItem(item)
            } label: {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.green.opacity(0.12))
                            .frame(width: 36, height: 36)

                        Image(systemName: "lock.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.green)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.primary)

                        Text(item.username.isEmpty ? "–" : item.username)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
            .buttonStyle(.plain)
        }
        .listStyle(.insetGrouped)
        .tint(.green)
        .navigationTitle("Passwörter")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    onAddTapped()
                } label: {
                    Image(systemName: "plus")
                        .fontWeight(.semibold)
                        .foregroundStyle(.green)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        PasswordListView(
            items: [
                PasswordItem(title: "GitHub", username: "jekeMoe", password: "1234"),
                PasswordItem(title: "Moodle FH", username: "jake.moe", password: "••••"),
                PasswordItem(title: "WLAN Zuhause", username: "", password: "1234")
            ]
        )
    }
}
