import SwiftUI

enum ExpenseCategory: String, CaseIterable, Identifiable, Codable {
    case alimentation
    case transport
    case logement
    case loisirs
    case shopping
    case sante
    case factures
    case autre

    var id: String { rawValue }

    var name: String {
        switch self {
        case .alimentation: return "Alimentation"
        case .transport: return "Transport"
        case .logement: return "Logement"
        case .loisirs: return "Loisirs"
        case .shopping: return "Shopping"
        case .sante: return "Santé"
        case .factures: return "Factures"
        case .autre: return "Autre"
        }
    }

    var symbol: String {
        switch self {
        case .alimentation: return "fork.knife"
        case .transport: return "car.fill"
        case .logement: return "house.fill"
        case .loisirs: return "gamecontroller.fill"
        case .shopping: return "bag.fill"
        case .sante: return "cross.case.fill"
        case .factures: return "doc.text.fill"
        case .autre: return "ellipsis.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .alimentation: return Color(red: 0.18, green: 0.68, blue: 0.42)
        case .transport: return Color(red: 0.20, green: 0.47, blue: 0.96)
        case .logement: return Color(red: 0.95, green: 0.60, blue: 0.29)
        case .loisirs: return Color(red: 0.56, green: 0.36, blue: 0.90)
        case .shopping: return Color(red: 0.88, green: 0.34, blue: 0.54)
        case .sante: return Color(red: 0.90, green: 0.28, blue: 0.30)
        case .factures: return Color(red: 0.31, green: 0.36, blue: 0.84)
        case .autre: return Color(red: 0.56, green: 0.56, blue: 0.58)
        }
    }
}
