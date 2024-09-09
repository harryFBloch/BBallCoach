//
//  GameView.swift
//  BBall
//
//  Created by harry bloch on 8/29/24.
//
import SwiftUI

struct GameView: View {
    @ObservedObject private var gameManager = GameManager.shared
    let gameID: UUID
    @State private var currentTime: TimeInterval = 0
    @State private var showEndGameAlert = false

    private var game: Binding<GameData> {
        Binding(
            get: { self.gameManager.games.first(where: { $0.id == self.gameID })! },
            set: { newValue in
                if let index = self.gameManager.games.firstIndex(where: { $0.id == self.gameID }) {
                    self.gameManager.games[index] = newValue
                    self.gameManager.saveGames()
                }
            }
        )
    }

    var body: some View {
        ZStack {
            VStack {
                Text(formatTime(currentTime))
                    .font(.system(size: 60, weight: .bold, design: .monospaced))
                    .padding()

                if game.wrappedValue.endTime == nil {
                    HStack(spacing: 20) {
                        Button(action: { 
                            print("Start/Stop button pressed")
                            gameManager.startStopGame(for: game.wrappedValue.id)
                        }) {
                            Text(buttonText)
                                .font(.title2)
                                .padding()
                                .background(buttonColor)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }

                        Button(action: { 
                            print("End Game button pressed")
                            showEndGameAlert = true
                        }) {
                            Text("End Game")
                                .font(.title2)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                } else {
                    Text("Game Over")
                        .font(.title)
                        .foregroundColor(.red)
                        .padding()
                }

                HStack {
                    PlayerCard(title: "On Court", players: inGamePlayers, backgroundColor: .green, toggleAction: togglePlayerSelection, game: game.wrappedValue, gameManager: gameManager)
                    PlayerCard(title: "Bench", players: benchPlayers, backgroundColor: .orange, toggleAction: togglePlayerSelection, game: game.wrappedValue, gameManager: gameManager)
                }
                .padding()
            }
            .onAppear {
                print("GameView appeared")
                updateGameState()
            }
            .onReceive(Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()) { _ in
                if let game = gameManager.games.first(where: { $0.id == gameID }) {
                    currentTime = gameManager.currentElapsedTime(for: game)
                    if !game.isPaused && game.gameStartTime != nil {
                        var updatedGame = game
                        gameManager.updatePlayerTimes(for: &updatedGame)
                        if let index = gameManager.games.firstIndex(where: { $0.id == gameID }) {
                            gameManager.games[index] = updatedGame
                        }
                    }
                }
            }

            if showEndGameAlert {
                Color.black.opacity(0.4)
                    .edgesIgnoringSafeArea(.all)
                    .onTapGesture {
                        showEndGameAlert = false
                    }

                VStack {
                    Text("End Game")
                        .font(.headline)
                    Text("Are you sure you want to end the game?")
                        .padding()
                    HStack {
                        Button("Cancel") {
                            showEndGameAlert = false
                        }
                        .padding()
                        .background(Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(10)

                        Button("End Game") {
                            endGame()
                            showEndGameAlert = false
                        }
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(15)
                .shadow(radius: 10)
            }
        }
    }

    private var buttonText: String {
        if game.wrappedValue.gameStartTime == nil {
            return "Start"
        } else if game.wrappedValue.isPaused {
            return "Resume"
        } else {
            return "Pause"
        }
    }

    private var buttonColor: Color {
        if game.wrappedValue.gameStartTime == nil {
            return .green
        } else if game.wrappedValue.isPaused {
            return .orange
        } else {
            return .red
        }
    }

    private var inGamePlayers: [Player] {
        gameManager.players.filter { game.wrappedValue.selectedPlayerIDs.contains($0.id) }
    }

    private var benchPlayers: [Player] {
        gameManager.players.filter { !game.wrappedValue.selectedPlayerIDs.contains($0.id) }
    }

    private func togglePlayerSelection(_ player: Player) {
        print("Toggling player: \(player.name)")
        gameManager.togglePlayerSelection(player, in: game.wrappedValue.id)
        print("Player toggled. Selected players: \(game.wrappedValue.selectedPlayerIDs)")
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func updateGameState() {
        if let updatedGame = gameManager.games.first(where: { $0.id == game.wrappedValue.id }) {
            game.wrappedValue = updatedGame // Update the local game state
            currentTime = gameManager.currentElapsedTime(for: game.wrappedValue)
            if !game.wrappedValue.isPaused && game.wrappedValue.gameStartTime != nil {
                gameManager.updatePlayerTimes(for: &game.wrappedValue)
            }
        }
    }

    private func endGame() {
        gameManager.endGame(for: &game.wrappedValue)
    }
}

struct PlayerCard: View {
    let title: String
    let players: [Player]
    let backgroundColor: Color
    let toggleAction: (Player) -> Void
    let game: GameData
    let gameManager: GameManager

    var body: some View {
        VStack {
            Text(title)
                .font(.headline)
                .padding(.bottom, 5)

            if players.isEmpty {
                Spacer()
                Text("No players")
                    .foregroundColor(.gray)
                    .italic()
                Spacer()
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(players) { player in
                            PlayerRow(player: player, toggleAction: toggleAction, game: game, gameManager: gameManager)
                                .id(player.id)
                        }
                    }
                }
            }
        }
        .padding()
        .background(backgroundColor.opacity(0.2))
        .cornerRadius(10)
        .frame(maxWidth: .infinity, minHeight: 200)
    }
}

struct PlayerRow: View {
    let player: Player
    let toggleAction: (Player) -> Void
    let game: GameData
    let gameManager: GameManager

    var body: some View {
        Button(action: { 
            print("Player row tapped: \(player.name)")
            toggleAction(player) 
        }) {
            HStack {
                Text(player.name)
                    .foregroundColor(playerColor)
                Spacer()
                Text(formatTime(gameManager.currentPlayTime(for: player, in: game)))
                    .foregroundColor(playerColor)
            }
            .padding(.vertical, 5)
            .padding(.horizontal, 10)
            .background(Color.white.opacity(0.7))
            .cornerRadius(5)
        }
    }

    private var playerColor: Color {
        let playTime = gameManager.currentPlayTime(for: player, in: game)
        let targetTime = gameManager.settings.targetPlaytime
        
        if playTime >= targetTime {
            return .red
        } else if playTime >= targetTime / 2 {
            return .yellow
        } else {
            return .green
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}



