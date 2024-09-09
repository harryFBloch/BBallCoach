//
//  SettingsView.swift
//  BBall
//
//  Created by harry bloch on 8/28/24.
//

import SwiftUI

enum SheetContent {
    case terms, privacy
}

struct SettingsView: View {
    @ObservedObject var gameManager = GameManager.shared
    @State private var tempTargetPlaytime: TimeInterval
    @Environment(\.presentationMode) var presentationMode
    @State private var sheetContent: SheetContent?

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
                
                Section() {
                    HStack {
                        Button("Terms of Service") {
                            sheetContent = .terms
                        }
                        Spacer()
                        Button("Privacy Policy") {
                            sheetContent = .privacy
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarItems(
                trailing: Button("Save") {
                    saveSettings()
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .sheet(item: $sheetContent) { content in
                NavigationView {
                    Group {
                        if content == .terms {
                            TermsView()
                        } else {
                            PrivacyView()
                        }
                    }
                    .navigationBarItems(trailing: Button("Close") {
                        sheetContent = nil
                    })
                }
            }
        }
    }

    private func saveSettings() {
        var newSettings = gameManager.settings
        newSettings.targetPlaytime = tempTargetPlaytime
        gameManager.updateSettings(newSettings)
    }
}

extension SheetContent: Identifiable {
    var id: Self { self }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
