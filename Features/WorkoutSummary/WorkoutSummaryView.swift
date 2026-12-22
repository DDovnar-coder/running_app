import Foundation
import SwiftUI

struct WorkoutSummaryView: View {
    @Environment(AppRouter.self) private var router
    
    @State private var viewModel: WorkoutSummaryViewModel
    
    @State private var showDeleteConfirmation = false
    @FocusState private var isNoteFocused: Bool
    
    init(viewModel: WorkoutSummaryViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 35) {
            HStack(spacing: 15) {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(.secondary)
                VStack(alignment: .leading) {
                    Text("Name")
                        .font(.headline)
                    
                    if let period = viewModel.periodText {
                        Text(period)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { isNoteFocused = false }
            
            ScrollView {
                VStack(alignment: .leading, spacing: 25) {
                    if let run = viewModel.run {
                        WorkoutStatsCard(duration: run.duration, calories: run.calories)
                    }
                    
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            HStack(spacing: 6) {
                                Text("😐")
                                Text("workoutSummaryView.comfort.easy")
                            }
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            
                            Spacer()
                            
                            HStack(spacing: 6) {
                                Text("workoutSummaryView.comfort.hard")
                                Text("🥵")
                            }
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        }
                        
                        ComfortSlider(currentStep: $viewModel.draft.currentStep, hasRated: $viewModel.draft.hasRated)
                        
                        Text("workoutSummaryView.user-feedback")
                            .font(.body)
                        
                        FlowLayout(spacing: 8) {
                            ForEach(RunChip.allCases) { chip in
                                ChipView(
                                    title: chip.title,
                                    isSelected: viewModel.draft.isSelected(chip),
                                    action: { viewModel.draft.toggle(chip) }
                                )
                            }
                        }
                        
                        NoteField(ownThought: $viewModel.draft.ownThought, isNoteFocused: $isNoteFocused)
                        
                        Button(action: {
                            router.popHome()
                        }) {
                            Text("workoutSummaryView.save.workout")
                                .frame(maxWidth: .infinity)
                        }
                        .tint(Color.success)
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        
                        HStack {
                            Spacer()
                            
                            if !isNoteFocused {
                                Button(action: { showDeleteConfirmation = true }) {
                                    HStack(spacing: 8) {
                                        Text("workoutSummaryView.delete.button")
                                            .fontWeight(.semibold)
                                        Image(systemName: "trash.fill")
                                            .font(.title3)
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                                .foregroundStyle(.red)
                                .confirmationDialog(
                                    "workoutSummaryView.delete.confirm.title",
                                    isPresented: $showDeleteConfirmation,
                                    titleVisibility: .visible
                                ) {
                                    Button("workoutSummaryView.delete.confirmation.button", role: .destructive) {
                                        if viewModel.deleteRun() { router.popHome() }
                                    }
                                    Button("workoutSummaryView.cancel.button", role: .cancel) { }
                                } message: {
                                    Text("workoutSummaryView.delete.confirm.message")
                                }
                            }
                            Spacer()
                        }
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture { isNoteFocused = false }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .padding()
        .background(Color.appBackground)
        .toolbar(.hidden, for: .navigationBar)
        .onDisappear { viewModel.saveRating() }
        .task { viewModel.load() }
        .alert(
            "run.delete.error.title",
            isPresented: Binding(
                get: { viewModel.deleteError != nil },
                set: { if !$0 { viewModel.dismissDeleteError() } }
            )
        ) {
            Button("common.ok", role: .cancel) {}
        } message: {
            Text("run.delete.error.message")
        }
    }
}

