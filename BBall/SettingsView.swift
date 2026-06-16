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
    @State private var lowTimeColor: String
    @State private var mediumTimeColor: String
    @State private var highTimeColor: String
    @State private var showingTerms = false
    @State private var showingPrivacy = false

    init() {
        _targetPlaytime = State(initialValue: GameManager.shared.settings.targetPlaytime)
        _trackingMode = State(initialValue: GameManager.shared.settings.trackingMode)
        _targetQuarters = State(initialValue: GameManager.shared.settings.targetQuartersPerPlayer)
        _quarterLength = State(initialValue: GameManager.shared.settings.quarterLengthMinutes)
        _lowTimeColor = State(initialValue: GameManager.shared.settings.lowTimeColor)
        _mediumTimeColor = State(initialValue: GameManager.shared.settings.mediumTimeColor)
        _highTimeColor = State(initialValue: GameManager.shared.settings.highTimeColor)
    }

    var body: some View {
        NavigationView {
            VStack {
                Section(header: Text("Game Settings")
                    .font(.title)
                    .themedForeground()) {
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
                                        let validValue = min(max(newValue, 1), 12)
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
                
                Section(header: Text("Color Settings")
                    .font(.title)
                    .themedForeground()) {
                    VStack(spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Below Target").themedForeground()
                                Text("Less than 50% played")
                                    .font(.caption)
                                    .foregroundColor(Theme.text.opacity(0.6))
                            }
                            Spacer()
                            ColorPicker("", selection: Binding(
                                get: { Theme.colorFromString(lowTimeColor) },
                                set: { newColor in
                                    lowTimeColor = Theme.hexString(from: newColor)
                                    updateSettings()
                                }
                            ))
                            .labelsHidden()
                        }
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Approaching Target").themedForeground()
                                Text("50-99% played")
                                    .font(.caption)
                                    .foregroundColor(Theme.text.opacity(0.6))
                            }
                            Spacer()
                            ColorPicker("", selection: Binding(
                                get: { Theme.colorFromString(mediumTimeColor) },
                                set: { newColor in
                                    mediumTimeColor = Theme.hexString(from: newColor)
                                    updateSettings()
                                }
                            ))
                            .labelsHidden()
                        }
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Target Met").themedForeground()
                                Text("100% or more played")
                                    .font(.caption)
                                    .foregroundColor(Theme.text.opacity(0.6))
                            }
                            Spacer()
                            ColorPicker("", selection: Binding(
                                get: { Theme.colorFromString(highTimeColor) },
                                set: { newColor in
                                    highTimeColor = Theme.hexString(from: newColor)
                                    updateSettings()
                                }
                            ))
                            .labelsHidden()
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
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func updateSettings() {
        var newSettings = gameManager.settings
        newSettings.targetPlaytime = targetPlaytime
        newSettings.trackingMode = trackingMode
        newSettings.targetQuartersPerPlayer = targetQuarters
        newSettings.quarterLengthMinutes = quarterLength
        newSettings.lowTimeColor = lowTimeColor
        newSettings.mediumTimeColor = mediumTimeColor
        newSettings.highTimeColor = highTimeColor
        gameManager.updateSettings(newSettings)
    }
    
    private func colorNameFromColor(_ color: Color) -> String {
        // Find the closest matching color name from available colors
        for (name, availableColor) in Theme.availableColors() {
            if colorsAreEqual(color, availableColor) {
                return name
            }
        }
        return "green" // Default fallback
    }
    
    private func colorsAreEqual(_ color1: Color, _ color2: Color) -> Bool {
        let tolerance: CGFloat = 0.1
        
        #if canImport(UIKit)
        let uiColor1 = UIColor(color1)
        let uiColor2 = UIColor(color2)
        
        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
        
        uiColor1.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        uiColor2.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        
        return abs(r1 - r2) < tolerance && 
               abs(g1 - g2) < tolerance && 
               abs(b1 - b2) < tolerance
        #else
        return false
        #endif
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
