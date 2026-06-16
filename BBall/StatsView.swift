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

struct TimelineData: Identifiable {
    let id = UUID()
    let timeOrQuarter: Double  // Time in minutes or quarter number
    let pointsInInterval: Int  // Points scored in this interval
    let playerPoints: [(name: String, points: Int)]  // Points per player at this time
    let activePlayerNames: [String]
    let isQuarterMode: Bool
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
        if (!GameManager.shared.premiumUser) {
            Button(action: {
                showPaywall = true
            }) {
                VStack(spacing: 4) {
                    HStack {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.orange)
                        Text("Upgrade to Premium")
                            .fontWeight(.semibold)
                            .font(.title)
                        Image(systemName: "crown.fill")
                            .foregroundColor(.orange)
                    }
                    Text("Track scores and unlock advanced stats")
                        .font(.subheadline)
                        .opacity(0.8)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(.purple)
                .foregroundColor(Theme.text)
                .cornerRadius(12)
                .padding(.horizontal)
            }
            .sheet(isPresented: $showPaywall) {
                Paywall()
            }
        }
    }
}

struct TimelineChartView: View {
    let data: [TimelineData]
    @Binding var selectedPoint: TimelineData?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Points Timeline")
                .font(.headline)
                .padding(.horizontal)
                .themedForeground()
            
            Chart(data) { point in
                LineMark(
                    x: .value(point.isQuarterMode ? "Quarter" : "Time", point.timeOrQuarter),
                    y: .value("Points", point.pointsInInterval)
                )
                .foregroundStyle(Theme.accent)
                
                PointMark(
                    x: .value(point.isQuarterMode ? "Quarter" : "Time", point.timeOrQuarter),
                    y: .value("Points", point.pointsInInterval)
                )
                .foregroundStyle(Theme.accent)
                .symbol(.circle)
                .symbolSize(30)
                .opacity(selectedPoint?.id == point.id ? 1 : 0.5)
            }
            .chartXAxis {
                AxisMarks { value in
                    if let first = data.first, first.isQuarterMode {
                        // Quarter mode: show explicit quarters 1-4
                        let quarterValue = value.as(Double.self) ?? 0
                        if quarterValue >= 1 && quarterValue <= 4 {
                            AxisValueLabel {
                                Text("Q\(Int(quarterValue))")
                                    .foregroundStyle(Theme.text)
                            }
                        }
                    } else {
                        // Time mode: show regular intervals
                        AxisValueLabel()
                            .foregroundStyle(Theme.text)
                    }
                }
            }
            .chartXScale(domain: data.first?.isQuarterMode == true ? 1.0...4.0 : 
                data.isEmpty ? 0.0...1.0 : 0.0...(data.map { $0.timeOrQuarter }.max() ?? 1.0))
            .chartYAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .foregroundStyle(Theme.text)
                }
            }
            .frame(height: 200)
            .chartOverlay { proxy in
                GeometryReader { geometry in
                    Rectangle().fill(.clear).contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    let x = value.location.x - geometry[proxy.plotAreaFrame].origin.x
                                    guard x >= 0, x <= proxy.plotAreaSize.width else { return }
                                    
                                    let xCurrent = proxy.value(atX: x, as: Double.self) ?? 0
                                    if let closest = data.min(by: { abs($0.timeOrQuarter - xCurrent) < abs($1.timeOrQuarter - xCurrent) }) {
                                        selectedPoint = closest
                                    }
                                }
                                .onEnded { _ in
                                    // Keep the selection
                                }
                        )
                }
            }
            
            if let selected = selectedPoint {
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(selected.isQuarterMode ? "Quarter" : "Time"): \(formatTimeOrQuarter(selected))")
                        .font(.headline)
                    Text("Points Scored: \(selected.pointsInInterval)")
                        .font(.subheadline)
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Points by Player:")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        ForEach(selected.playerPoints.filter { $0.points > 0 }, id: \.name) { player in
                            HStack {
                                Text(player.name)
                                Spacer()
                                Text("\(player.points)pts")
                                    .foregroundColor(Theme.accent)
                            }
                            .font(.subheadline)
                        }
                    }
                }
                .padding()
                .background(Theme.secondary)
                .cornerRadius(12)
                .shadow(radius: 5)
                .transition(.opacity)
            }
        }
        .padding()
        .background(Theme.secondary.opacity(0.5))
        .cornerRadius(12)
         .onAppear {
                print("\n=== Timeline Data Debug ===")
                print("Number of data points: \(data.count)")
                for point in data {
                    print("\nQuarter/Time: \(point.timeOrQuarter)")
                    print("Points in interval: \(point.pointsInInterval)")
                    print("Player Points:")
                    for playerPoint in point.playerPoints {
                        print("  \(playerPoint.name): \(playerPoint.points)")
                    }
                    print("Active Players: \(point.activePlayerNames.joined(separator: ", "))")
                    print("Is Quarter Mode: \(point.isQuarterMode)")
                    print("---")
                }
            }
    }
    
    private func formatTimeOrQuarter(_ point: TimelineData) -> String {
        if point.isQuarterMode {
            return "Quarter \(Int(point.timeOrQuarter))"
        } else {
            let minutes = Int(point.timeOrQuarter)
            return "\(minutes) minutes"
        }
    }
}

struct PlayerCombination: Identifiable {
    let id = UUID()
    let players: [String]
    let minutesPlayed: Double
    let pointsScored: Int
    
    var pointsPerMinute: Double {
        return minutesPlayed > 0 ? Double(pointsScored) / minutesPlayed : 0
    }
}

struct PlayerCombinationsView: View {
    let combinations: [PlayerCombination]
    let maxPointsPerMinute: Double
    @State private var showingInfo = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Player Combinations Analysis")
                    .font(.headline)
                    .themedForeground()
                
                Button(action: {
                    showingInfo = true
                }) {
                    Image(systemName: "info.circle")
                        .foregroundColor(Theme.accent)
                }
                .alert("About Player Combinations", isPresented: $showingInfo) {
                    Button("Got it", role: .cancel) { }
                } message: {
                    Text("This analysis shows how well pairs of players perform together.\n\n• Points/min: Points scored per minute when both players are on the court\n• Bar length: Relative scoring effectiveness\n• Time: Total minutes played together\n\nLonger bars and higher points/min indicate more effective player combinations.")
                }
            }
            .padding(.horizontal)
            
            ScrollView {
                VStack(spacing: 12) {
                    // Header row explaining the metrics
                    HStack {
                        Text("Player Pair")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Spacer()
                        Text("Points/min")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal)
                    
                    ForEach(combinations.sorted { $0.pointsPerMinute > $1.pointsPerMinute }) { combo in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(combo.players.joined(separator: " + "))
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                Text(String(format: "%.1f mins played • %d points", combo.minutesPlayed, combo.pointsScored))
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            
                            Spacer()
                            
                            Text(String(format: "%.2f", combo.pointsPerMinute))
                                .font(.headline)
                                .foregroundColor(Theme.accent)
                        }
                        .padding()
                        .background(
                            GeometryReader { geometry in
                                Theme.secondary
                                    .opacity(0.3)
                                    .overlay(
                                        Rectangle()
                                            .fill(Theme.accent.opacity(0.2))
                                            .frame(width: geometry.size.width * CGFloat(combo.pointsPerMinute / maxPointsPerMinute))
                                    )
                            }
                        )
                        .cornerRadius(8)
                    }
                }
                .padding(.horizontal)
            }
            .frame(height: 300)
        }
        .padding()
        .background(Theme.secondary.opacity(0.5))
        .cornerRadius(12)
    }
}

private func calculatePlayerCombinations(game: GameData, players: [Player]) -> [PlayerCombination] {
    var combinations: [PlayerCombination] = []
    
    // Get all possible pairs of players
    let playerIDs = game.playerIDs
    for i in 0..<playerIDs.count {
        for j in (i+1)..<playerIDs.count {
            let player1ID = playerIDs[i]
            let player2ID = playerIDs[j]
            
            guard let player1 = players.first(where: { $0.id == player1ID }),
                  let player2 = players.first(where: { $0.id == player2ID }) else {
                continue
            }
            
            // Calculate time played together
            var minutesPlayed = 0.0
            var pointsScored = 0
            
            if game.trackingMode == .quarters {
                // For quarter-based games
                let player1Quarters = game.quarterParticipation[player1ID] ?? []
                let player2Quarters = game.quarterParticipation[player2ID] ?? []
                let sharedQuarters = player1Quarters.intersection(player2Quarters)
                minutesPlayed = Double(sharedQuarters.count * GameManager.shared.settings.quarterLengthMinutes)
                
                // Calculate points scored during shared quarters
                for event in game.scoringHistory {
                    if let quarter = event.quarter,
                       sharedQuarters.contains(quarter) &&
                        (event.playerID == player1ID || event.playerID == player2ID) {
                        pointsScored += event.points
                    }
                }
            } else {
                // For time-based games
                // This is a simplified calculation - could be made more precise with entry/exit times
                let player1Time = game.playtimes[player1ID] ?? 0
                let player2Time = game.playtimes[player2ID] ?? 0
                minutesPlayed = min(player1Time, player2Time) / 60.0
                
                // Calculate points scored while both were playing
                // This is an approximation since we don't track exact overlapping times
                pointsScored = (game.playerPoints[player1ID] ?? 0) + (game.playerPoints[player2ID] ?? 0)
            }
            
            if minutesPlayed > 0 {
                combinations.append(PlayerCombination(
                    players: [player1.name, player2.name],
                    minutesPlayed: minutesPlayed,
                    pointsScored: pointsScored
                ))
            }
        }
    }
    
    return combinations
}

struct StatsView: View {
    @ObservedObject var gameManager: GameManager
    @State private var selectedGameIndex: Int = -1 {
        didSet {
            if selectedGameIndex >= gameManager.games.count || selectedGameIndex < -1 {
                selectedGameIndex = -1
            }
        }
    }
    @State private var showDeleteAlert = false
    @State private var showGamePicker = false
    @State private var selectedStat: StatType = .playTime
    @State private var showPaywall = false
    @State private var selectedTimelinePoint: TimelineData?
    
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

    private var selectedGame: GameData? {
        guard selectedGameIndex >= 0,
              selectedGameIndex < gameManager.games.count else {
            return nil
        }
        return gameManager.games[selectedGameIndex]
    }

    private var averageChartData: [PlayerData] {
        if selectedGameIndex == -1 {
            // All games average calculation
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
                
                let averagePlayTime = stats.map { $0.1 }.reduce(0, +) / Double(max(stats.count, 1))
                let averagePoints = Double(stats.map { $0.2 }.reduce(0, +)) / Double(max(stats.count, 1))
                
                return PlayerData(
                    name: player.name,
                    gameIndex: -1,
                    playTime: averagePlayTime,
                    points: Int(round(averagePoints))
                )
            }.sorted { $0.name < $1.name }
        } else {
            // Single game data
            guard let game = selectedGame else { return [] }
            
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

    private var timelineData: [TimelineData] {
        guard let game = selectedGame else { return [] }
        
        var data: [TimelineData] = []
        let isQuarterMode = game.trackingMode == .quarters
        
        if isQuarterMode {
            // Quarter-based timeline
            for quarter in 1...4 {
                // For active players, use either quarterParticipation or selectedPlayerIDs for the final quarter
                let activePlayers = quarter == game.currentQuarter && !game.isPaused ? 
                    game.selectedPlayerIDs : // Use currently selected players for active quarter
                    game.quarterParticipation.filter { $0.value.contains(quarter) }.map { $0.key } // Use recorded participation for past quarters
                
                let playerNames = activePlayers.compactMap { playerID in
                    gameManager.players.first(where: { $0.id == playerID })?.name
                }
                
                // Calculate points scored in this quarter
                let quarterEvents = game.scoringHistory.filter { event in
                    event.quarter == quarter
                }
                
                var playerPointsInQuarter: [(name: String, points: Int)] = []
                var quarterPoints = 0
                
                // Calculate points for each player in this quarter
                for playerID in activePlayers {
                    let playerEvents = quarterEvents.filter { $0.playerID == playerID }
                    let points = playerEvents.reduce(0) { $0 + $1.points }
                    
                    if let playerName = gameManager.players.first(where: { $0.id == playerID })?.name {
                        if points > 0 {
                            playerPointsInQuarter.append((name: playerName, points: points))
                            quarterPoints += points
                        }
                    }
                }
                
                data.append(TimelineData(
                    timeOrQuarter: Double(quarter),
                    pointsInInterval: quarterPoints,
                    playerPoints: playerPointsInQuarter,
                    activePlayerNames: playerNames,
                    isQuarterMode: true
                ))
            }
        } else {
            // Time-based timeline
            // Get all scoring events sorted by time
            let sortedEvents = game.scoringHistory.sorted { $0.timestamp < $1.timestamp }
            guard !sortedEvents.isEmpty else { return [] }
            
            // Get the time range
            let startTime: Date
            let endTime: Date
            let totalDuration: TimeInterval
            
            if let gameStart = game.gameStartTime {
                // Game is in progress
                startTime = gameStart
                endTime = Date()
                totalDuration = gameManager.currentElapsedTime(for: game)
                print("DEBUG: Game in progress - Start: \(startTime), End: \(endTime), Duration: \(totalDuration)")
            } else if let gameEnd = game.endTime {
                // Game has ended - calculate the start time based on total elapsed time
                totalDuration = game.totalElapsedTime
                endTime = gameEnd
                startTime = endTime.addingTimeInterval(-totalDuration)
                print("DEBUG: Game ended - Start: \(startTime), End: \(endTime), Duration: \(totalDuration)")
            } else {
                return []
            }
            
            // Ensure we have a valid duration
            guard totalDuration > 0 else {
                print("DEBUG: Invalid duration: \(totalDuration)")
                return []
            }
            
            print("DEBUG: Scoring events:")
            for event in sortedEvents {
                let elapsedTime = event.timestamp.timeIntervalSince(startTime)
                print("  Time: \(event.timestamp), Points: \(event.points), Elapsed: \(elapsedTime)")
            }
            
            // Create 20 evenly spaced intervals
            let numberOfIntervals = 20
            let intervalDuration = totalDuration / Double(numberOfIntervals)
            print("DEBUG: Total duration: \(totalDuration), Interval duration: \(intervalDuration)")
            
            // Create intervals
            for i in 0...numberOfIntervals {
                let currentTime = Double(i) * intervalDuration
                let timePoint = startTime.addingTimeInterval(currentTime)
                
                // Get active players at this time
                let activePlayers = game.selectedPlayerIDs
                let playerNames = activePlayers.compactMap { playerID in
                    gameManager.players.first(where: { $0.id == playerID })?.name
                }
                
                // Get all events up to this time point
                let eventsUpToNow = sortedEvents.filter {
                    let eventTime = $0.timestamp.timeIntervalSince(startTime)
                    // Only include events that happened in this interval
                    return eventTime > (currentTime - intervalDuration) && eventTime <= currentTime
                }
                
                var playerPointsTotal: [(name: String, points: Int)] = []
                
                // Calculate points for each player in this interval
                for event in eventsUpToNow {
                    if let playerName = gameManager.players.first(where: { $0.id == event.playerID })?.name {
                        if let existingIndex = playerPointsTotal.firstIndex(where: { $0.name == playerName }) {
                            playerPointsTotal[existingIndex].points += event.points
                        } else {
                            playerPointsTotal.append((name: playerName, points: event.points))
                        }
                    }
                }
                
                let totalPoints = playerPointsTotal.reduce(0) { $0 + $1.points }
                
                // Calculate the actual elapsed minutes at this time point
                let elapsedMinutes = currentTime / 60
                print("DEBUG: Interval \(i) - Time point: \(timePoint), Elapsed minutes: \(elapsedMinutes), Points in interval: \(totalPoints)")
                
                data.append(TimelineData(
                    timeOrQuarter: elapsedMinutes,
                    pointsInInterval: totalPoints,
                    playerPoints: playerPointsTotal,
                    activePlayerNames: playerNames,
                    isQuarterMode: false
                ))
            }
        }
        
        return data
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
                    let playerColors = generatePlayerColors()
                    
                    if selectedGameIndex != -1 && selectedStat == .points {
                        // Only show timeline if there is scoring history
                        if let game = selectedGame, !game.scoringHistory.isEmpty {
                            TimelineChartView(data: timelineData, selectedPoint: $selectedTimelinePoint)
                        }
                    }
                    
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

                if selectedGameIndex != -1,
                   let game = selectedGame,
                   !game.scoringHistory.isEmpty {
                    let combinations = calculatePlayerCombinations(game: game, players: gameManager.players)
                    if !combinations.isEmpty {
                        let maxPointsPerMinute = combinations.map { $0.pointsPerMinute }.max() ?? 1.0
                        PlayerCombinationsView(combinations: combinations, maxPointsPerMinute: maxPointsPerMinute)
                    }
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
                } else if let game = selectedGame,
                          let date = game.endTime ?? game.gameStartTime {
                    Text(formatGameDate(date))
                } else {
                    Text("All Games")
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
        // First reset selection to avoid any stale references
        defer { selectedGameIndex = -1 }
        
        // Safely get the game to delete
        guard selectedGameIndex >= 0,
              selectedGameIndex < gameManager.games.count,
              let game = selectedGame else {
            return
        }
        
        // Find the index in the games array that matches this game's ID
        if let index = gameManager.games.firstIndex(where: { $0.id == game.id }) {
            // Create IndexSet for deletion
            let indexSet = IndexSet([index])
            
            // Delete the game
            gameManager.deleteGame(at: indexSet)
        }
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
        .onAppear(){
            GameManager.shared.premiumUser = true
        }
}
