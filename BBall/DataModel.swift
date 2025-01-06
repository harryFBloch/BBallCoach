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

    init(from playerIDs: [UUID], trackingMode: TrackingMode) {
        self.id = UUID()
        self.playerIDs = playerIDs
        self.selectedPlayerIDs = []
        self.gameStartTime = nil
        self.totalElapsedTime = 0
        self.playtimes = [:]
        self.playerEntryTimes = [:]
        self.quarterParticipation = Dictionary(uniqueKeysWithValues: playerIDs.map { ($0, Set<Int>()) })
        self.trackingMode = trackingMode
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
               lhs.trackingMode == rhs.trackingMode
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct Player: Identifiable, Codable, Equatable {
    let id: UUID // Make id non-optional for decoding
    var name: String
    var playTime: TimeInterval = 0 // Track playtime in seconds
    var entryTime: Date? // Track when the player entered the game

    // Custom initializer to set id
    init(name: String) {
        self.id = UUID()
        self.name = name
    }

    static func == (lhs: Player, rhs: Player) -> Bool {
        return lhs.id == rhs.id &&
               lhs.name == rhs.name &&
               lhs.playTime == rhs.playTime &&
               lhs.entryTime == rhs.entryTime
    }
}

struct Settings: Codable {
    var targetPlaytime: TimeInterval
    var trackingMode: TrackingMode
    var targetQuartersPerPlayer: Int
    var quarterLengthMinutes: Int

    init() {
        targetPlaytime = 120
        trackingMode = .time
        targetQuartersPerPlayer = 2
        quarterLengthMinutes = 8
        print("DEBUG: Settings initialized with target \(targetQuartersPerPlayer) quarters per player")
    }
}
