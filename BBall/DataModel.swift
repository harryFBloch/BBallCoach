//
//  DataModel.swift
//  BBall
//
//  Created by harry bloch on 8/29/24.
//

import Foundation

struct GameData: Identifiable, Codable {
    let id: UUID
    var playerIDs: [UUID]
    var selectedPlayerIDs: [UUID]
    var gameStartTime: Date?
    var totalElapsedTime: TimeInterval
    var playtimes: [UUID: TimeInterval]
    var playerEntryTimes: [UUID: Date]
    var isPaused: Bool = false
    var endTime: Date?
    var playerPlayTimes: [UUID: TimeInterval] = [:]  // Tracks accumulated playtime for each player


    init(from playerIDs: [UUID]) {
        self.id = UUID()
        self.playerIDs = playerIDs
        self.selectedPlayerIDs = []
        self.gameStartTime = nil
        self.totalElapsedTime = 0
        self.playtimes = [:]
        self.playerEntryTimes = [:]
    }
}

struct Player: Identifiable, Codable {
    let id: UUID // Make id non-optional for decoding
    var name: String
    var playTime: TimeInterval = 0 // Track playtime in seconds
    var entryTime: Date? // Track when the player entered the game

    // Custom initializer to set id
    init(name: String) {
        self.id = UUID()
        self.name = name
    }
}

struct Settings: Codable {
    var targetPlaytime: TimeInterval

    init(){
        targetPlaytime = 120
    }
}
