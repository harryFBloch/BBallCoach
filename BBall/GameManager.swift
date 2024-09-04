import Foundation
import Combine

class GameManager: ObservableObject {
    static let shared = GameManager()
    
    @Published var games: [GameData] = []
    @Published var players: [Player] = []
    @Published var settings: Settings
    
    private let gamesKey = "savedGames"
    private let playersKey = "savedPlayers"
    private let settingsKey = "savedSettings"
    
    private init() {
        // Initialize settings with a default value
        self.settings = Settings()
        
        loadGames()
        loadPlayers()
        loadSettings()
    }
    
    // MARK: - Game Methods
    
    func addGame() {
        let newGame = GameData(from: players.map { $0.id })
        games.append(newGame)
        saveGames()
    }
    
    func updateGame(_ game: GameData) {
        print("Updating game: \(game.id)")
        print("Game started: \(game.gameStartTime != nil)")
        print("Total elapsed time: \(game.totalElapsedTime)")
        print("Selected players: \(game.selectedPlayerIDs)")
        
        if let index = games.firstIndex(where: { $0.id == game.id }) {
            games[index] = game // Replace the entire game object
            objectWillChange.send()  // Notify observers of the change
            saveGames()
        } else {
            print("Game not found in games array")
        }
    }
    
    func deleteGame(at offsets: IndexSet) {
        games.remove(atOffsets: offsets)
        saveGames()
    }
    
    private func saveGames() {
        if let encoded = try? JSONEncoder().encode(games) {
            UserDefaults.standard.set(encoded, forKey: gamesKey)
        }
    }
    
    private func loadGames() {
        if let savedGames = UserDefaults.standard.data(forKey: gamesKey) {
            if let decodedGames = try? JSONDecoder().decode([GameData].self, from: savedGames) {
                games = decodedGames
                // Update the elapsed time for running games
                for index in games.indices {
                    if !games[index].isPaused && games[index].gameStartTime != nil {
                        let additionalTime = Date().timeIntervalSince(games[index].gameStartTime!)
                        games[index].totalElapsedTime += additionalTime
                        games[index].gameStartTime = Date()
                    }
                }
                saveGames() // Save the updated game states
            }
        }
    }
    
    // MARK: - Player Methods
    
    func addPlayer(_ player: Player) {
        players.append(player)
        savePlayers()
    }
    
    func updatePlayer(_ player: Player) {
        if let index = players.firstIndex(where: { $0.id == player.id }) {
            players[index] = player
            savePlayers()
        }
    }
    
    func deletePlayer(at offsets: IndexSet) {
        players.remove(atOffsets: offsets)
        savePlayers()
    }
    
    private func savePlayers() {
        if let encoded = try? JSONEncoder().encode(players) {
            UserDefaults.standard.set(encoded, forKey: playersKey)
        }
    }
    
    private func loadPlayers() {
        if let savedPlayers = UserDefaults.standard.data(forKey: playersKey) {
            if let decodedPlayers = try? JSONDecoder().decode([Player].self, from: savedPlayers) {
                players = decodedPlayers
            }
        }
    }
    
    private func loadSettings() {
        if let savedSettings = UserDefaults.standard.data(forKey: settingsKey) {
            if let decodedSettings = try? JSONDecoder().decode(Settings.self, from: savedSettings) {
                settings = decodedSettings
            }
        }
    }
    
    func saveSettings() {
        if let encoded = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(encoded, forKey: settingsKey)
        }
    }
    
    func updateSettings(_ newSettings: Settings) {
        settings = newSettings
        saveSettings()
    }
    
    func togglePlayerInGame(player: Player, in game: GameData) {
           guard var updatedGame = games.first(where: { $0.id == game.id }) else { return }
           
           if updatedGame.selectedPlayerIDs.contains(player.id) {
               updatedGame.selectedPlayerIDs.removeAll { $0 == player.id }
           } else {
               updatedGame.selectedPlayerIDs.append(player.id)
               updatedGame.playerEntryTimes[player.id] = Date()  // Track entry time if they enter the game
           }
           
           // Save the updated game
           if let index = games.firstIndex(where: { $0.id == game.id }) {
               games[index] = updatedGame
           }
           saveGames()
       }
    
    func startStopGame(for gameId: UUID) {
        if let index = games.firstIndex(where: { $0.id == gameId }) {
            var game = games[index]
            if game.isPaused {
                // Resuming the game
                game.gameStartTime = Date()
                game.isPaused = false
            } else {
                // Pausing the game
                game.totalElapsedTime = currentElapsedTime(for: game)
                game.gameStartTime = nil
                game.isPaused = true
            }
            updatePlayerTimes(for: &game)
            games[index] = game
            saveGames() // Save the updated game state
            objectWillChange.send()
        }
    }

    func startGame(for game: inout GameData) {
        game.gameStartTime = Date()
        game.isPaused = false
        
        // Reset entry times for all selected players
        for playerID in game.selectedPlayerIDs {
            game.playerEntryTimes[playerID] = Date()
        }
        updateGame(game)
    }

    func stopGame(for game: inout GameData) {
        guard let startTime = game.gameStartTime else { return }

        let elapsedTime = Date().timeIntervalSince(startTime)
        game.totalElapsedTime += elapsedTime

        // Update playtimes for all players before stopping the game
        for playerID in game.selectedPlayerIDs {
            if let entryTime = game.playerEntryTimes[playerID] {
                game.playtimes[playerID, default: 0] += Date().timeIntervalSince(entryTime)
                game.playerEntryTimes[playerID] = nil  // Clear the entry time since the player is now off the court
            }
        }

        game.gameStartTime = nil
        game.isPaused = true
        updateGame(game)
    }

    func resumeGame(for game: inout GameData) {
        game.gameStartTime = Date()
        game.isPaused = false

        // Update entry times for all selected players
        for playerID in game.selectedPlayerIDs {
            game.playerEntryTimes[playerID] = Date()
        }
        updateGame(game)
    }


    func resetGame(for game: inout GameData) {
        game.gameStartTime = nil
        game.totalElapsedTime = 0
        game.playtimes = [:]
        game.playerEntryTimes = [:]
        updateGame(game)
    }

    func updatePlayerTimes(for game: inout GameData) {
        guard !game.isPaused, let startTime = game.gameStartTime else { return }
        
        let currentTime = Date()
        for playerID in game.selectedPlayerIDs {
            if let entryTime = game.playerEntryTimes[playerID] {
                let playTime = currentTime.timeIntervalSince(entryTime)
                game.playtimes[playerID, default: 0] += playTime
                game.playerEntryTimes[playerID] = currentTime
            }
        }
    }

    func togglePlayerSelection(_ player: Player, in gameId: UUID) {
        if let index = games.firstIndex(where: { $0.id == gameId }) {
            var game = games[index]
            if game.selectedPlayerIDs.contains(player.id) {
                game.selectedPlayerIDs.removeAll { $0 == player.id }
                if let entryTime = game.playerEntryTimes[player.id] {
                    let playTime = Date().timeIntervalSince(entryTime)
                    game.playtimes[player.id, default: 0] += playTime
                    game.playerEntryTimes[player.id] = nil
                }
            } else {
                game.selectedPlayerIDs.append(player.id)
                game.playerEntryTimes[player.id] = Date()
            }
            games[index] = game
            saveGames() // Add this line to persist the changes
            objectWillChange.send()
        }
    }

    func currentElapsedTime(for game: GameData) -> TimeInterval {
        if let startTime = game.gameStartTime, !game.isPaused {
            return game.totalElapsedTime + Date().timeIntervalSince(startTime)
        } else {
            return game.totalElapsedTime
        }
    }

    func currentPlayTime(for player: Player, in game: GameData) -> TimeInterval {
        let savedTime = game.playtimes[player.id] ?? 0
        if game.selectedPlayerIDs.contains(player.id),
           let entryTime = game.playerEntryTimes[player.id],
           !game.isPaused {
            return savedTime + Date().timeIntervalSince(entryTime)
        } else {
            return savedTime
        }
    }

    func endGame(for game: inout GameData) {
        game.endTime = Date()
        game.isPaused = true
        game.gameStartTime = nil
        updateGame(game)
    }
    
    func updateGameTime(for gameId: UUID) {
        if let index = games.firstIndex(where: { $0.id == gameId }) {
            var game = games[index]
            if !game.isPaused && game.gameStartTime != nil {
                game.totalElapsedTime = currentElapsedTime(for: game)
                updatePlayerTimes(for: &game)
                games[index] = game
                saveGames() // Save the updated game state
                objectWillChange.send()
            }
        }
    }
}
