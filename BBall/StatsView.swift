import SwiftUI
import Charts

struct PlayerData: Identifiable {
    let id = UUID()
    let name: String
    let gameIndex: Int
    let playTime: Double
}

struct ChartView: View {
    let title: String
    let data: [PlayerData]
    let chartType: ChartType
    let allPlayers: [String]
    let playerColors: [String: Color]

    enum ChartType {
        case bar, line, pie
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .padding(.horizontal)
                .themedForeground()

            switch chartType {
            case .bar:
                Chart(data) { player in
                    BarMark(
                        x: .value("Player", player.name),
                        y: .value("Time", player.playTime)
                    )
                    .foregroundStyle(by: .value("Player", player.name))
                }
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisValueLabel(orientation: .vertical)
                            .foregroundStyle(Theme.text)
                    }
                }
                .chartYAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .foregroundStyle(Theme.text)
                    }
                }
                .chartForegroundStyleScale(domain: allPlayers, range: allPlayers.map { playerColors[$0] ?? .gray })
            case .line:
                Chart(data) { player in
                    LineMark(
                        x: .value("Game", player.gameIndex),
                        y: .value("Time", player.playTime)
                    )
                    .foregroundStyle(by: .value("Player", player.name))
                    PointMark(
                        x: .value("Game", player.gameIndex),
                        y: .value("Time", player.playTime)
                    )
                    .foregroundStyle(by: .value("Player", player.name))
                }
                .chartXAxis {
                    AxisMarks(values: .automatic) { value in
                        if let gameIndex = value.as(Int.self) {
                            AxisValueLabel("Game \(gameIndex + 1)")
                                .foregroundStyle(Theme.text)
                        }
                    }
                }
                .chartYAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .foregroundStyle(Theme.text)
                    }
                }
                .chartForegroundStyleScale(domain: allPlayers, range: allPlayers.map { playerColors[$0] ?? .gray })
                .chartLegend(position: .bottom)
            case .pie:
                Chart(data) { player in
                    SectorMark(
                        angle: .value("Time", player.playTime),
                        innerRadius: .ratio(0.618),
                        angularInset: 1.5
                    )
                    .foregroundStyle(by: .value("Player", player.name))
                }
                .chartForegroundStyleScale(domain: allPlayers, range: allPlayers.map { playerColors[$0] ?? .gray })
                .chartLegend(position: .bottom)
            }
        }
        .padding()
        .background(Theme.secondary)
        .cornerRadius(12)
        .frame(height: 300)
    }
}

struct StatsView: View {
    @ObservedObject var gameManager: GameManager
    @State private var selectedGameIndex: Int = -1
    @State private var showDeleteAlert = false
    @State private var showGamePicker = false

    private var averageChartData: [PlayerData] {
        if selectedGameIndex == -1 {
            let playerAverages = Dictionary(grouping: gameManager.games.flatMap { game in
                game.playerIDs.compactMap { playerID -> (UUID, TimeInterval)? in
                    guard let player = gameManager.players.first(where: { $0.id == playerID }) else {
                        return nil
                    }
                    
                    let playTime: TimeInterval
                    if game.trackingMode == .time {
                        playTime = game.playtimes[playerID] ?? 0
                    } else {
                        let quartersPlayed = game.quarterParticipation[playerID]?.count ?? 0
                        playTime = TimeInterval(quartersPlayed * gameManager.settings.quarterLengthMinutes * 60)
                    }
                    return (playerID, playTime)
                }
            }, by: { $0.0 })
            .mapValues { playerTimes -> TimeInterval in
                if playerTimes.isEmpty { return 0 }
                return playerTimes.map { $0.1 }.reduce(0, +) / TimeInterval(playerTimes.count)
            }
            
            return playerAverages.compactMap { (playerID, averageTime) -> PlayerData? in
                guard let player = gameManager.players.first(where: { $0.id == playerID }) else {
                    return nil
                }
                return PlayerData(name: player.name, gameIndex: -1, playTime: averageTime)
            }.sorted { $0.name < $1.name }
        } else {
            guard selectedGameIndex < gameManager.games.count else {
                return []
            }
            
            let game = gameManager.games[selectedGameIndex]
            return game.playerIDs.compactMap { playerID -> PlayerData? in
                guard let player = gameManager.players.first(where: { $0.id == playerID }) else {
                    return nil
                }
                
                let playTime: TimeInterval
                if game.trackingMode == .time {
                    playTime = game.playtimes[playerID] ?? 0
                } else {
                    let quartersPlayed = game.quarterParticipation[playerID]?.count ?? 0
                    playTime = TimeInterval(quartersPlayed * gameManager.settings.quarterLengthMinutes * 60)
                }
                return PlayerData(name: player.name, gameIndex: selectedGameIndex, playTime: playTime)
            }.sorted { $0.name < $1.name }
        }
    }

    private var lineChartData: [PlayerData] {
        // For line chart when "All Games" is selected
        gameManager.games.enumerated().flatMap { (gameIndex, game) in
            game.playerIDs.compactMap { playerID in
                if let player = gameManager.players.first(where: { $0.id == playerID }) {
                    let playTime: Double
                    if game.trackingMode == .time {
                        playTime = game.playtimes[playerID] ?? 0
                    } else {
                        // For quarter-based games, calculate time based on quarters played
                        let quartersPlayed = game.quarterParticipation[playerID]?.count ?? 0
                        playTime = Double(quartersPlayed * gameManager.settings.quarterLengthMinutes * 60)
                    }
                    return PlayerData(name: player.name, gameIndex: gameIndex, playTime: playTime)
                }
                return nil
            }
        }
    }

    // Add this computed property to get consistent player ordering
    private var allPlayers: [String] {
        let playersFromAverage = Set(averageChartData.map { $0.name })
        let playersFromLine = Set(lineChartData.map { $0.name })
        return Array(playersFromAverage.union(playersFromLine)).sorted()
    }

    // Add this function to generate colors at the parent level
    private func generatePlayerColors() -> [String: Color] {
        var colors: [String: Color] = [:]
        
        for (index, name) in allPlayers.enumerated() {
            let hue = Double(index) / Double(allPlayers.count)
            colors[name] = Color(hue: hue, saturation: 0.7, brightness: 0.9)
        }
        
        return colors
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Text("Player Stats")
                        .font(.largeTitle)
                        .themedForeground()
                    Spacer()
                    if selectedGameIndex != -1 {
                        Button(action: {
                            showDeleteAlert = true
                        }) {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                    }
                }
                .padding(.horizontal)

                gamePickerButton

                if !averageChartData.isEmpty {
                    let playerColors = generatePlayerColors()  // Generate colors once
                    
                    ChartView(title: "Playtime by Player", 
                             data: averageChartData, 
                             chartType: .bar,
                             allPlayers: allPlayers,
                             playerColors: playerColors)  // Pass the colors
                    
                    if selectedGameIndex == -1 {
                        ChartView(title: "Playtime Over Time", 
                                 data: lineChartData, 
                                 chartType: .line,
                                 allPlayers: allPlayers,
                                 playerColors: playerColors)  // Pass the colors
                    }
                    
                    ChartView(title: "Playtime Distribution", 
                             data: averageChartData, 
                             chartType: .pie,
                             allPlayers: allPlayers,
                             playerColors: playerColors)  // Pass the colors
                    
                    AveragePlaytimeView(averagePlaytime: averageChartData.map { $0.playTime }.reduce(0, +) / Double(averageChartData.count))
                    PlayerListingView(chartData: averageChartData, selectedGameIndex: selectedGameIndex)
                } else {
                    Text("No data available for the selected game")
                        .padding()
                        .themedForeground()
                }
            }
            .padding(.vertical)
        }
        .themedBackground()
        .sheet(isPresented: $showGamePicker) {
            gamePickerList
        }
        .alert(isPresented: $showDeleteAlert) {
            Alert(
                title: Text("Delete Game"),
                message: Text("Are you sure you want to delete this game?"),
                primaryButton: .destructive(Text("Delete")) {
                    deleteSelectedGame()
                },
                secondaryButton: .cancel()
            )
        }
    }

    private var gamePickerButton: some View {
        Button(action: {
            showGamePicker = true
        }) {
            HStack {
                if selectedGameIndex == -1 {
                    Text("All Games")
                } else if selectedGameIndex < gameManager.games.count,
                          let game = gameManager.games[safe: selectedGameIndex],
                          let date = game.endTime ?? game.gameStartTime {
                    Text(formatGameDate(date))
                } else {
                    Text("Select Game")
                }
                Spacer()
                Image(systemName: "chevron.down")
                    .themedForeground()
            }
            .padding()
            .background(Theme.secondary.opacity(0.1))
            .cornerRadius(8)
        }
        .padding(.horizontal)
    }

    private var gamePickerList: some View {
        List {
            Button(action: {
                selectedGameIndex = -1
                showGamePicker = false
            }) {
                Text("All Games")
            }

            ForEach(gameManager.games.indices, id: \.self) { index in
                Button(action: {
                    selectedGameIndex = index
                    showGamePicker = false
                }) {
                    if let date = gameManager.games[index].endTime ?? gameManager.games[index].gameStartTime {
                        Text(formatGameDate(date))
                    } else {
                        Text("Current Game")
                    }
                }
            }
        }
    }

    private func formatGameDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func deleteSelectedGame() {
        guard selectedGameIndex != -1 else { return }
        gameManager.deleteGame(at: IndexSet(integer: selectedGameIndex))
        selectedGameIndex = -1 // Reset to "All Games" after deletion
    }
}

struct AveragePlaytimeView: View {
    let averagePlaytime: TimeInterval

    var body: some View {
        HStack {
            Text("Average Playtime:")
                .font(.headline)
            Text(formatTime(averagePlaytime))
                .font(.subheadline)
        }
        .padding(.horizontal)
        .themedForeground()
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct PlayerListingView: View {
    let chartData: [PlayerData]
    let selectedGameIndex: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Players and Playtimes")
                .font(.headline)
                .padding(.horizontal)
                .themedForeground()

            List {
                ForEach(chartData) { playerData in
                    HStack {
                        Text("\(playerData.name) \(selectedGameIndex == -1 ? "(Avg)" : "(Game \(playerData.gameIndex + 1))")")
                        Spacer()
                        Text(formatTime(playerData.playTime))
                    }
                    .listRowBackground(Theme.secondary)
                }
            }
            .frame(height: 200)
            .scrollContentBackground(.hidden)
            .themedBackground()
        }
        .themedBackground()
        .themedForeground()
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct PlayerWithGame: Identifiable, Hashable {
    let id: UUID
    let gameIndex: Int
    let player: Player

    init(gameIndex: Int, player: Player) {
        self.id = UUID()
        self.gameIndex = gameIndex
        self.player = player
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: PlayerWithGame, rhs: PlayerWithGame) -> Bool {
        lhs.id == rhs.id
    }
}

// Add this extension to safely access array elements
extension Collection {
    /// Returns the element at the specified index if it is within bounds, otherwise nil.
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

#Preview {
    StatsView(gameManager: GameManager.shared)
}
