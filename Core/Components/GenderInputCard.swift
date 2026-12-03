import SwiftUI

struct GenderInputCard: View {
    @Binding var gender: BiologicalSex?
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("datainput.gender.title")
            Picker("", selection: $gender) {
                ForEach(BiologicalSex.selectableCases) { sex in
                    Text(sex.localizedTitle)
                        .tag(Optional(sex))
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(15)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 2)
    }
}
