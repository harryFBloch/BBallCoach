//
//  GameView.swift
//  BBall
//
//  Created by harry bloch on 8/29/24.
//
import SwiftUI

struct GameView: View {
    @ObservedObject var gameManager = GameManager.shared
    @Binding var game: GameData
    @State private var currentTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var showEndGameAlert = false

    var body: some View {
        ZStack {
            VStack {
                Text(formatTime(currentTime))
                    .font(.system(size: 60, weight: .bold, design: .monospaced))
                    .padding()

                HStack(spacing: 20) {
                    Button(action: { 
                        print("Start/Stop button pressed")
                        gameManager.startStopGame(for: &game)
                        updateTimerState()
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

                HStack {
                    PlayerCard(title: "On Court", players: inGamePlayers, backgroundColor: .green, toggleAction: togglePlayerSelection, game: game, gameManager: gameManager)
                    PlayerCard(title: "Bench", players: benchPlayers, backgroundColor: .orange, toggleAction: togglePlayerSelection, game: game, gameManager: gameManager)
                }
                .padding()
            }
            .onAppear {
                print("GameView appeared")
                currentTime = gameManager.currentElapsedTime(for: game)
                updateTimerState()
            }
            .onDisappear {
                print("GameView disappeared")
                stopTimer()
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
//                            gameManager.endGame(for: &game)
                            stopTimer()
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
        if game.gameStartTime == nil {
            return "Start"
        } else if game.isPaused {
            return "Resume"
        } else {
            return "Pause"
        }
    }

    private var buttonColor: Color {
        if game.gameStartTime == nil {
            return .green
        } else if game.isPaused {
            return .orange
        } else {
            return .red
        }
    }

    private var inGamePlayers: [Player] {
        gameManager.players.filter { game.selectedPlayerIDs.contains($0.id) }
    }

    private var benchPlayers: [Player] {
        gameManager.players.filter { !game.selectedPlayerIDs.contains($0.id) }
    }

    private func togglePlayerSelection(_ player: Player) {
        print("Toggling player: \(player.name)")
        gameManager.togglePlayerSelection(player, in: game) // Pass game directly, not by reference
        print("Player toggled. Selected players: \(game.selectedPlayerIDs)")
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func startTimer() {
        print("Starting timer")
        stopTimer() // Ensure any existing timer is invalidated
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            print("Timer tick")
            self.updateGameState()
        }
    }

    private func updateGameState() {
        let updatedGame = self.gameManager.games.first(where: { $0.id == self.game.id }) ?? self.game
        self.currentTime = self.gameManager.currentElapsedTime(for: updatedGame)
        self.gameManager.updatePlayerTimes(for: updatedGame) // Pass the game by value
        self.game = updatedGame // Update the binding
        
        print("Current time: \(self.currentTime)")
        print("Game state: startTime = \(String(describing: self.game.gameStartTime)), isPaused = \(self.game.isPaused), totalElapsedTime = \(self.game.totalElapsedTime)")
    }

    private func stopTimer() {
        print("Stopping timer")
        timer?.invalidate()
        timer = nil
    }

    private func updateTimerState() {
        print("Updating timer state")
        if game.gameStartTime != nil && !game.isPaused {
            print("Game is active, starting timer")
            startTimer()
        } else {
            print("Game is not active, stopping timer")
            stopTimer()
        }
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
                Spacer()
                Text(formatTime(gameManager.currentPlayTime(for: player, in: game)))
            }
            .padding(.vertical, 5)
            .padding(.horizontal, 10)
            .background(Color.white.opacity(0.7))
            .cornerRadius(5)
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}



