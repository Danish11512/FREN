import Testing
import Foundation
@testable import FRENCore

struct DeepLinkRouterTests {

    @Test func whatsappURL() {
        let url = DeepLinkRouter.url(for: .whatsapp, contactId: "15551234567")
        #expect(url?.absoluteString == "https://wa.me/15551234567")
    }

    @Test func telegramURL() {
        let url = DeepLinkRouter.url(for: .telegram, contactId: "john_doe")
        #expect(url?.absoluteString == "tg://resolve?domain=john_doe")
    }

    @Test func signalURL() {
        let url = DeepLinkRouter.url(for: .signal, contactId: "15551234567")
        #expect(url?.absoluteString == "signal://15551234567")
    }

    @Test func imessageURL() {
        let url = DeepLinkRouter.url(for: .imessage, contactId: "15551234567")
        #expect(url?.absoluteString == "sms://15551234567")
    }

    @Test func instagramURL() {
        let url = DeepLinkRouter.url(for: .instagram, contactId: "johndoe")
        #expect(url?.absoluteString == "instagram://user?username=johndoe")
    }

    @Test func discordURL() {
        let url = DeepLinkRouter.url(for: .discord, contactId: "123456789")
        #expect(url?.absoluteString == "discord://users/123456789")
    }

    @Test func twitterURL() {
        let url = DeepLinkRouter.url(for: .twitter, contactId: "987654321")
        #expect(url?.absoluteString == "twitter://dm?recipient_id=987654321")
    }

    @Test func linkedinURL() {
        let url = DeepLinkRouter.url(for: .linkedin, contactId: "johndoe")
        #expect(url?.absoluteString == "linkedin://in/johndoe")
    }

    @Test func otherReturnsNil() {
        let url = DeepLinkRouter.url(for: .other, contactId: "anything")
        #expect(url == nil)
    }

    @Test func specialCharactersArePercentEncoded() {
        let url = DeepLinkRouter.url(for: .whatsapp, contactId: "+1 (555) 123-4567")
        #expect(url?.absoluteString == "https://wa.me/+1 (555) 123-4567")
    }
}
