//
//  ListViews.swift
//  BBall
//
//  Created by harry bloch on 8/30/24.
//

import SwiftUI

struct PlayerListView: View {
    @ObservedObject private var gameManager = GameManager.shared
    @Binding var showingAddPlayer: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                Button(action: { 
                    withAnimation {
                        showingAddPlayer = true
                    }
                }) {
                    HStack {
                        Image(systemName: "person.badge.plus")
                        Text("Add Player")
                    }
                    .frame(maxWidth: .infinity)
                    .themedButton()
                }
                .padding(.horizontal)
                
                PremiumUpgradeButton()

                ForEach(gameManager.players) { player in
                    HStack {
                        Text(player.name)
                            .fontWeight(.medium)
                            .themedForeground()
                        Spacer()
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                            .onTapGesture {
                                withAnimation {
                                    if let index = gameManager.players.firstIndex(of: player) {
                                        gameManager.deletePlayer(at: IndexSet(integer: index))
                                    }
                                }
                            }
                    }
                    .padding()
                    .background(Theme.secondary)
                    .cornerRadius(10)
                    .padding(.horizontal)
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .animation(.spring(), value: gameManager.players)
        }
        .themedBackground()
        .navigationTitle("Players")
    }
}

struct GameListView: View {
    @ObservedObject private var gameManager = GameManager.shared
    @State private var selectedGame: GameData?
    @State private var gameToDelete: GameData?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                addGameButton
                gameList
                PremiumUpgradeButton()
            }
            .animation(.spring(), value: gameManager.games)
        }
        .themedBackground()
        .navigationTitle("Games")
        .alert("Delete Game?", isPresented: Binding(
            get: { gameToDelete != nil },
            set: { if !$0 { gameToDelete = nil } }
        )) {
            Button("Cancel", role: .cancel) {
                gameToDelete = nil
            }
            Button("Delete", role: .destructive) {
                if let game = gameToDelete,
                   let index = gameManager.games.firstIndex(where: { $0.id == game.id }) {
                    withAnimation {
                        gameManager.games.remove(at: index)
                        gameManager.saveGames()
                    }
                }
                gameToDelete = nil
            }
        } message: {
            if let game = gameToDelete,
               let index = gameManager.games.firstIndex(where: { $0.id == game.id }) {
                Text("Are you sure you want to delete Game \(index + 1)?")
            }
        }
    }

    private var addGameButton: some View {
        let hasActiveGame = gameManager.games.contains { game in
            game.endTime == nil && game.gameStartTime != nil
        }
        
        return Button(action: {
            if hasActiveGame {
                // Find and navigate to the active game
                if let activeGame = gameManager.games.first(where: { $0.endTime == nil && $0.gameStartTime != nil }) {
                    selectedGame = activeGame
                }
            } else {
                // Create a new game
                addNewGame()
            }
        }) {
            HStack {
                Image(systemName: hasActiveGame ? "play" : "plus")
                Text(hasActiveGame ? "Continue Game" : "New Game")
            }
            .frame(maxWidth: .infinity)
            .themedButton()
        }
        .padding(.horizontal)
    }

    private var gameList: some View {
        ForEach(gameManager.games.sorted { game1, game2 in
            // If either game is not ended (current/new game), it should come first
            if game1.endTime == nil && game2.endTime != nil {
                return true
            }
            if game2.endTime == nil && game1.endTime != nil {
                return false
            }
            // For completed games, sort by end time (most recent first)
            return (game1.endTime ?? game1.gameStartTime ?? Date.distantPast) > 
                   (game2.endTime ?? game2.gameStartTime ?? Date.distantPast)
        }) { game in
            gameRow(for: game)
        }
    }

    private func gameRow(for game: GameData) -> some View {
        NavigationLink(
            destination: GameView(gameID: game.id),
            tag: game.id,
            selection: Binding(
                get: { self.selectedGame?.id },
                set: { newValue in
                    if let id = newValue, let game = gameManager.games.first(where: { $0.id == id }) {
                        self.selectedGame = game
                    } else {
                        self.selectedGame = nil
                    }
                }
            )
        ) {
            HStack {
                if game.endTime == nil && game.gameStartTime == nil {
                    Text("Current Game")
                        .fontWeight(.medium)
                } else if let date = game.endTime ?? game.gameStartTime {
                    Text(date.formatted(date: .abbreviated, time: .shortened))
                        .fontWeight(.medium)
                }
                Spacer()
                Image(systemName: "trash")
                    .foregroundColor(.red)
                    .onTapGesture {
                        gameToDelete = game
                    }
                    .padding(.trailing, 8)
                Image(systemName: "chevron.right")
                    .foregroundColor(Theme.accent)
            }
            .themedForeground()
            .padding()
            .background(Theme.secondary)
            .cornerRadius(10)
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.horizontal)
        .transition(.slide)
    }

    private func addNewGame() {
        withAnimation(.spring()) {
            let newGame = gameManager.addGame()
            selectedGame = newGame
        }
    }

    private func gameIndex(for game: GameData) -> Int {
        gameManager.games.firstIndex(where: { $0.id == game.id })! + 1
    }
}


#Preview {
    ContentView()
}
