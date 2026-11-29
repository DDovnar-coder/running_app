import SwiftUI

enum ChipStyle {
    case selected    // Зеленый (для экрана выбора)
    case unselected  // Белый с серой рамкой (для экрана выбора)
    case archival    // Нейтральный серый (для экрана деталей/архива)
}

struct ChipLabel: View {
    let title: LocalizedStringKey
    let style: ChipStyle
    
    var body: some View {
        Text(title)
            .font(.system(.body, design: .rounded))
            .fontWeight(.medium)
            .foregroundStyle(textColor)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Capsule().fill(backgroundColor))
            .overlay{
                if let strokeColor = borderColor {
                    Capsule().stroke(strokeColor, lineWidth: 1)
                }
            }
    }
    
    private var textColor: Color {
        switch style {
        case .selected:   return Color.chipSelectedText
        case .unselected: return Color.chipUnselectedText
        case .archival:   return Color.chipArchivalText
        }
    }
    
    private var backgroundColor: Color {
        switch style {
        case .selected:   return Color.chipSelectedBackground
        case .unselected: return Color.cardBackground
        case .archival:   return Color.chipArchivalBackground
        }
    }
    
    private var borderColor: Color? {
        switch style {
        case .selected:   return Color.chipSelectedBorder
        case .unselected: return Color.chipUnselectedBorder
        case .archival:   return nil
        }
    }
}
