//
//  widgetLiveActivity.swift
//  widget
//
//  Created by hyunho lee on 12/13/25.
//

import ActivityKit
import WidgetKit
import SwiftUI

// MARK: - Mission Timer Attributes
struct MissionTimerAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var remainingSeconds: Int
        var isRunning: Bool
        var lastUpdateTime: Date
    }

    var missionName: String
    var missionType: String
    var totalSeconds: Int
    var startTime: Date
}

// MARK: - Live Activity Widget
struct widgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MissionTimerAttributes.self) { context in
            // Lock screen/banner UI
            MissionTimerLockScreenView(context: context)
                .activityBackgroundTint(Color.black.opacity(0.8))
                .activitySystemActionForegroundColor(Color.orange)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI - shown when user long-presses the Dynamic Island
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 4) {
                        Image(systemName: "target")
                            .font(.title2)
                            .foregroundStyle(.orange)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("미션")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(context.attributes.missionType)
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("남은 시간")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text(formatTime(context.state.remainingSeconds))
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(getTimeColor(context.state.remainingSeconds, total: context.attributes.totalSeconds))
                            .monospacedDigit()
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 8) {
                        // Progress bar
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.white.opacity(0.2))

                                RoundedRectangle(cornerRadius: 4)
                                    .fill(
                                        LinearGradient(
                                            colors: [.orange, .red],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: geometry.size.width * CGFloat(context.state.remainingSeconds) / CGFloat(context.attributes.totalSeconds))
                            }
                        }
                        .frame(height: 6)

                        // Mission name
                        Text(context.attributes.missionName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            } compactLeading: {
                Image(systemName: "target")
                    .foregroundStyle(.orange)
            } compactTrailing: {
                HStack(spacing: 2) {
                    if context.state.isRunning {
                        Image(systemName: "timer")
                            .font(.caption2)
                    }
                    Text(formatTimeCompact(context.state.remainingSeconds))
                        .font(.caption)
                        .fontWeight(.semibold)
                        .monospacedDigit()
                        .foregroundStyle(getTimeColor(context.state.remainingSeconds, total: context.attributes.totalSeconds))
                }
            } minimal: {
                Image(systemName: "timer")
                    .foregroundStyle(.orange)
            }
            .keylineTint(Color.orange)
        }
    }

    // MARK: - Helper Functions
    private func formatTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let secs = seconds % 60
        return String(format: "%d:%02d", minutes, secs)
    }

    private func formatTimeCompact(_ seconds: Int) -> String {
        let minutes = seconds / 60
        return "\(minutes)m"
    }

    private func getTimeColor(_ remaining: Int, total: Int) -> Color {
        let ratio = Double(remaining) / Double(total)
        if ratio > 0.5 {
            return .green
        } else if ratio > 0.25 {
            return .orange
        } else {
            return .red
        }
    }
}

// MARK: - Lock Screen View
struct MissionTimerLockScreenView: View {
    let context: ActivityViewContext<MissionTimerAttributes>

    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.2))
                    .frame(width: 50, height: 50)

                Image(systemName: "target")
                    .font(.title2)
                    .foregroundStyle(.orange)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(context.attributes.missionType)
                    .font(.headline)
                    .foregroundStyle(.white)

                Text(context.attributes.missionName)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.white.opacity(0.2))

                        RoundedRectangle(cornerRadius: 2)
                            .fill(
                                LinearGradient(
                                    colors: [.orange, .red],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * CGFloat(context.state.remainingSeconds) / CGFloat(context.attributes.totalSeconds))
                    }
                }
                .frame(height: 4)
            }

            Spacer()

            // Timer display
            VStack(spacing: 2) {
                Text("남은 시간")
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                Text(formatTime(context.state.remainingSeconds))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(getTimeColor(context.state.remainingSeconds, total: context.attributes.totalSeconds))
                    .monospacedDigit()
            }
        }
        .padding(16)
    }

    private func formatTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let secs = seconds % 60
        return String(format: "%d:%02d", minutes, secs)
    }

    private func getTimeColor(_ remaining: Int, total: Int) -> Color {
        let ratio = Double(remaining) / Double(total)
        if ratio > 0.5 {
            return .green
        } else if ratio > 0.25 {
            return .orange
        } else {
            return .red
        }
    }
}

// MARK: - Previews
extension MissionTimerAttributes {
    fileprivate static var preview: MissionTimerAttributes {
        MissionTimerAttributes(
            missionName: "포항역 도착 확인",
            missionType: "사진 촬영",
            totalSeconds: 300,
            startTime: Date()
        )
    }
}

extension MissionTimerAttributes.ContentState {
    fileprivate static var running: MissionTimerAttributes.ContentState {
        MissionTimerAttributes.ContentState(
            remainingSeconds: 240,
            isRunning: true,
            lastUpdateTime: Date()
        )
     }

     fileprivate static var almostDone: MissionTimerAttributes.ContentState {
         MissionTimerAttributes.ContentState(
            remainingSeconds: 30,
            isRunning: true,
            lastUpdateTime: Date()
         )
     }
}

#Preview("Notification", as: .content, using: MissionTimerAttributes.preview) {
   widgetLiveActivity()
} contentStates: {
    MissionTimerAttributes.ContentState.running
    MissionTimerAttributes.ContentState.almostDone
}
