import Foundation
import Combine

class GameManager: ObservableObject {
    static let shared = GameManager()
    
    @Published var games: [GameData] = []
    @Published var players: [Player] = []
    @Published var settings: Settings {
        didSet {
            print("DEBUG: Settings didSet called - about to save quarters: \(settings.targetQuartersPerPlayer)")
            saveSettings()
        }
    }
    
    private let gamesKey = "savedGames"
    private let playersKey = "savedPlayers"
    private let settingsKey = "savedSettings"
    
    private init() {
        print("DEBUG: GameManager init start")
        
        // First initialize with default settings
        self.settings = Settings()
        print("DEBUG: Settings created with default values")
        
        // Then load any saved settings
        loadSettings()
        print("DEBUG: Settings loaded from storage")
        
        // Load other data
        loadPlayers()
        loadGames()
        
        // Generate dummy data but don't modify settings
        //TODO: remove this
//        generateDummyData()
        
        print("DEBUG: GameManager init end - final quarters target: \(settings.targetQuartersPerPlayer)")
    }
    
    // MARK: - Game Methods
    
    func addGame() -> GameData {
        var newGame = GameData(from: players.map { $0.id }, trackingMode: settings.trackingMode)
        newGame.isPaused = true
        newGame.gameStartTime = nil
        newGame.totalElapsedTime = 0
        newGame.playtimes = [:]
        newGame.playerEntryTimes = [:]
        
        // Initialize quarter participation for all players if in quarter mode
        if settings.trackingMode == .quarters {
            for playerID in players.map({ $0.id }) {
                newGame.quarterParticipation[playerID] = []
            }
        }
        
        games.append(newGame)
        saveGames()
        objectWillChange.send()
        return newGame
    }

    func deleteGame(at offsets: IndexSet) {
        games.remove(atOffsets: offsets)
        saveGames()
    }
    
    func updateGame(_ game: GameData) {
        
        if let index = games.firstIndex(where: { $0.id == game.id }) {
            games[index] = game // Replace the entire game object
            objectWillChange.send()  // Notify observers of the change
            saveGames()
        } else {
            print("Game not found in games array")
        }
    }
    
    
    func saveGames() {
        if let encoded = try? JSONEncoder().encode(games) {
            UserDefaults.standard.set(encoded, forKey: gamesKey)
        }
    }
    
    func loadGames() {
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
    
    func savePlayers() {
        if let encoded = try? JSONEncoder().encode(players) {
            UserDefaults.standard.set(encoded, forKey: playersKey)
        }
    }
    
    func loadPlayers() {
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
            } else {
                // If decoding fails, create new settings with defaults
                settings = Settings()
            }
        } else {
            // If no saved settings exist, create new settings with defaults
            settings = Settings()
        }
        print("DEBUG: Settings loaded - target quarters: \(settings.targetQuartersPerPlayer), mode: \(settings.trackingMode)")
    }
    
    func saveSettings() {
        if let encoded = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(encoded, forKey: settingsKey)
            print("DEBUG: Settings saved - target quarters: \(settings.targetQuartersPerPlayer), mode: \(settings.trackingMode)")
        }
    }
    
    func updateSettings(_ newSettings: Settings) {
        settings = newSettings
        // The didSet observer will automatically call saveSettings()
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
            
            if game.gameStartTime == nil {
                // Starting the game for the first time
                game.gameStartTime = Date()
                game.isPaused = false
                for playerID in game.selectedPlayerIDs {
                    game.playerEntryTimes[playerID] = Date()
                }
            } else if game.isPaused {
                // Resuming the game
                game.gameStartTime = Date()
                game.isPaused = false
                for playerID in game.selectedPlayerIDs {
                    game.playerEntryTimes[playerID] = Date()
                }
            } else {
                // Pausing the game
                let currentTime = Date()
                game.totalElapsedTime += currentTime.timeIntervalSince(game.gameStartTime!)
                
                // Update player times before pausing
                for playerID in game.selectedPlayerIDs {
                    if let entryTime = game.playerEntryTimes[playerID] {
                        game.playtimes[playerID, default: 0] += currentTime.timeIntervalSince(entryTime)
                    }
                }
                
                game.isPaused = true
                game.gameStartTime = nil
                game.playerEntryTimes = [:]
            }
            
            games[index] = game
            saveGames()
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
        let currentTime = Date()
        for playerID in game.selectedPlayerIDs {
            if let entryTime = game.playerEntryTimes[playerID] {
                let playDuration = currentTime.timeIntervalSince(entryTime)
                game.playtimes[playerID, default: 0] += playDuration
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
        if game.isPaused {
            return game.totalElapsedTime
        } else if let startTime = game.gameStartTime {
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

extension GameManager {
    func generateDummyData() {
        // Clear existing data
        games.removeAll()
        players.removeAll()
        
        // Don't modify settings here - remove any settings modifications
        // Let's preserve the default settings or user's saved settings
        
        // Generate players
        let playerNames = ["John Smith", "Emma Johnson", "Michael Brown", "Sophia Davis", "William Wilson", "Olivia Taylor", "James Anderson", "Ava Thomas", "Robert Martinez", "Isabella Jackson", "David White", "Mia Harris", "Joseph Thompson", "Charlotte Clark", "Charles Lewis"]
        
        for name in playerNames {
            let player = Player(name: name)
            players.append(player)
        }
        
        // Generate games for a season (let's say 20 games)
        let seasonStart = Calendar.current.date(byAdding: .month, value: -3, to: Date())!
        for i in 0..<20 {
            let gameDate = Calendar.current.date(byAdding: .day, value: i * 3, to: seasonStart)!
            var game = GameData(from: players.map { $0.id }, trackingMode: .time)
            game.gameStartTime = gameDate
            game.totalElapsedTime = TimeInterval.random(in: 2400...3000)
            game.endTime = gameDate.addingTimeInterval(game.totalElapsedTime)
            game.isPaused = true
            
            // All players participate in every game
            game.selectedPlayerIDs = players.map { $0.id }
            
            // Generate varied play times for all players
            var remainingTime = game.totalElapsedTime
            for (index, playerID) in game.selectedPlayerIDs.enumerated() {
                if index == game.selectedPlayerIDs.count - 1 {
                    game.playtimes[playerID] = remainingTime
                } else {
                    let baseTime = remainingTime / Double(game.selectedPlayerIDs.count - index)
                    let variation = Double.random(in: 0.5...1.5)
                    let playTime = min(max(baseTime * variation, 60), remainingTime - 60)
                    game.playtimes[playerID] = playTime
                    remainingTime -= playTime
                }
            }
            
            games.append(game)
        }
        
        // Save the generated data
        saveGames()
        savePlayers()
        
        // Notify observers of the change
        objectWillChange.send()
    }
}
