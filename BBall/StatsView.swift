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

    enum ChartType {
        case bar, line, pie
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .padding(.horizontal)

            switch chartType {
            case .bar:
                Chart(data) { player in
                    BarMark(
                        x: .value("Player", player.name),
                        y: .value("Time", player.playTime)
                    )
                }
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisValueLabel(orientation: .vertical)
                    }
                }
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
                        }
                    }
                }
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
                .chartLegend(position: .bottom)
            }
        }
        .frame(height: 300)
        .padding(.horizontal)
    }
}

struct StatsView: View {
    @ObservedObject var gameManager: GameManager
    @State private var selectedGameIndex: Int = -1
    @State private var showDeleteAlert = false
    @State private var showGamePicker = false

    private var averageChartData: [PlayerData] {
        // For bar and pie charts when "All Games" is selected
        if selectedGameIndex == -1 {
            let playerAverages = Dictionary(grouping: gameManager.games.flatMap { game in
                game.playerIDs.compactMap { playerID in
                    (playerID, game.playtimes[playerID] ?? 0)
                }
            }, by: { $0.0 })
            .mapValues { playerTimes in
                playerTimes.map { $0.1 }.reduce(0, +) / Double(playerTimes.count)
            }
            
            return playerAverages.map { (playerID, averageTime) in
                if let player = gameManager.players.first(where: { $0.id == playerID }) {
                    return PlayerData(name: player.name, gameIndex: -1, playTime: averageTime)
                }
                return PlayerData(name: "Unknown", gameIndex: -1, playTime: averageTime)
            }
        } else {
            let game = gameManager.games[selectedGameIndex]
            return game.playerIDs.compactMap { playerID in
                if let player = gameManager.players.first(where: { $0.id == playerID }) {
                    return PlayerData(name: player.name, gameIndex: selectedGameIndex, playTime: game.playtimes[playerID] ?? 0)
                }
                return nil
            }
        }
    }

    private var lineChartData: [PlayerData] {
        // For line chart when "All Games" is selected
        gameManager.games.enumerated().flatMap { (gameIndex, game) in
            game.playerIDs.compactMap { playerID in
                if let player = gameManager.players.first(where: { $0.id == playerID }) {
                    return PlayerData(name: player.name, gameIndex: gameIndex, playTime: game.playtimes[playerID] ?? 0)
                }
                return nil
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Text("Player Stats")
                        .font(.largeTitle)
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
                    ChartView(title: "Playtime by Player", data: averageChartData, chartType: .bar)
                    
                    if selectedGameIndex == -1 {
                        ChartView(title: "Playtime Over Time", data: lineChartData, chartType: .line)
                    }
                    
                    ChartView(title: "Playtime Distribution", data: averageChartData, chartType: .pie)

                    AveragePlaytimeView(averagePlaytime: averageChartData.map { $0.playTime }.reduce(0, +) / Double(averageChartData.count))
                    PlayerListingView(chartData: averageChartData, selectedGameIndex: selectedGameIndex)
                } else {
                    Text("No data available for the selected game")
                        .padding()
                }
            }
            .padding(.vertical)
        }
        .sheet(isPresented: $showGamePicker) {
            gamePickerList
        }
        .alert(isPresented: $showDeleteAlert) {
            Alert(
                title: Text("Delete Game"),
                message: Text("Are you sure you want to delete Game \(selectedGameIndex + 1)?"),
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
                Text(selectedGameIndex == -1 ? "All Games" : "Game \(selectedGameIndex + 1)")
                Spacer()
                Image(systemName: "chevron.down")
            }
            .padding()
            .background(Color.secondary.opacity(0.1))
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
                    Text("Game \(index + 1)")
                }
            }
        }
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

            List {
                ForEach(chartData) { playerData in
                    HStack {
                        Text("\(playerData.name) \(selectedGameIndex == -1 ? "(Avg)" : "(Game \(playerData.gameIndex + 1))")")
                        Spacer()
                        Text(formatTime(playerData.playTime))
                    }
                }
            }
            .frame(height: 200)
        }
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

#Preview {
    StatsView(gameManager: GameManager.shared)
}
