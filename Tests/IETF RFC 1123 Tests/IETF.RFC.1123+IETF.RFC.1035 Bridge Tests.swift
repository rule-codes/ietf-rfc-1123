import Byte
import IETF_RFC_1035
import IETF_RFC_1123
import Testing

enum `IETF.RFC.1123+IETF.RFC.1035 Bridge Tests` {}

extension `IETF.RFC.1123+IETF.RFC.1035 Bridge Tests` {
    @Suite
    struct `RFC 1035 Bridge` {

        @Test
        func `Octet-form underscore label fails RFC 1123 conversion`() throws {
            let domain = try IETF.RFC.`1035`.Domain(labels: [
                try .init(octets: [Byte](utf8: "_dmarc")),
                try .init("example"),
                try .init("com"),
            ])
            #expect(domain.name == "_dmarc.example.com")

            #expect(throws: IETF.RFC.`1123`.Domain.Error.self) {
                try IETF.RFC.`1123`.Domain(domain)
            }
        }

        @Test
        func `Presentation-valid octet-form domain converts`() throws {
            let domain = try IETF.RFC.`1035`.Domain(labels: [
                try .init(octets: [Byte](utf8: "example")),
                try .init(octets: [Byte](utf8: "com")),
            ])

            let converted = try IETF.RFC.`1123`.Domain(domain)
            #expect(converted.name == "example.com")
        }
    }
}
