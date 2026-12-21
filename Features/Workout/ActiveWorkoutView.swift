import SwiftUI

struct ActiveWorkoutView: View {
    @State private var viewModel: ActiveWorkoutViewModel
    @State private var showDiscardConfirmation = false
    @Environment(AppRouter.self) private var router
    @Environment(\.scenePhase) private var scenePhase
    
    init(viewModel: ActiveWorkoutViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        Group {
            if let error = viewModel.sessionError {
                sessionErrorView(error)
            } else if viewModel.session?.pendingSave != nil {
                pendingSaveView
            } else {
                workoutContent
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .padding(25)
        .onAppear { viewModel.startOrRestore() }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                viewModel.refresh()
            }
        }
        .confirmationDialog(
            "activeWorkout.sessionError.discard.title",
            isPresented: $showDiscardConfirmation,
            titleVisibility: .visible
        ) {
            Button("activeWorkout.sessionError.discard", role: .destructive) {
                if viewModel.discardUnreadableSession() {
                    router.popHome()
                }
            }
            Button("run.delete.cancel", role: .cancel) {}
        } message: {
            Text("activeWorkout.sessionError.discard.message")
        }
    }

    private var pendingSaveView: some View {
        ContentUnavailableView {
            Label("activeWorkout.pendingSave.title", systemImage: "exclamationmark.triangle")
        } description: {
            if viewModel.saveError != nil {
                Text("activeWorkout.pendingSave.error")
            } else {
                Text("activeWorkout.pendingSave.message")
            }
        } actions: {
            Button("activeWorkout.sessionError.retry") {
                finishWorkout()
            }
            .buttonStyle(.borderedProminent)

            Button("activeWorkout.sessionError.back") {
                router.popHome()
            }
        }
    }

    private func finishWorkout() {
        guard let id = viewModel.finish() else { return }
        router.popHome()
        router.pushHome(.summary(id: id))
    }
    
    private func sessionErrorView(_ error: WorkoutSessionStoreError) -> some View {
        ContentUnavailableView {
            Label("activeWorkout.sessionError.title", systemImage: "exclamationmark.triangle")
        } description: {
            Text(error.localizedDescription)
        } actions: {
            Button("activeWorkout.sessionError.retry") {
                viewModel.retrySession()
            }
            .buttonStyle(.borderedProminent)
            
            if error.isLoadFailure {
                Button("activeWorkout.sessionError.discard", role: .destructive) {
                    showDiscardConfirmation = true
                }
            }
            
            Button("activeWorkout.sessionError.back") {
                router.popHome()
            }
        }
    }
    
    private var workoutContent: some View {
        VStack {
            Spacer()
            VStack {
                Text(viewModel.elapsedText)
                    .font(.system(size: 80, weight: .bold, design: .monospaced))
                Text("activeWorkout.elapsedTime")
                    .font(.callout)
                    .foregroundStyle(.gray)
            }
            
            HStack(spacing: 0) {
                MetricStat(value: "-", unit: "-", label: "activeWorkout.distance")
                Divider().frame(height: 34)
                MetricStat(value: "-", unit: "-", label: "activeWorkout.pace")
            }
            .padding(.top, 40)
            
            Spacer()
            
            HStack(spacing: 24) {
                Button(action: { viewModel.togglePause() }) {
                    Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 64, height: 64)
                        .background(Circle().fill(.orange))
                }
                HoldToStopButton(onComplete: {
                    finishWorkout()
                })
            }
            
            Spacer()
        }
    }
}


