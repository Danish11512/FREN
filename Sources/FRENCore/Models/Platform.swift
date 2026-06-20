import Foundation

public enum Platform: String, CaseIterable, Codable, Sendable {
    case imessage
    case whatsapp
    case telegram
    case signal
    case discord
    case twitter
    case instagram
    case linkedin
    case other

    var displayName: String {
        switch self {
        case .imessage:  return "iMessage"
        case .whatsapp:  return "WhatsApp"
        case .telegram:  return "Telegram"
        case .signal:    return "Signal"
        case .discord:   return "Discord"
        case .twitter:   return "X / Twitter"
        case .instagram: return "Instagram"
        case .linkedin:  return "LinkedIn"
        case .other:     return "Other"
        }
    }

    var iconName: String {
        switch self {
        case .imessage:  return "message.fill"
        case .whatsapp:  return "phone.fill"
        case .telegram:  return "paperplane.fill"
        case .signal:    return "lock.fill"
        case .discord:   return "bubble.left.fill"
        case .twitter:   return "bird.fill"
        case .instagram: return "camera.fill"
        case .linkedin:  return "briefcase.fill"
        case .other:     return "ellipsis.circle.fill"
        }
    }

    func deepLinkURL(for contactId: String) -> URL? {
        switch self {
        case .whatsapp:  return URL(string: "https://wa.me/\(contactId)")
        case .telegram:  return URL(string: "tg://resolve?domain=\(contactId)")
        case .signal:    return URL(string: "signal://\(contactId)")
        case .discord:   return URL(string: "discord://users/\(contactId)")
        case .twitter:   return URL(string: "twitter://dm?recipient_id=\(contactId)")
        case .instagram: return URL(string: "instagram://user?username=\(contactId)")
        case .imessage:  return URL(string: "sms://\(contactId)")
        case .linkedin:  return URL(string: "linkedin://in/\(contactId)")
        case .other:     return nil
        }
    }
}
