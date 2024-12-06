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
    @State private var showingTerms = false
    @State private var showingPrivacy = false

    init() {
        _targetPlaytime = State(initialValue: GameManager.shared.settings.targetPlaytime)
    }

    var body: some View {
        NavigationView {
            VStack {
                Section(header: Text("Game Settings").themedForeground()) {
                    HStack {
                        Text("Target Playtime").themedForeground()
                        Spacer()
                        TextField("Seconds", value: $targetPlaytime, formatter: NumberFormatter())
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                            .padding(8)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(8)
                            .onChange(of: targetPlaytime) { newValue in
                                updateSettings(newValue)
                            }
                            .themedForeground()
                        Text("seconds")
                            .foregroundColor(Theme.text)
                    }
                }
                .padding()
                
                Section {
                    HStack {
                        Button("Terms of Service") {
                            showingTerms = true
                        }
                        .themedButton()
                        Spacer()
                        Button("Privacy Policy") {
                            showingPrivacy = true
                        }
                        .themedButton()
                    }
                }
                .padding()
                
                Spacer()
            }
            .navigationTitle("Settings")
            .themedBackground()
            .sheet(isPresented: $showingTerms) {
                NavigationView {
                    TermsView()
                        .themedBackground()
                        .themedForeground()
                }
            }
            .sheet(isPresented: $showingPrivacy) {
                NavigationView {
                    PrivacyView()
                        .themedBackground()
                        .themedForeground()
                }
            }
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
