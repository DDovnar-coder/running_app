import SwiftUI

struct MainView: View {
    @State private var viewModel: MainViewModel
    @State private var showCountdown = false
    @State private var isGoalSheetPresented = false
    @Environment(AppRouter.self) private var router
    @Environment(AppSettings.self) private var settings
    
    init(viewModel: MainViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            if viewModel.loadError == nil || !viewModel.isEmpty {
                StatsSummaryCard(
                    count: viewModel.runs.count,
                    totalDuration: viewModel.totalDuration
                )

                WeeklyStatsCardView(
                    totalRunsCount: viewModel.weeklyRunsCount,
                    totalDistanceString: viewModel.weeklyTotalDistanceString,
                    chartData: viewModel.chartData
                )
            }

            if settings.weeklyRunGoal == 0 {
                Button {
                    isGoalSheetPresented = true
                } label: {
                    Label("mainview.goal.prompt", systemImage: "target")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
            
            Button(action: { showCountdown = true }) {
                HStack(spacing: 5) {
                    Image(systemName: "figure.run")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundStyle(.white)
                    Text("MainView.workout")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.extraLarge)
            .fullScreenCover(isPresented: $showCountdown) {
                CountdownView(onFinished: {
                    showCountdown = false
                    router.pushHome(.workout)
                })
            }
            
            if viewModel.loadError != nil {
                HistoryLoadErrorView(showsPreviousData: !viewModel.isEmpty) {
                    viewModel.loadRuns()
                }
                .padding()
                .background(Color.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }

            if viewModel.isEmpty && viewModel.loadError == nil {
                Spacer()
                Text("mainview.noHistory")
                    .font(.body)
                    .frame(maxWidth: .infinity)
                Spacer()
            } else if !viewModel.isEmpty {
                VStack(alignment: .leading) {
                    Text("MainView.history")
                        .font(.headline)
                        .padding(.top, 15)
                        .padding(.bottom, 5)
                    List {
                        Section {
                            ForEach(viewModel.runs) { run in
                                VStack {
                                    RecentRunsView(
                                        dateTrainingRun: viewModel.dateText(for: run),
                                        timeTrainingRun: viewModel.durationText(for: run),
                                        action: { router.pushHome(.runDetail(id: run.id)) }
                                    )
                                    Divider()
                                }
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets())
                                .padding(.horizontal, 15)
                            }
                            .onDelete { viewModel.requestDelete(at: $0) }
                        }
                    }
                    .cornerRadius(12)
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)  
                    .confirmationDialog(
                        "mainview.delete.title",
                        isPresented: Binding(
                            get: { viewModel.runToDelete != nil },
                            set: { if !$0 { viewModel.runToDelete = nil } }
                        ),
                        titleVisibility: .visible,
                        presenting: viewModel.runToDelete
                    ) { run in
                        Button("run.delete.confirm", role: .destructive) {
                            viewModel.confirmDelete(run)
                        }
                        Button("run.delete.cancel", role: .cancel) { }
                    }
                    
                }
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(.horizontal, 20)
        .background(Color.appBackground)
        .onAppear { viewModel.loadRuns() }
        .navigationTitle("mainview.main-title")
        .sheet(isPresented: $isGoalSheetPresented) {
            ProfileWeeklyGoalSheet()
                .presentationDetents([.height(260)])
        }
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

