//
//  SettingsView.swift
//  BBall
//
//  Created by harry bloch on 8/28/24.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var gameManager = GameManager.shared
    @State private var targetPlaytime: TimeInterval

    init() {
        _targetPlaytime = State(initialValue: GameManager.shared.settings.targetPlaytime)
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Game Settings")) {
                    HStack {
                        Text("Target Playtime")
                        Spacer()
                        TextField("Seconds", value: $targetPlaytime, formatter: NumberFormatter())
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                            .onChange(of: targetPlaytime) { newValue in
                                updateSettings(newValue)
                            }
                        Text("seconds")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section {
                    HStack {
                        Button("Terms of Service") {
                            // Action for Terms of Service
                        }
                        Spacer()
                        Button("Privacy Policy") {
                            // Action for Privacy Policy
                        }
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }

    private func updateSettings(_ newValue: TimeInterval) {
        var newSettings = gameManager.settings
        newSettings.targetPlaytime = newValue
        gameManager.updateSettings(newSettings)
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
