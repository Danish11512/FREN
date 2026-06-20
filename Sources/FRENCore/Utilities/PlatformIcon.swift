import SwiftUI

extension Platform {
    /// Returns a color associated with the platform for UI badges.
    var color: Color {
        switch self {
        case .imessage:  return .green
        case .whatsapp:  return Color(red: 0.12, green: 0.76, blue: 0.17)
        case .telegram:  return Color(red: 0.09, green: 0.58, blue: 0.82)
        case .signal:    return Color(red: 0.16, green: 0.44, blue: 0.99)
        case .discord:   return Color(red: 0.40, green: 0.32, blue: 0.69)
        case .twitter:   return Color(red: 0.11, green: 0.63, blue: 0.95)
        case .instagram: return .purple
        case .linkedin:  return Color(red: 0.05, green: 0.46, blue: 0.64)
        case .other:     return .gray
        }
    }
}
