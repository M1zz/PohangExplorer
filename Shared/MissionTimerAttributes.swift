//
//  MissionTimerAttributes.swift
//  PohangExplorer
//
//  Created by Claude on 12/13/25.
//

import ActivityKit
import Foundation

// MARK: - Mission Timer Attributes (Shared between App and Widget)
public struct MissionTimerAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic state that changes during the mission
        public var remainingSeconds: Int
        public var isRunning: Bool
        public var lastUpdateTime: Date

        public init(remainingSeconds: Int, isRunning: Bool, lastUpdateTime: Date) {
            self.remainingSeconds = remainingSeconds
            self.isRunning = isRunning
            self.lastUpdateTime = lastUpdateTime
        }
    }

    // Fixed properties that don't change during the mission
    public var missionName: String
    public var missionType: String
    public var totalSeconds: Int
    public var startTime: Date

    public init(missionName: String, missionType: String, totalSeconds: Int, startTime: Date) {
        self.missionName = missionName
        self.missionType = missionType
        self.totalSeconds = totalSeconds
        self.startTime = startTime
    }
}
