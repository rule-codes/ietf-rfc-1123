import Byte
import IETF_RFC_1123
import Testing

enum `IETF.RFC.1123.Domain Tests` {}

extension `IETF.RFC.1123.Domain Tests` {
    @Suite struct `Edge Case` {

        @Test
        func `TLD containing digits after a leading letter is rejected`() throws {
            #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidTLD("com123")) {
                _ = try IETF.RFC.`1123`.Domain("example.com123")
            }
        }

        @Test
        func `Uppercase punycode TLD is accepted`() throws {
            let domain = try IETF.RFC.`1123`.Domain("example.XN--P1AI")
            #expect(domain.tld! == "xn--p1ai")
        }

        @Test
        func `TLD containing a hyphen outside an A-label is rejected`() throws {
            #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidTLD("co-m")) {
                _ = try IETF.RFC.`1123`.Domain("example.co-m")
            }
        }

        @Test
        func `Punycode TLD is accepted`() throws {
            let domain = try IETF.RFC.`1123`.Domain("example.xn--p1ai")
            #expect(domain.tld! == "xn--p1ai")
        }

        @Test
        func `TLD starting with a digit is rejected`() throws {
            #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidTLD("123com")) {
                _ = try IETF.RFC.`1123`.Domain("example.123com")
            }
        }

        @Test
        func `Labels initializer rejects TLD containing digits after a leading letter`() throws {
            let tld = try IETF.RFC.`1123`.Domain.Label("com123")
            let sld = try IETF.RFC.`1123`.Domain.Label("example")
            #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidTLD("com123")) {
                _ = try IETF.RFC.`1123`.Domain(labels: [sld, tld])
            }
        }

        @Test
        func `Labels initializer rejects TLD starting with a digit`() throws {
            let tld = try IETF.RFC.`1123`.Domain.Label("3com")
            let sld = try IETF.RFC.`1123`.Domain.Label("example")
            #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidTLD("3com")) {
                _ = try IETF.RFC.`1123`.Domain(labels: [sld, tld])
            }
        }

        @Test
        func `Leading dot is rejected`() throws {
            #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidLabel(.empty)) {
                _ = try IETF.RFC.`1123`.Domain(".com")
            }
        }

        @Test
        func `Trailing dot marks a fully qualified name`() throws {
            let domain = try IETF.RFC.`1123`.Domain("com.")
            #expect(domain.isFullyQualified)
            #expect(domain.name == "com")
        }

        @Test
        func `Consecutive dots are rejected`() throws {
            #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidLabel(.empty)) {
                _ = try IETF.RFC.`1123`.Domain("a..b.com")
            }
        }

        @Test
        func `Empty label after www is rejected`() throws {
            #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidLabel(.empty)) {
                _ = try IETF.RFC.`1123`.Domain("www..com")
            }
        }

        @Test
        func `A byte that is no UTF-8 is reported as it was given`() throws {
            let bytes = [Byte](utf8: "ok.a") + [Byte(bitPattern: 0xFF)] + [Byte](utf8: ".com")
            let expected = IETF.RFC.`1123`.Domain.Label.Error.invalidCharacters(
                "a\u{FFFD}",
                byte: Byte(bitPattern: 0xFF),
                reason: "Only letters, digits, and hyphens allowed"
            )
            #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidLabel(expected)) {
                _ = try IETF.RFC.`1123`.Domain(ascii: bytes)
            }
            #expect(throws: expected) {
                _ = try IETF.RFC.`1123`.Domain.Label(ascii: bytes[3..<5])
            }
        }

        @Test
        func `Lone dot is rejected`() throws {
            #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidLabel(.empty)) {
                _ = try IETF.RFC.`1123`.Domain(".")
            }
        }
    }
}

extension `IETF.RFC.1123.Domain Tests` {
    @Suite struct `Fully Qualified` {

        @Test
        func `Labels are public and a trailing dot is read`() throws {
            let domain = try IETF.RFC.`1123`.Domain("example.com.")
            #expect(domain.labels.map(\.description) == ["example", "com"])
            #expect(domain.isFullyQualified)
            #expect(domain.name == "example.com")
        }

        @Test
        func `A name without a trailing dot is not fully qualified`() throws {
            let domain = try IETF.RFC.`1123`.Domain("example.com")
            #expect(!domain.isFullyQualified)
            #expect(domain == (try IETF.RFC.`1123`.Domain("example.com.")))
        }

        @Test
        func `A double trailing dot is rejected`() throws {
            #expect(throws: IETF.RFC.`1123`.Domain.Error.self) {
                _ = try IETF.RFC.`1123`.Domain("example.com..")
            }
        }
    }
}
