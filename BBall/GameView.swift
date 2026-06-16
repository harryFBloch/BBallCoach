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
    @State private var currentQuarter: Int = 1
    @State private var isSubtractMode = false
    @State private var showPaywall = false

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

    private var quarterControls: some View {
        VStack {
            Text("Quarter \(currentQuarter)")
                .font(.headline)
                .themedForeground()
            
            HStack {
                Button(action: { 
                    if currentQuarter > 1 {
                        currentQuarter -= 1
                        gameManager.setCurrentQuarter(currentQuarter)
                        print("DEBUG: Quarter decreased to \(currentQuarter)")
                    }
                }) {
                    Image(systemName: "chevron.left")
                        .themedForeground()
                }
                
                Text("\(currentQuarter)/4")
                    .themedForeground()
                
                Button(action: { 
                    if currentQuarter < 4 {
                        recordCurrentQuarterParticipation()
                        currentQuarter += 1
                        gameManager.setCurrentQuarter(currentQuarter)
                        print("DEBUG: Quarter increased to \(currentQuarter)")
                    }
                }) {
                    Image(systemName: "chevron.right")
                        .themedForeground()
                }
            }
            .padding()
        }
        .onAppear {
            // Initialize the current quarter from GameManager
            currentQuarter = gameManager.getCurrentQuarter()
            print("DEBUG: Quarter controls appeared, current quarter: \(currentQuarter)")
        }
    }

    var body: some View {
        ZStack {
            
            VStack {
                if game.wrappedValue.trackingMode == .time {
                    scoreboardView
                    
                    if game.wrappedValue.endTime == nil {
                        gameControlButtons
                    } else {
                        Text("Game Over")
                            .font(.title)
                            .foregroundColor(Theme.accent)
                            .padding()
                    }
                } else {
                    quarterControls
                    
                    if game.wrappedValue.endTime == nil {
                        Button(action: {
                            if currentQuarter >= 4 {
                                showEndGameAlert = true
                            } else {
                                recordCurrentQuarterParticipation()
                                currentQuarter += 1
                                gameManager.setCurrentQuarter(currentQuarter)
                                print("DEBUG: Next Quarter button pressed - new quarter: \(currentQuarter)")
                            }
                        }) {
                            Text(currentQuarter >= 4 ? "End Game" : "Next Quarter")
                                .font(.title2)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Theme.accent)
                                .foregroundColor(Theme.text)
                                .cornerRadius(10)
                        }
                        .padding(.horizontal)
                    } else {
                        Text("Game Over")
                            .font(.title)
                            .foregroundColor(Theme.accent)
                            .padding()
                    }
                }
                
                playerCardsView
                
                //upgrade button
                if !GameManager.shared.premiumUser {
                    Button(action: {
                        showPaywall = true
                    }) {
                        VStack(spacing: 4) {
                            Text("Want To Track Players Score?")
                                    .fontWeight(.semibold)
                            
                            Text("Upgrade to Premium")
                                .font(.caption)
                                .opacity(0.8)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.accent)
                        .foregroundColor(Theme.text)
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                    .sheet(isPresented: $showPaywall) {
                        Paywall()
                    }
                }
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
            
            // FAB for points mode
            if GameManager.shared.premiumUser {
            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        isSubtractMode.toggle()
                    }) {
                        Image(systemName: isSubtractMode ? "plus.circle.fill" : "minus.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(isSubtractMode ? .red : Theme.accent)
                            .padding(12)
                            .background(Theme.secondary)
                            .clipShape(Circle())
                            .shadow(radius: 3)
                    }
                    .padding(.trailing)
                }
                Spacer()
            }
            .padding(.top, 10)
        }
        }
        .themedBackground()
        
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
                    .background(Theme.secondary)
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
            PlayerCard(title: "On Court", 
                      players: inGamePlayers, 
                      backgroundColor: Theme.secondary, 
                      toggleAction: togglePlayerSelection, 
                      game: game.wrappedValue, 
                      gameManager: gameManager, 
                      animatingPlayerID: $animatingPlayerID,
                      isSubtractMode: isSubtractMode)
            PlayerCard(title: "Bench", 
                      players: benchPlayers, 
                      backgroundColor: Theme.secondary, 
                      toggleAction: togglePlayerSelection, 
                      game: game.wrappedValue, 
                      gameManager: gameManager, 
                      animatingPlayerID: $animatingPlayerID,
                      isSubtractMode: isSubtractMode)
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
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6, blendDuration: 0)) {
            animatingPlayerID = player.id
            
            if game.wrappedValue.trackingMode == .time {
                // Time-based tracking
                gameManager.togglePlayerSelection(player, in: game.wrappedValue.id)
            } else {
                // Quarter-based tracking
                var updatedGame = game.wrappedValue
                
                // Only toggle selected status, don't modify quarter participation
                if updatedGame.selectedPlayerIDs.contains(player.id) {
                    updatedGame.selectedPlayerIDs.removeAll { $0 == player.id }
                } else {
                    updatedGame.selectedPlayerIDs.append(player.id)
                }
                
                game.wrappedValue = updatedGame
                gameManager.updateGame(updatedGame)
            }
        }
        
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
            
            // Add this to sync the quarter display with settings
            if gameManager.settings.trackingMode == .quarters {
                currentQuarter = min(currentQuarter, 4)
            }
        }
    }

    private func endGame() {
        gameManager.endGame(for: &game.wrappedValue)
    }

    private func togglePlayerQuarter(_ player: Player) {
        var updatedGame = game.wrappedValue
        if var quarters = updatedGame.quarterParticipation[player.id] {
            if quarters.contains(currentQuarter) {
                quarters.remove(currentQuarter)
            } else {
                quarters.insert(currentQuarter)
            }
            updatedGame.quarterParticipation[player.id] = quarters
        } else {
            updatedGame.quarterParticipation[player.id] = [currentQuarter]
        }
        game.wrappedValue = updatedGame
        gameManager.updateGame(updatedGame)
    }

    private func recordCurrentQuarterParticipation() {
        var updatedGame = game.wrappedValue
        
        // Record participation for all currently selected players
        for playerID in updatedGame.selectedPlayerIDs {
            if var quarters = updatedGame.quarterParticipation[playerID] {
                quarters.insert(currentQuarter)
                updatedGame.quarterParticipation[playerID] = quarters
            } else {
                updatedGame.quarterParticipation[playerID] = [currentQuarter]
            }
        }
        
        game.wrappedValue = updatedGame
        gameManager.updateGame(updatedGame)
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
    let isSubtractMode: Bool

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
                    LazyVStack(spacing: 10) {
                        ForEach(players) { player in
                            if game.trackingMode == .time {
                                TimeBasedPlayerRow(
                                    player: player,
                                    toggleAction: toggleAction,
                                    game: game,
                                    gameManager: gameManager,
                                    isAnimating: animatingPlayerID == player.id,
                                    isSubtractMode: isSubtractMode
                                )
                            } else {
                                QuarterBasedPlayerRow(
                                    player: player,
                                    toggleAction: toggleAction,
                                    game: game,
                                    gameManager: gameManager,
                                    isAnimating: animatingPlayerID == player.id,
                                    isSubtractMode: isSubtractMode
                                )
                            }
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

struct TimeBasedPlayerRow: View {
    let player: Player
    let toggleAction: (Player) -> Void
    let game: GameData
    let gameManager: GameManager
    let isAnimating: Bool
    let isSubtractMode: Bool
    @State private var showPaywall = false

    var body: some View {
        VStack(spacing: 4) {
            // Player info row
            Button(action: { toggleAction(player) }) {
                HStack {
                    Text(player.name)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(playerColor)
                        .shadow(color: .black.opacity(0.5), radius: 2, x: 1, y: 1)
                    Spacer()
                    VStack{
                        Text(formatTime(gameManager.currentPlayTime(for: player, in: game)))
                            .foregroundColor(playerColor)
                            .shadow(color: .black.opacity(0.5), radius: 2, x: 1, y: 1)
                        if gameManager.premiumUser {
                            Text("\(gameManager.getPoints(for: player.id, in: game))pts")
                                .font(.caption)
                                .foregroundColor(Theme.text)
                        }
                    }
                }
            }
            
            // Points and controls
            if game.endTime == nil {
                HStack {
                    Spacer()
                    if gameManager.premiumUser {
                        if isSubtractMode {
                            Button(action: {
                                gameManager.addPoints(points: -2, for: player.id, in: game.id)
                            }) {
                                Text("-2")
                                    .font(.caption)
                                    .padding(6)
                                    .background(Color.red)
                                    .foregroundColor(Theme.text)
                                    .cornerRadius(4)
                            }
                            
                            Button(action: {
                                gameManager.addPoints(points: -3, for: player.id, in: game.id)
                            }) {
                                Text("-3")
                                    .font(.caption)
                                    .padding(6)
                                    .background(Color.red)
                                    .foregroundColor(Theme.text)
                                    .cornerRadius(4)
                            }
                        } else {
                            Button(action: {
                                gameManager.addPoints(points: 2, for: player.id, in: game.id)
                            }) {
                                Text("+2")
                                    .font(.caption)
                                    .padding(12)
                                    .background(Theme.accent)
                                    .foregroundColor(Theme.text)
                                    .cornerRadius(4)
                            }
                            
                            Button(action: {
                                gameManager.addPoints(points: 3, for: player.id, in: game.id)
                            }) {
                                Text("+3")
                                    .font(.caption)
                                    .padding(12)
                                    .background(Theme.accent)
                                    .foregroundColor(Theme.text)
                                    .cornerRadius(4)
                                    .lineLimit(1)
                                    .fixedSize()
                            }
                        }
                    }
                    Spacer()
                }
            } else {
                HStack {
                    Spacer()
                    Text("\(gameManager.getPoints(for: player.id, in: game))pts")
                        .font(.caption)
                        .foregroundColor(Theme.text)
                }
            }
        }
        .padding(.vertical, 5)
        .padding(.horizontal, 10)
        .background(Theme.accent.opacity(0.3))
        .cornerRadius(5)
        .scaleEffect(isAnimating ? 1.05 : 1)
        .animation(.spring(response: 0.3, dampingFraction: 0.6, blendDuration: 0), value: isAnimating)
        .sheet(isPresented: $showPaywall) {
            Paywall()
        }
    }

    private var playerColor: Color {
        let playTime = gameManager.currentPlayTime(for: player, in: game)
        let targetTime = gameManager.settings.targetPlaytime
        
        if playTime >= targetTime {
            return Theme.colorFromString(gameManager.settings.highTimeColor)
        } else if playTime >= targetTime / 2 {
            return Theme.colorFromString(gameManager.settings.mediumTimeColor)
        } else {
            return Theme.colorFromString(gameManager.settings.lowTimeColor)
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct QuarterBasedPlayerRow: View {
    let player: Player
    let toggleAction: (Player) -> Void
    let game: GameData
    let gameManager: GameManager
    let isAnimating: Bool
    let isSubtractMode: Bool
    @State private var showPaywall = false

    var body: some View {
        VStack(spacing: 4) {
            // Player info row
            Button(action: { toggleAction(player) }) {
                HStack(spacing: 8) {
                    Text(player.name)
                        .font(.subheadline)
                        .foregroundColor(playerColor)
                        .shadow(color: .black.opacity(0.5), radius: 2, x: 1, y: 1)
                    
                    Spacer()
                    
                    // Quarter indicators
                    HStack(spacing: 4) {
                        ForEach(1...4, id: \.self) { quarter in
                            Circle()
                                .fill(game.quarterParticipation[player.id]?.contains(quarter) == true ? Theme.accent : Theme.secondary)
                                .frame(width: 8, height: 8)
                        }
                    }
                }
            }
            
            // Points and controls
            if game.endTime == nil {
                HStack {
                    Spacer()
                    Text("\(gameManager.getPoints(for: player.id, in: game))pts")
                        .font(.caption)
                        .foregroundColor(Theme.text)
                    
                    if gameManager.premiumUser {
                        if isSubtractMode {
                            Button(action: {
                                gameManager.addPoints(points: -2, for: player.id, in: game.id)
                            }) {
                                Text("-2")
                                    .font(.caption)
                                    .padding(6)
                                    .background(Color.red)
                                    .foregroundColor(Theme.text)
                                    .cornerRadius(4)
                            }
                            
                            Button(action: {
                                gameManager.addPoints(points: -3, for: player.id, in: game.id)
                            }) {
                                Text("-3")
                                    .font(.caption)
                                    .padding(6)
                                    .background(Color.red)
                                    .foregroundColor(Theme.text)
                                    .cornerRadius(4)
                            }
                        } else {
                            Button(action: {
                                gameManager.addPoints(points: 2, for: player.id, in: game.id)
                            }) {
                                Text("+2")
                                    .font(.caption)
                                    .padding(6)
                                    .background(Theme.accent)
                                    .foregroundColor(Theme.text)
                                    .cornerRadius(4)
                            }
                            
                            Button(action: {
                                gameManager.addPoints(points: 3, for: player.id, in: game.id)
                            }) {
                                Text("+3")
                                    .font(.caption)
                                    .padding(6)
                                    .background(Theme.accent)
                                    .foregroundColor(Theme.text)
                                    .cornerRadius(4)
                                    .lineLimit(1)
                                    .fixedSize()
                            }
                        }
                    } else {
                        Button(action: {
                            showPaywall = true
                        }) {
                            Text("Add Points")
                                .font(.caption)
                                .padding(4)
                                .background(Theme.accent)
                                .foregroundColor(Theme.text)
                                .cornerRadius(4)
                        }
                    }
                    Spacer()
                }
            } else {
                HStack {
                    Spacer()
                    Text("\(gameManager.getPoints(for: player.id, in: game))pts")
                        .font(.caption)
                        .foregroundColor(Theme.text)
                }
            }
        }
        .padding(.vertical, 5)
        .padding(.horizontal, 10)
        .background(game.selectedPlayerIDs.contains(player.id) ? Theme.accent.opacity(0.2) : Color.clear)
        .cornerRadius(5)
        .scaleEffect(isAnimating ? 1.05 : 1)
        .animation(.spring(response: 0.3, dampingFraction: 0.6, blendDuration: 0), value: isAnimating)
        .sheet(isPresented: $showPaywall) {
            Paywall()
        }
    }

    private var quartersPlayed: Int {
        game.quarterParticipation[player.id]?.count ?? 0
    }

    private var playerColor: Color {
        let quarters = quartersPlayed
        let targetQuarters = gameManager.settings.targetQuartersPerPlayer
        
        if quarters >= targetQuarters {
            return Theme.colorFromString(gameManager.settings.highTimeColor)
        } else if quarters >= targetQuarters / 2 {
            return Theme.colorFromString(gameManager.settings.mediumTimeColor)
        } else {
            return Theme.colorFromString(gameManager.settings.lowTimeColor)
        }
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
        .onChange(of: digit) { oldValue, newValue in
            withAnimation(.easeInOut(duration: duration)) {
                offset = -32 // Adjust this value based on your font size
            }
        }
        .onAppear {
            offset = digit == previousDigit ? 0 : -32
        }
    }
}

struct GameView_Previews: PreviewProvider {
    static var previews: some View {
        let manager = GameManager.shared
        manager.premiumUser = true
        
        // Reset any existing data
        manager.games.removeAll()
        manager.players.removeAll()
        
        // Add test players
        manager.addPlayer(Player(name: "John Smith"))
        manager.addPlayer(Player(name: "Emma Johnson"))
        manager.addPlayer(Player(name: "Michael Brown"))
        
        // Create and setup game
        let game = manager.addGame()
        if var updatedGame = manager.games.first {
            updatedGame.selectedPlayerIDs = [manager.players[0].id, manager.players[1].id]
            manager.updateGame(updatedGame)
        }
        
        return GameView(gameID: game.id)
            .environmentObject(manager)
    }
}



