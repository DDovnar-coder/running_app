import SwiftUI

struct HistoryLoadErrorView: View {
    let showsPreviousData: Bool
    let onRetry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label {
                Text("history.loadError.title")
                    .font(.subheadline.weight(.semibold))
            } icon: {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
            }

            if showsPreviousData {
                Text("history.loadError.previousData")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Button("history.loadError.retry", action: onRetry)
                .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
