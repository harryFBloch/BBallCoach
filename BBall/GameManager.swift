import Foundation
import Combine

class GameManager: ObservableObject {
    static let shared = GameManager()
    
    @Published var games: [GameData] = []
    @Published var players: [Player] = []
    
    private let gamesKey = "savedGames"
    private let playersKey = "savedPlayers"
    
    private init() {
        loadGames()
        loadPlayers()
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
    
    func startStopGame(for game: inout GameData) {
        if game.isPaused {
            game.gameStartTime = Date()
            game.isPaused = false
        } else if game.gameStartTime != nil {
            game.totalElapsedTime = currentElapsedTime(for: game)
            game.gameStartTime = nil
            game.isPaused = true
        } else {
            game.gameStartTime = Date()
            game.isPaused = false
        }
        updateGame(game)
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

    func updatePlayerTimes(for game: GameData) {
        guard !game.isPaused, let startTime = game.gameStartTime else { return }
        
        var updatedGame = game
        let currentTime = Date()
        for playerID in updatedGame.selectedPlayerIDs {
            if let entryTime = updatedGame.playerEntryTimes[playerID] {
                let playTime = currentTime.timeIntervalSince(entryTime)
                updatedGame.playtimes[playerID, default: 0] += playTime
                updatedGame.playerEntryTimes[playerID] = currentTime
            }
        }
        updatedGame.totalElapsedTime = currentElapsedTime(for: updatedGame)
        updateGame(updatedGame)
    }

    func togglePlayerSelection(_ player: Player, in game: GameData) {
        var updatedGame = game
        if updatedGame.selectedPlayerIDs.contains(player.id) {
            updatedGame.selectedPlayerIDs.removeAll { $0 == player.id }
            if let entryTime = updatedGame.playerEntryTimes[player.id] {
                let playTime = Date().timeIntervalSince(entryTime)
                updatedGame.playtimes[player.id, default: 0] += playTime
                updatedGame.playerEntryTimes[player.id] = nil
            }
        } else {
            updatedGame.selectedPlayerIDs.append(player.id)
            updatedGame.playerEntryTimes[player.id] = Date()
        }
        updateGame(updatedGame)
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
           game.gameStartTime != nil {
            return savedTime + Date().timeIntervalSince(entryTime)
        } else {
            return savedTime
        }
    }
}
