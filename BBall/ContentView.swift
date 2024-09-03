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
    @AppStorage("targetPlaytime") private var targetPlaytime: TimeInterval = 600 // Default to 10 minutes

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationView {
                List {
                    PlayerListView(showingAddPlayer: $showingAddPlayer)
                    GameListView()
                }
                .navigationTitle("Basketball Timer")
                .sheet(isPresented: $showingAddPlayer) {
                    AddPlayerView(gameManager: gameManager)
                }
            }
            .tabItem {
                Image(systemName: "sportscourt")
                Text("Games")
            }
            .tag(0)

            StatsView(gameManager: gameManager)
                .tabItem {
                    Image(systemName: "chart.bar")
                    Text("Stats")
                }
                .tag(1)

            SettingsView(targetPlaytime: $targetPlaytime)
                .tabItem {
                    Image(systemName: "gear")
                    Text("Settings")
                }
                .tag(2)
        }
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
