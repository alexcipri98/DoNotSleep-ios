//
//  StatusCardView.swift
//  DoNotSleep
//
//  Created by Alex Ciprian lopez on 31/1/26.
//

import SwiftUI

struct StatusCardView: View {

    let icon: String
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading) {
            Label(title, systemImage: icon)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.headline)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(14)
    }
}

#Preview {
    StatusCardView(
        icon: "shield",
        title: "Protección",
        value: "Inactive"
    )
}
