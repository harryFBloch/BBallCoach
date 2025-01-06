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
    @State private var trackingMode: TrackingMode
    @State private var targetQuarters: Int
    @State private var quarterLength: Int
    @State private var showingTerms = false
    @State private var showingPrivacy = false

    init() {
        _targetPlaytime = State(initialValue: GameManager.shared.settings.targetPlaytime)
        _trackingMode = State(initialValue: GameManager.shared.settings.trackingMode)
        _targetQuarters = State(initialValue: GameManager.shared.settings.targetQuartersPerPlayer)
        _quarterLength = State(initialValue: GameManager.shared.settings.quarterLengthMinutes)
    }

    var body: some View {
        NavigationView {
            VStack {
                Section(header: Text("Game Settings").themedForeground()) {
                    // Tracking Mode Picker
                    HStack {
                        Text("Tracking Mode").themedForeground()
                        Spacer()
                        Picker("Mode", selection: $trackingMode) {
                            Text("Time Based").tag(TrackingMode.time)
                            Text("Quarters").tag(TrackingMode.quarters)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        .frame(width: 200)
                        .onChange(of: trackingMode) { oldValue, newValue in
                            updateSettings()
                        }
                    }
                    .padding(.vertical)
                    
                    if trackingMode == .time {
                        // Existing time settings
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
                                .onChange(of: targetPlaytime) { oldValue, newValue in
                                    updateSettings()
                                }
                                .themedForeground()
                            Text("seconds")
                                .foregroundColor(Theme.text)
                        }
                    } else {
                        // Quarters settings
                        VStack(spacing: 16) {
                            HStack {
                                Text("Target Quarters Per Player")
                                    .themedForeground()
                                Spacer()
                                Picker("Target Quarters", selection: $targetQuarters) {
                                    ForEach([1, 2, 3, 4], id: \.self) { num in
                                        Text("\(num)").tag(num)
                                    }
                                }
                                .frame(width: 100)
                                .onChange(of: targetQuarters) { oldValue, newValue in
                                    updateSettings()
                                }
                            }
                            
                            HStack {
                                Text("Quarter Length")
                                    .themedForeground()
                                Spacer()
                                TextField("Minutes", value: $quarterLength, formatter: NumberFormatter())
                                    .keyboardType(.numberPad)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 100)
                                    .padding(8)
                                    .background(Color.gray.opacity(0.2))
                                    .cornerRadius(8)
                                    .onChange(of: quarterLength) { oldValue, newValue in
                                        // Ensure value is between 1 and 12
                                        let validValue = min(max(newValue ?? 8, 1), 12)
                                        if validValue != quarterLength {
                                            quarterLength = validValue
                                        }
                                        updateSettings()
                                    }
                                    .themedForeground()
                                Text("minutes")
                                    .foregroundColor(Theme.text)
                            }
                        }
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

    private func updateSettings() {
        var newSettings = gameManager.settings
        newSettings.targetPlaytime = targetPlaytime
        newSettings.trackingMode = trackingMode
        newSettings.targetQuartersPerPlayer = targetQuarters
        newSettings.quarterLengthMinutes = quarterLength
        gameManager.updateSettings(newSettings)
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
