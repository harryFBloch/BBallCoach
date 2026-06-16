//
//  DataModel.swift
//  BBall
//
//  Created by harry bloch on 8/29/24.
//

import Foundation

enum TrackingMode: String, Codable {
    case time
    case quarters
}

struct ScoringEvent: Codable, Equatable {
    let playerID: UUID
    let points: Int
    let timestamp: Date
    let quarter: Int?  // For quarter-based games
}

struct GameData: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var playerIDs: [UUID]
    var selectedPlayerIDs: [UUID]
    var gameStartTime: Date?
    var totalElapsedTime: TimeInterval
    var playtimes: [UUID: TimeInterval]
    var playerEntryTimes: [UUID: Date]
    var isPaused: Bool = false
    var endTime: Date?
    var playerPlayTimes: [UUID: TimeInterval] = [:]
    var quarterParticipation: [UUID: Set<Int>] = [:]
    var trackingMode: TrackingMode
    var playerPoints: [UUID: Int] = [:]
    var scoringHistory: [ScoringEvent] = []
    var currentQuarter: Int = 1  // Added property with default value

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
        self.trackingMode = trackingMode
        self.currentQuarter = 1
    }

    static func == (lhs: GameData, rhs: GameData) -> Bool {
        return lhs.id == rhs.id &&
               lhs.playerIDs == rhs.playerIDs &&
               lhs.selectedPlayerIDs == rhs.selectedPlayerIDs &&
               lhs.gameStartTime == rhs.gameStartTime &&
               lhs.totalElapsedTime == rhs.totalElapsedTime &&
               lhs.playtimes == rhs.playtimes &&
               lhs.playerEntryTimes == rhs.playerEntryTimes &&
               lhs.isPaused == rhs.isPaused &&
               lhs.endTime == rhs.endTime &&
               lhs.playerPlayTimes == rhs.playerPlayTimes &&
               lhs.quarterParticipation == rhs.quarterParticipation &&
               lhs.trackingMode == rhs.trackingMode &&
               lhs.playerPoints == rhs.playerPoints &&
               lhs.scoringHistory == rhs.scoringHistory &&
               lhs.currentQuarter == rhs.currentQuarter
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct Player: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var playTime: TimeInterval = 0
    var entryTime: Date?
    var totalPoints: Int = 0

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.totalPoints = 0
    }

    static func == (lhs: Player, rhs: Player) -> Bool {
        return lhs.id == rhs.id &&
               lhs.name == rhs.name &&
               lhs.playTime == rhs.playTime &&
               lhs.entryTime == rhs.entryTime &&
               lhs.totalPoints == rhs.totalPoints
    }
}

struct Settings: Codable {
    var targetPlaytime: TimeInterval
    var trackingMode: TrackingMode
    var targetQuartersPerPlayer: Int
    var quarterLengthMinutes: Int
    var lowTimeColor: String  // Hex color for play time < target/2 or quarters < target/2
    var mediumTimeColor: String  // Hex color for play time >= target/2 but < target or quarters >= target/2 but < target
    var highTimeColor: String  // Hex color for play time >= target or quarters >= target

    init() {
        targetPlaytime = 120
        trackingMode = .time
        targetQuartersPerPlayer = 2
        quarterLengthMinutes = 8
        lowTimeColor = "#00FF00"  // Green
        mediumTimeColor = "#FFFF00"  // Yellow
        highTimeColor = "#FF0000"  // Red
        print("DEBUG: Settings initialized with target \(targetQuartersPerPlayer) quarters per player")
    }
}
