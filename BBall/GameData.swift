struct GameData: Identifiable, Codable {
    let id: UUID
    var playerIDs: [UUID]
    var selectedPlayerIDs: [UUID]
    var gameStartTime: Date?
    var endTime: Date?
    var totalElapsedTime: TimeInterval
    var isPaused: Bool
    var playtimes: [UUID: TimeInterval]
    var playerEntryTimes: [UUID: Date]
    var playerPoints: [UUID: Int]
    var scoringHistory: [ScoringEvent]
    var quarterParticipation: [UUID: Set<Int>]
    var currentQuarter: Int
    let trackingMode: TrackingMode
    
    init(from playerIDs: [UUID], trackingMode: TrackingMode) {
        self.id = UUID()
        self.playerIDs = playerIDs
        self.selectedPlayerIDs = []
        self.gameStartTime = nil
        self.endTime = nil
        self.totalElapsedTime = 0
        self.isPaused = true
        self.playtimes = [:]
        self.playerEntryTimes = [:]
        self.playerPoints = [:]
        self.scoringHistory = []
        self.quarterParticipation = [:]
        self.currentQuarter = 1
        self.trackingMode = trackingMode
    }
} 