//
//  SettingsView.swift
//  BBall
//
//  Created by harry bloch on 8/28/24.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var gameManager = GameManager.shared
    @State private var tempTargetPlaytime: TimeInterval
    @Environment(\.presentationMode) var presentationMode

    init() {
        _tempTargetPlaytime = State(initialValue: GameManager.shared.settings.targetPlaytime)
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Game Settings")) {
                    HStack {
                        Text("Target Playtime")
                        Spacer()
                        TextField("Seconds", value: $tempTargetPlaytime, formatter: NumberFormatter())
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Save") {
                    saveSettings()
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }

    private func saveSettings() {
        var newSettings = gameManager.settings
        newSettings.targetPlaytime = tempTargetPlaytime
        gameManager.updateSettings(newSettings)
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
