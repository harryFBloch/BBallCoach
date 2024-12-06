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
    @State private var animatingPlayerID: UUID?

    private var game: Binding<GameData> {
        Binding(
            get: { 
                guard let game = self.gameManager.games.first(where: { $0.id == self.gameID }) else {
                    fatalError("Critical error: Game \(self.gameID) not found. This should never happen.")
                }
                return game
            },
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
                scoreboardView
                
                if game.wrappedValue.endTime == nil {
                    gameControlButtons
                } else {
                    Text("Game Over")
                        .font(.title)
                        .foregroundColor(Theme.accent)
                        .padding()
                }

                playerCardsView
            }
            .padding()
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
                endGameAlertView
            }
        }
    }
    
    private var scoreboardView: some View {
        VStack {
            Text(formatTime(currentTime))
                .font(.system(size: 60, weight: .bold, design: .monospaced))
                .foregroundColor(Theme.text)
                .padding()
                .background(Theme.secondary.opacity(0.2))
                .cornerRadius(15)
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Theme.accent, lineWidth: 3)
                )
                .shadow(color: Theme.accent.opacity(0.3), radius: 10, x: 0, y: 5)
            
            HStack {
                counterView(title: "On Court", count: inGamePlayers.count)
                Spacer()
                counterView(title: "Bench", count: benchPlayers.count)
            }
        }
        .animation(.spring(), value: currentTime)
    }
    
    private func counterView(title: String, count: Int) -> some View {
        VStack {
            Text(title)
                .font(.caption)
                .foregroundColor(Theme.text.opacity(0.7))
            Text("\(count)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(Theme.text)
        }
        .padding()
        .background(Theme.secondary.opacity(0.1))
        .cornerRadius(10)
    }
    
    private var gameControlButtons: some View {
        HStack(spacing: 20) {
            Button(action: { 
                print("Start/Stop button pressed")
                gameManager.startStopGame(for: game.wrappedValue.id)
            }) {
                Text(buttonText)
                    .font(.title2)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(buttonColor)
                    .foregroundColor(Theme.text)
                    .cornerRadius(10)
            }

            Button(action: { 
                print("End Game button pressed")
                showEndGameAlert = true
            }) {
                Text("End Game")
                    .font(.title2)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Theme.accent)
                    .foregroundColor(Theme.text)
                    .cornerRadius(10)
            }
        }
    }
    
    private var playerCardsView: some View {
        HStack {
            PlayerCard(title: "On Court", players: inGamePlayers, backgroundColor: Theme.primary, toggleAction: togglePlayerSelection, game: game.wrappedValue, gameManager: gameManager, animatingPlayerID: $animatingPlayerID)
            PlayerCard(title: "Bench", players: benchPlayers, backgroundColor: Theme.secondary, toggleAction: togglePlayerSelection, game: game.wrappedValue, gameManager: gameManager, animatingPlayerID: $animatingPlayerID)
        }
        .padding()
    }
    
    private var endGameAlertView: some View {
        ZStack {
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
                    .background(Theme.secondary)
                    .foregroundColor(Theme.text)
                    .cornerRadius(10)

                    Button("End Game") {
                        endGame()
                        showEndGameAlert = false
                    }
                    .padding()
                    .background(Theme.accent)
                    .foregroundColor(Theme.text)
                    .cornerRadius(10)
                }
            }
            .padding()
            .cornerRadius(15)
            .shadow(radius: 10)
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
            return Theme.primary
        } else if game.wrappedValue.isPaused {
            return Theme.secondary
        } else {
            return Theme.accent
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
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6, blendDuration: 0)) {
            animatingPlayerID = player.id
            gameManager.togglePlayerSelection(player, in: game.wrappedValue.id)
        }
        print("Player toggled. Selected players: \(game.wrappedValue.selectedPlayerIDs)")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            animatingPlayerID = nil
        }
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
    @Binding var animatingPlayerID: UUID?

    var body: some View {
        VStack {
            Text(title)
                .font(.headline)
                .foregroundColor(Theme.text)
                .padding(.bottom, 5)

            if players.isEmpty {
                Spacer()
                Text("No players")
                    .foregroundColor(Theme.text.opacity(0.5))
                    .italic()
                Spacer()
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(players) { player in
                            PlayerRow(player: player, toggleAction: toggleAction, game: game, gameManager: gameManager, isAnimating: animatingPlayerID == player.id)
                                .transition(.asymmetric(insertion: .scale.combined(with: .opacity), removal: .opacity))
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
    let isAnimating: Bool

    var body: some View {
        Button(action: { 
            print("Player row tapped: \(player.name)")
            toggleAction(player) 
        }) {
            HStack {
                Text(player.name)
                    .font(.caption)
                    .foregroundColor(playerColor)
                Spacer()
                Text(formatTime(gameManager.currentPlayTime(for: player, in: game)))
                    .foregroundColor(playerColor)
            }
            .padding(.vertical, 5)
            .padding(.horizontal, 10)
            .cornerRadius(5)
        }
        .scaleEffect(isAnimating ? 1.05 : 1)
        .animation(.spring(response: 0.3, dampingFraction: 0.6, blendDuration: 0), value: isAnimating)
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

struct AnimatedDigit: View {
    let digit: Int
    let previousDigit: Int
    let duration: Double
    
    @State private var offset: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 0) {
            Text("\(previousDigit)")
            Text("\(digit)")
        }
        .offset(y: offset)
        .clipped()
        .onChange(of: digit) { _ in
            withAnimation(.easeInOut(duration: duration)) {
                offset = -32 // Adjust this value based on your font size
            }
        }
        .onAppear {
            offset = digit == previousDigit ? 0 : -32
        }
    }
}



