import SwiftUI

struct ProfileUserView: View {
    @Environment(AppRouter.self) private var router
    
    var body: some View {
        List {
            Button("Редактировать данные профиля") {
                router.pushProfile(.editData)
            }
        }
        .navigationTitle("Профиль")
    }
}
