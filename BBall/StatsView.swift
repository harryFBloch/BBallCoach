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

    private var chartData: [PlayerData] {
        if selectedGameIndex == -1 {
            return gameManager.games.enumerated().flatMap { (gameIndex, game) in
                game.playerIDs.compactMap { playerID in
                    if let player = gameManager.players.first(where: { $0.id == playerID }) {
                        return PlayerData(name: player.name, gameIndex: gameIndex, playTime: game.playtimes[playerID] ?? 0)
                    }
                    return nil
                }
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

                Picker("Select Game", selection: $selectedGameIndex) {
                    Text("All Games").tag(-1)
                    ForEach(gameManager.games.indices, id: \.self) { index in
                        Text("Game \(index + 1)").tag(index)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)

                if !chartData.isEmpty {
                    ChartView(title: "Playtime by Player", data: chartData, chartType: .bar)
                    
                    if selectedGameIndex == -1 {
                        ChartView(title: "Playtime Over Time", data: chartData, chartType: .line)
                    }
                    
                    ChartView(title: "Playtime Distribution", data: chartData, chartType: .pie)

                    AveragePlaytimeView(averagePlaytime: chartData.map { $0.playTime }.reduce(0, +) / Double(chartData.count))
                    PlayerListingView(chartData: chartData, selectedGameIndex: selectedGameIndex)
                } else {
                    Text("No data available for the selected game")
                        .padding()
                }
            }
            .padding(.vertical)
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
