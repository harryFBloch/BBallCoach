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
        TabView(selection: $selectedTab) {
            NavigationView {
                PlayerListView(showingAddPlayer: $showingAddPlayer)
            }
            .navigationViewStyle(StackNavigationViewStyle())
            .tabItem {
                Image(systemName: "person.3")
                Text("Players")
            }
            .tag(0)

            NavigationView {
                GameListView()
            }
            .navigationViewStyle(StackNavigationViewStyle())
            .tabItem {
                Image(systemName: "basketball")
                Text("Games")
            }
            .tag(1)

            StatsView(gameManager: gameManager)
                .tabItem {
                    Image(systemName: "chart.bar")
                    Text("Stats")
                }
                .tag(2)

            SettingsView()
                .tabItem {
                    Image(systemName: "gear")
                    Text("Settings")
                }
                .tag(3)
                .navigationViewStyle(StackNavigationViewStyle())
            
        }
        .accentColor(Theme.accent)
        .sheet(isPresented: $showingAddPlayer) {
            AddPlayerView(gameManager: gameManager)
        }
        .onAppear {
            Theme.applyTheme()
            shouldAskForReview()
        }
        
        ReviewAlertView(isShowing: $shouldShowReview)
    }
}


struct AddPlayerView: View {
    @ObservedObject var gameManager: GameManager
    @State private var newPlayerName = ""
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        NavigationView {
            Form {
                TextField("Player Name", text: $newPlayerName)
                Button("Add Player") {
                    if !newPlayerName.isEmpty {
                        gameManager.addPlayer(Player(name: newPlayerName))
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .navigationTitle("Add New Player")
            .navigationBarItems(trailing: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

#Preview {
    ContentView()
}
