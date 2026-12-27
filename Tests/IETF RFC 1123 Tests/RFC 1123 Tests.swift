import Byte
import IETF_RFC_1123
import Testing

extension IETF.RFC.`1123`.Domain {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

extension IETF.RFC.`1123`.Domain.Test.Unit {

    @Test
    func `a domain is built from its text form`() throws {
        let domain = try IETF.RFC.`1123`.Domain("host.example.com")

        #expect(domain.name == "host.example.com")
    }

    @Test
    func `a digit-led label is accepted`() throws {
        let domain = try IETF.RFC.`1123`.Domain("123.example.com")

        #expect(domain.name == "123.example.com")
    }

    @Test
    func `mixed alphanumeric labels are accepted`() throws {
        let domain = try IETF.RFC.`1123`.Domain("host123.example456.com")

        #expect(domain.name == "host123.example456.com")
    }

    @Test
    func `an empty domain is rejected`() throws {
        #expect(throws: IETF.RFC.`1123`.Domain.Error.empty) {
            _ = try IETF.RFC.`1123`.Domain("")
        }
    }

    @Test
    func `a digit-led top-level domain is rejected`() throws {
        #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidTLD("123com")) {
            _ = try IETF.RFC.`1123`.Domain("example.123com")
        }
    }

    @Test
    func `a top-level domain ending in a digit is rejected`() throws {
        #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidTLD("com123")) {
            _ = try IETF.RFC.`1123`.Domain("example.com123")
        }
    }

    @Test
    func `a label with a special character is rejected`() throws {
        #expect(throws: IETF.RFC.`1123`.Domain.Error.self) {
            _ = try IETF.RFC.`1123`.Domain("host@name.com")
        }
    }

    @Test
    func `a domain exposes its top-level and second-level labels`() throws {
        let domain = try IETF.RFC.`1123`.Domain("example.com")

        #expect(domain.tld! == "com")
        #expect(domain.sld! == "example")
    }

    @Test
    func `a child domain is a subdomain of its parent`() throws {
        let parent = try IETF.RFC.`1123`.Domain("example.com")
        let child = try IETF.RFC.`1123`.Domain("host.example.com")

        #expect(child.isSubdomain(of: parent))
    }

    @Test
    func `a subdomain is added in front of the domain`() throws {
        let domain = try IETF.RFC.`1123`.Domain("example.com")

        let subdomain = try domain.addingSubdomain("host")

        #expect(subdomain.name == "host.example.com")
    }

    @Test
    func `a domain walks up to its parent and root`() throws {
        let domain = try IETF.RFC.`1123`.Domain("api.v1.example.com")

        #expect(domain.parent()?.name == "v1.example.com")
        #expect(domain.root()?.name == "example.com")
    }

    @Test
    func `a domain is built from root components`() throws {
        let domain = try IETF.RFC.`1123`.Domain.root("example", "com")

        #expect(domain.name == "example.com")
    }

    @Test
    func `a domain is built from reversed subdomain components`() throws {
        let domain = try IETF.RFC.`1123`.Domain.subdomain("com", "example", "host")

        #expect(domain.name == "host.example.com")
    }
}

extension IETF.RFC.`1123`.Domain.Test.Unit {

    @Test
    func `domains and labels that differ only in case are one member of a set`() throws {
        let domains: Set = [
            try IETF.RFC.`1123`.Domain("Example.COM"),
            try IETF.RFC.`1123`.Domain("example.com"),
        ]
        let labels: Set = [
            try IETF.RFC.`1123`.Domain.Label("Example"),
            try IETF.RFC.`1123`.Domain.Label("EXAMPLE"),
        ]

        #expect(domains.count == 1)
        #expect(labels.count == 1)
    }

    @Test
    func `a label outside ASCII is refused at its first such byte`() {
        #expect(
            throws: IETF.RFC.`1123`.Domain.Label.Error.invalidCharacters(
                "caf\u{E9}",
                byte: Byte(bitPattern: 0xC3),
                reason: "Only letters, digits, and hyphens allowed"
            )
        ) {
            _ = try IETF.RFC.`1123`.Domain.Label("caf\u{E9}")
        }
    }
}

extension IETF.RFC.`1123`.Domain.Test.Unit {

    @Test
    func `only a longer domain that ends in the parent's labels is its subdomain`() throws {
        let parent = try IETF.RFC.`1123`.Domain("example.com")

        #expect(!parent.isSubdomain(of: parent))
        #expect(!(try IETF.RFC.`1123`.Domain("com")).isSubdomain(of: parent))
        #expect(!(try IETF.RFC.`1123`.Domain("host.example.org")).isSubdomain(of: parent))
        #expect(!(try IETF.RFC.`1123`.Domain("host.badexample.com")).isSubdomain(of: parent))
    }

    @Test
    func `a domain of one label has no parent, no root and no second level`() throws {
        let domain = try IETF.RFC.`1123`.Domain("com")

        #expect(domain.parent() == nil)
        #expect(domain.root() == nil)
        #expect(domain.sld == nil)
    }

    @Test
    func `the parent of a two-label domain is its top level and its root is itself`() throws {
        let domain = try IETF.RFC.`1123`.Domain("example.com")

        #expect(domain.parent()?.labels.map(\.rawValue) == ["com"])
        #expect(domain.root()?.labels.map(\.rawValue) == ["example", "com"])
    }

    @Test
    func `an added subdomain keeps every label in order`() throws {
        let domain = try IETF.RFC.`1123`.Domain("example.com").addingSubdomain("api", "v1")

        #expect(domain.name == "api.v1.example.com")
        #expect(domain.labels.map(\.rawValue) == ["api", "v1", "example", "com"])
    }

    @Test
    func `a malformed component is refused wherever a domain is built from components`() throws {
        let domain = try IETF.RFC.`1123`.Domain("example.com")

        #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidLabel(.empty)) { try domain.addingSubdomain("") }
        #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidLabel(.empty)) { try IETF.RFC.`1123`.Domain.root("", "com") }
        #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidLabel(.empty)) { try IETF.RFC.`1123`.Domain.root("example", "") }
        #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidLabel(.empty)) { try IETF.RFC.`1123`.Domain.subdomain("com", "") }
    }

    @Test
    func `a domain is not built from no components`() {
        #expect(throws: IETF.RFC.`1123`.Domain.Error.empty) { try IETF.RFC.`1123`.Domain.subdomain() }
        #expect(throws: IETF.RFC.`1123`.Domain.Error.empty) { try IETF.RFC.`1123`.Domain(labels: []) }
    }

    @Test
    func `a label names the byte at the edge that it refuses`() {
        #expect(
            throws: IETF.RFC.`1123`.Domain.Label.Error.invalidCharacters(
                "-a",
                byte: Byte(bitPattern: 0x2D),
                reason: "Must start with a letter or digit"
            )
        ) {
            try IETF.RFC.`1123`.Domain.Label("-a")
        }
        #expect(
            throws: IETF.RFC.`1123`.Domain.Label.Error.invalidCharacters(
                "a-",
                byte: Byte(bitPattern: 0x2D),
                reason: "Must end with a letter or digit"
            )
        ) {
            try IETF.RFC.`1123`.Domain.Label("a-")
        }
    }
}
