import SwiftUI
import Charts
import StoreKit

struct PlayerData: Identifiable {
    let id = UUID()
    let name: String
    let gameIndex: Int
    let playTime: TimeInterval
    let points: Int
}

struct ChartView: View {
    let title: String
    let data: [PlayerData]
    let chartType: ChartType
    let allPlayers: [String]
    let playerColors: [String: Color]
    let selectedStat: StatsView.StatType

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
                        y: .value(selectedStat == .playTime ? "Time" : "Points",
                                selectedStat == .playTime ? player.playTime / 60 : Double(player.points))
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
                        y: .value(selectedStat == .playTime ? "Time" : "Points",
                                selectedStat == .playTime ? player.playTime / 60 : Double(player.points))
                    )
                    .foregroundStyle(by: .value("Player", player.name))
                    PointMark(
                        x: .value("Game", player.gameIndex),
                        y: .value(selectedStat == .playTime ? "Time" : "Points",
                                selectedStat == .playTime ? player.playTime / 60 : Double(player.points))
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
                        angle: .value(selectedStat == .playTime ? "Time" : "Points",
                                    selectedStat == .playTime ? player.playTime : Double(player.points)),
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

struct PremiumUpgradeButton: View {
    @State private var showPaywall = false
    
    var body: some View {
        Button(action: {
            showPaywall = true
        }) {
            VStack(spacing: 4) {
                HStack {
                    Image(systemName: "crown.fill")
                        .foregroundColor(.yellow)
                    Text("Upgrade to Premium")
                        .fontWeight(.semibold)
                    Image(systemName: "crown.fill")
                        .foregroundColor(.yellow)
                }
                Text("Track scores and unlock advanced stats")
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

struct StatsView: View {
    @ObservedObject var gameManager: GameManager
    @State private var selectedGameIndex: Int = -1
    @State private var showDeleteAlert = false
    @State private var showGamePicker = false
    @State private var selectedStat: StatType = .playTime
    @State private var showPaywall = false
    
    enum StatType {
        case playTime
        case points
    }

    // Add sorted games property
    private var sortedGames: [(index: Int, game: GameData)] {
        gameManager.games.enumerated().map { (index, game) in
            (index: index, game: game)
        }.sorted { first, second in
            let firstDate = first.game.endTime ?? first.game.gameStartTime ?? Date.distantPast
            let secondDate = second.game.endTime ?? second.game.gameStartTime ?? Date.distantPast
            return firstDate > secondDate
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

    private var averageChartData: [PlayerData] {
        if selectedGameIndex == -1 {
            let playerStats = Dictionary(grouping: gameManager.games.flatMap { game in
                game.playerIDs.compactMap { playerID -> (UUID, TimeInterval, Int)? in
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
                    
                    let points = game.playerPoints[playerID] ?? 0
                    return (playerID, playTime, points)
                }
            }, by: { $0.0 })
            
            return playerStats.compactMap { (playerID, stats) -> PlayerData? in
                guard let player = gameManager.players.first(where: { $0.id == playerID }) else {
                    return nil
                }
                
                let averagePlayTime = stats.map { $0.1 }.reduce(0, +) / Double(stats.count)
                let averagePoints = Double(stats.map { $0.2 }.reduce(0, +)) / Double(stats.count)
                
                return PlayerData(
                    name: player.name,
                    gameIndex: -1,
                    playTime: averagePlayTime,
                    points: Int(round(averagePoints))
                )
            }.sorted { $0.name < $1.name }
        } else {
            let game = gameManager.games[selectedGameIndex]
            return game.playerIDs.compactMap { playerID in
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
                
                let points = game.playerPoints[playerID] ?? 0
                return PlayerData(
                    name: player.name,
                    gameIndex: selectedGameIndex,
                    playTime: playTime,
                    points: points
                )
            }.sorted { $0.name < $1.name }
        }
    }

    private var lineChartData: [PlayerData] {
        gameManager.games.enumerated().flatMap { (gameIndex, game) in
            game.playerIDs.compactMap { playerID in
                if let player = gameManager.players.first(where: { $0.id == playerID }) {
                    let playTime: Double
                    if game.trackingMode == .time {
                        playTime = game.playtimes[playerID] ?? 0
                    } else {
                        let quartersPlayed = game.quarterParticipation[playerID]?.count ?? 0
                        playTime = Double(quartersPlayed * gameManager.settings.quarterLengthMinutes * 60)
                    }
                    let points = game.playerPoints[playerID] ?? 0
                    return PlayerData(
                        name: player.name,
                        gameIndex: gameIndex,
                        playTime: playTime,
                        points: points
                    )
                }
                return nil
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if !gameManager.premiumUser {
                    PremiumUpgradeButton()
                }
                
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

                Picker("Stat Type", selection: $selectedStat) {
                    Text("Play Time").tag(StatType.playTime)
                    Text("Points").tag(StatType.points)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                .onChange(of: selectedStat) { _, newValue in
                    if newValue == .points && !gameManager.premiumUser {
                        selectedStat = .playTime
                        showPaywall = true
                    }
                }

                gamePickerButton

                if !averageChartData.isEmpty {
                    let playerColors = generatePlayerColors()  // Generate colors once
                    
                    ChartView(title: selectedStat == .playTime ? "Playtime by Player" : "Points by Player", 
                             data: averageChartData, 
                             chartType: .bar,
                             allPlayers: allPlayers,
                             playerColors: playerColors,
                             selectedStat: selectedStat)
                    
                    if selectedGameIndex == -1 {
                        ChartView(title: selectedStat == .playTime ? "Playtime Over Time" : "Points Over Time", 
                                 data: lineChartData, 
                                 chartType: .line,
                                 allPlayers: allPlayers,
                                 playerColors: playerColors,
                                 selectedStat: selectedStat)
                    }
                    
                    ChartView(title: selectedStat == .playTime ? "Playtime Distribution" : "Points Distribution", 
                             data: averageChartData, 
                             chartType: .pie,
                             allPlayers: allPlayers,
                             playerColors: playerColors,
                             selectedStat: selectedStat)
                    
                    if selectedStat == .playTime {
                        AveragePlaytimeView(averagePlaytime: averageChartData.map { $0.playTime }.reduce(0, +) / Double(averageChartData.count))
                    } else {
                        AveragePointsView(averagePoints: Double(averageChartData.map { $0.points }.reduce(0, +)) / Double(averageChartData.count))
                    }
                    
                    PlayerListingView(chartData: averageChartData, selectedGameIndex: selectedGameIndex, selectedStat: selectedStat)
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
        .sheet(isPresented: $showPaywall) {
            Paywall()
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

            ForEach(sortedGames, id: \.index) { indexedGame in
                Button(action: {
                    selectedGameIndex = indexedGame.index
                    showGamePicker = false
                }) {
                    if let date = indexedGame.game.endTime ?? indexedGame.game.gameStartTime {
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

struct AveragePointsView: View {
    let averagePoints: Double

    var body: some View {
        HStack {
            Text("Average Points:")
                .font(.headline)
            Text(String(format: "%.1f", averagePoints))
                .font(.subheadline)
        }
        .padding(.horizontal)
        .themedForeground()
    }
}

struct PlayerListingView: View {
    let chartData: [PlayerData]
    let selectedGameIndex: Int
    let selectedStat: StatsView.StatType

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(selectedStat == .playTime ? "Players and Playtimes" : "Players and Points")
                .font(.headline)
                .padding(.horizontal)
                .themedForeground()

            List {
                ForEach(chartData) { playerData in
                    HStack {
                        Text("\(playerData.name) \(selectedGameIndex == -1 ? "(Avg)" : "(Game \(playerData.gameIndex + 1))")")
                        Spacer()
                        if selectedStat == .playTime {
                            Text(formatTime(playerData.playTime))
                        } else {
                            Text("\(playerData.points) pts")
                        }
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

struct GamePickerView: View {
    @Binding var selectedGameIndex: Int
    let gameManager: GameManager
    @Environment(\.dismiss) private var dismiss

    private var sortedGames: [(index: Int, game: GameData)] {
        gameManager.games.enumerated().map { (index, game) in
            (index: index, game: game)
        }.sorted { first, second in
            let firstDate = first.game.endTime ?? first.game.gameStartTime ?? Date.distantPast
            let secondDate = second.game.endTime ?? second.game.gameStartTime ?? Date.distantPast
            return firstDate > secondDate
        }
    }

    var body: some View {
        NavigationView {
            List {
                Button(action: {
                    selectedGameIndex = -1
                    dismiss()
                }) {
                    Text("All Games")
                        .themedForeground()
                }
                .listRowBackground(Theme.secondary)

                ForEach(sortedGames, id: \.index) { indexedGame in
                    Button(action: {
                        selectedGameIndex = indexedGame.index
                        dismiss()
                    }) {
                        if let date = indexedGame.game.endTime ?? indexedGame.game.gameStartTime {
                            Text(formatDate(date))
                                .themedForeground()
                        } else {
                            Text("Current Game")
                                .themedForeground()
                        }
                    }
                    .listRowBackground(Theme.secondary)
                }
            }
            .scrollContentBackground(.hidden)
            .themedBackground()
            .navigationTitle("Select Game")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    StatsView(gameManager: GameManager.shared)
}
