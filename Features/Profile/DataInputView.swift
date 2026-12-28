import SwiftUI

enum Field {
    case weight, height, age
}

enum DataInputMode {
    case onboarding
    case edit
}

struct DataInputView: View {
    @State private var viewModel: DataInputViewModel
    @FocusState private var focusedField: Field?
    @Environment(AppRouter.self) var router
    @Environment(AppFlow.self) private var flow
    
    init(viewModel: DataInputViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        VStack {
            ScrollView {
                VStack(alignment: .leading) {
                    Text("datainput.description")
                        .font(.body)
                        .foregroundColor(.secondary)
                    
                    Button {
                        Task {
                            await viewModel.importFromHealth()
                            focusedField = viewModel.firstEmptyField
                        }
                    } label: {
                        HStack(spacing: 6) {
                            if viewModel.isLoadingHealthData {
                                ProgressView()
                            } else {
                                Image(systemName: "heart.text.square")
                            }
                            Text("datainput.health.button")
                        }
                        .font(.subheadline.weight(.medium))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .disabled(viewModel.isLoadingHealthData)
                    .padding(.top, 4)
                    
                    if let error = viewModel.healthDataError {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                    
                    VStack(alignment: .leading, spacing: 20) {
                        InputCard(title: "datainput.age.title", placeholder: "18", isFocused: $focusedField, field: .age, name: $viewModel.age, errorMessage: viewModel.didAttemptSave ? viewModel.ageError : nil)
                        InputCard(title: "datainput.height.title", placeholder: "175", isFocused: $focusedField, field: .height, name: $viewModel.height, errorMessage: viewModel.didAttemptSave ? viewModel.heightError : nil)
                        InputCard(title: "datainput.weight.title", placeholder: "65", isFocused: $focusedField, field: .weight, name: $viewModel.weight, errorMessage: viewModel.didAttemptSave ? viewModel.weightError : nil)
                        GenderInputCard(gender: $viewModel.gender)
                    }.padding(.top, 30)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle("datainput.title")
            
            Button {
                if viewModel.save() {
                    switch viewModel.mode {
                    case .onboarding: flow.completeProfile()
                    case .edit: router.popProfile()
                    }
                }
            } label: {
                Text("datainput.continue.save").frame(maxWidth: .infinity)
            }
            .disabled(!viewModel.isFormValid)
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            .controlSize(.large)
        }
        .navigationBarBackButtonHidden(true)
        .task {
            focusedField = viewModel.firstEmptyField
        }
    }
}
