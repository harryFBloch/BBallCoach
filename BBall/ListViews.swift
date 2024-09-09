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

                ForEach(gameManager.players) { player in
                    HStack {
                        Text(player.name)
                            .fontWeight(.medium)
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
                    .background(Theme.secondary.opacity(0.1))
                    .cornerRadius(10)
                    .padding(.horizontal)
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .animation(.spring(), value: gameManager.players)
        }
        .background(Theme.background)
        .navigationTitle("Players")
    }
}

struct GameListView: View {
    @ObservedObject private var gameManager = GameManager.shared
    @State private var selectedGame: GameData?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                addGameButton
                gameList
            }
            .animation(.spring(), value: gameManager.games)
        }
        .background(Theme.background)
        .navigationTitle("Games")
    }

    private var addGameButton: some View {
        Button(action: addNewGame) {
            HStack {
                Image(systemName: "plus")
                Text("New Game")
            }
            .frame(maxWidth: .infinity)
            .themedButton()
        }
        .padding(.horizontal)
    }

    private var gameList: some View {
        ForEach(gameManager.games) { game in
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
                Text("Game \(gameIndex(for: game))")
                    .fontWeight(.medium)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(Theme.accent)
            }
            .padding()
            .background(Theme.secondary.opacity(0.1))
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
