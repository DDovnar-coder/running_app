import WidgetKit
import SwiftUI
import AppIntents

struct RunningWorkoutWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RunningAttributes.self) { context in
            VStack(alignment: .trailing, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        
                        Text("liveActivity.activeWorkout")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        WorkoutTimerText(state: context.state)
                            .font(.title)
                            .bold()
                            .foregroundStyle(.blue)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        
                        Text("liveActivity.distance \(context.state.distance, specifier: "%.2f")")
                            .font(.title2)
                            .bold()
                        
                        Text("liveActivity.pace \(context.state.pace)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    
                    
                }
                
                HStack {
                    Button(intent: TogglePauseIntent()) {
                        Image(systemName: context.state.frozenElapsed == nil ? "pause.fill" : "play.fill")
                            .font(.title2)
                            .foregroundStyle(.blue)
                            .frame(width: 44, height: 44)
                            .background(Color.blue.opacity(0.15))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    
                    Button(intent: StopWorkoutIntent()) {
                        Image(systemName: "stop.fill")
                            .font(.title2)
                            .foregroundStyle(.red)
                            .frame(width: 44, height: 44)
                            .background(Color.red.opacity(0.15))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "figure.run")
                        .font(.title)
                        .padding(.leading, 8)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    WorkoutTimerText(state: context.state)
                        .font(.title3)
                        .foregroundStyle(.blue)
                        .monospacedDigit()
                        .lineLimit(1)
                        .multilineTextAlignment(.trailing)
                        .padding(.trailing, 8)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack(alignment: .top) {
                        Text("liveActivity.distance \(context.state.distance, specifier: "%.2f")")
                            .bold()
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 8) {
                            Text("liveActivity.calories \(context.state.kcal)")
                            
                            HStack(spacing: 8) {
                                Button(intent: TogglePauseIntent()) {
                                    Image(systemName: context.state.frozenElapsed == nil ? "pause.fill" : "play.fill")
                                        .font(.title3)
                                        .frame(width: 44, height: 44)
                                        .background(Color.blue.opacity(0.2))
                                        .clipShape(Circle())
                                        .contentTransition(.identity)
                                }
                                .buttonStyle(.plain)
                                
                                Button(intent: StopWorkoutIntent()) {
                                    Image(systemName: "stop.fill")
                                        .font(.title2)
                                        .foregroundStyle(.red)
                                        .frame(width: 44, height: 44)
                                        .background(Color.red.opacity(0.15))
                                        .clipShape(Circle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        
                    }
                    .padding(.horizontal, 10)
                    
                }
                
            } compactLeading: {
                Image(systemName: "figure.run")
            } compactTrailing: {
                WorkoutTimerText(state: context.state)
                    .monospacedDigit()
                    .frame(width: 45, alignment: .trailing)
                    .foregroundStyle(.blue)
            } minimal: {
                Image(systemName: "figure.run")
            }
        }
    }
}

struct WorkoutTimerText: View {
    let state: RunningAttributes.ContentState
    
    var body: some View {
        if let frozen = state.frozenElapsed {
            Text(Duration.seconds(frozen).formatted(.time(
                pattern: frozen >= 3600
                ? .hourMinuteSecond(padHourToLength: 1)
                : .minuteSecond(padMinuteToLength: 1)
            )))
            .lineLimit(1)
            .minimumScaleFactor(0.6)
        } else {
            Text(state.timerStart, style: .timer)
        }
    }
}
