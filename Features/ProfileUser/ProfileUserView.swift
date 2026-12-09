import SwiftUI

struct ProfileUserView: View {
    @Environment(AppRouter.self) private var router
    @State private var viewModel: ProfileUserViewModel
    
    init(viewModel: ProfileUserViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        HStack {
            
            
            Button {
                router.pushProfile(.editData)
            } label: {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 28))
                    .foregroundStyle(.tint)
                    .frame(width: 44, height: 44)
            }
        }
        
        List {
           Text("profileuser.title")
            
         
        }
        .navigationTitle("Профиль")
    }
}
