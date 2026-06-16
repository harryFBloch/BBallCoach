//
//  ContentView.swift
//  BBall
//
//  Created by harry bloch on 8/26/24.
//

import SwiftUI
import Combine // Import Combine for using Timer publisher


struct ContentView: View {
    @StateObject private var gameManager = GameManager.shared
    @State private var selectedTab = 0
    @State private var showingAddPlayer = false
    @State private var shouldShowReview = false
    @State private var showOnboarding = false
    @State private var triggerAddPlayerAfterOnboarding = false
    @State private var showPaywallAfterOnboarding = false
    @State private var showPaywall = false
    @AppStorage("targetPlaytime") private var targetPlaytime: TimeInterval = 120

    private func shouldAskForReview() {
        let defaults = UserDefaults.standard
        let currentCount = defaults.integer(forKey: "setupViewAppearances") + 1
        defaults.set(currentCount, forKey: "setupViewAppearances")
        
        if currentCount == 3 || currentCount == 7 {
            shouldShowReview = true
        }
    }

    var body: some View {
        CustomTabView(selectedTab: $selectedTab) {
            ZStack {
                switch selectedTab {
                case 0:
                    NavigationView {
                        PlayerListView(showingAddPlayer: $showingAddPlayer)
                    }
                    .navigationViewStyle(StackNavigationViewStyle())
                case 1:
                    NavigationView {
                        GameListView()
                    }
                    .navigationViewStyle(StackNavigationViewStyle())
                case 2:
                    StatsView(gameManager: gameManager)
                case 3:
                    NavigationView {
                        SettingsView()
                    }
                    .navigationViewStyle(StackNavigationViewStyle())
                default:
                    EmptyView()
                }
            }
        }
        .background(Theme.primary)
        .accentColor(Theme.accent)
        .sheet(isPresented: $showingAddPlayer) {
            AddPlayerView(gameManager: gameManager)
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView(gameManager: gameManager, isPresented: $showOnboarding, shouldTriggerAddPlayer: $triggerAddPlayerAfterOnboarding, shouldShowPaywall: $showPaywallAfterOnboarding)
                .themedBackground()
        }
        .onAppear {
            Theme.applyTheme()
            shouldAskForReview()
            if !UserDefaults.standard.bool(forKey: "hasCompletedOnboarding") {
                showOnboarding = true
            }
        }
        .onChange(of: showPaywallAfterOnboarding) { _, newValue in
            if newValue {
                selectedTab = 0
                showOnboarding = false  // Close onboarding when paywall is shown
                UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
                showPaywallAfterOnboarding = false
                showPaywall = true  // Show the paywall
            }
        }
        .sheet(isPresented: $showPaywall) {
            Paywall()
        }
        
        ReviewAlertView(isShowing: $shouldShowReview)
    }
}



#Preview {
    ContentView()
}
