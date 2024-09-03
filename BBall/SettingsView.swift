//
//  SettingsView.swift
//  BBall
//
//  Created by harry bloch on 8/28/24.
//

import SwiftUI

struct SettingsView: View {
    @Binding var targetPlaytime: TimeInterval // Binding to the target playtime

    var body: some View {
        VStack {
            Text("Settings")
                .font(.headline)
                .padding()

            HStack {
                Text("Target Playtime (seconds):")
                TextField("Enter seconds", value: $targetPlaytime, formatter: NumberFormatter())
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .keyboardType(.numberPad)
                    .frame(width: 100)
            }
            .padding()

            Button("Save") {
                // Dismiss the settings view
            }
            .padding()
        }
        .padding()
    }
}

#Preview {
    SettingsView(targetPlaytime: .constant(10))
}
