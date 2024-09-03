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
        Section(header: Text("Players")) {
            ForEach(gameManager.players) { player in
                Text(player.name)
            }
            .onDelete(perform: deletePlayer)

            Button(action: { showingAddPlayer = true }) {
                Label("Add Player", systemImage: "person.badge.plus")
            }
        }
    }

    private func deletePlayer(at offsets: IndexSet) {
        gameManager.deletePlayer(at: offsets)
    }
}

struct GameListView: View {
    @ObservedObject private var gameManager = GameManager.shared

    var body: some View {
        Section(header: Text("Games")) {
            ForEach(gameManager.games) { game in
                NavigationLink(destination: GameView(game: Binding.constant(game))) {
                    Text("Game \(gameManager.games.firstIndex(where: { $0.id == game.id })! + 1)")
                }
            }
            .onDelete(perform: deleteGame)

            Button(action: addGame) {
                Label("New Game", systemImage: "plus")
            }
        }
    }

    private func addGame() {
        gameManager.addGame()
    }

    private func deleteGame(at offsets: IndexSet) {
        gameManager.deleteGame(at: offsets)
    }
}
