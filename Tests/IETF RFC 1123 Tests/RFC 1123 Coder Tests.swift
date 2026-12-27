#if Coder
    import Byte
    import Coder
    import Cursor
    import Parser
    import IETF_RFC_1123
    import Serializer
    import Testing

    extension IETF.RFC.`1123`.Domain.Label {
        @Suite struct Test {
            @Suite struct Unit {}
        }
    }

    extension IETF.RFC.`1123`.Domain.Test.Unit {

        @Test
        func `reads a host name and stops at the port colon`() throws {
            var input = [Byte](utf8: "host.example.com:8080")[...]
            #expect(try IETF.RFC.`1123`.Domain.coder.parse(&input) == "host.example.com")
            #expect(input.first == Byte(bitPattern: 0x3A))
        }

        @Test
        func `reads an absolute host name and leaves the trailing dot`() throws {
            var input = [Byte](utf8: "example.com.")[...]
            let domain = try IETF.RFC.`1123`.Domain.coder.parse(&input)
            #expect(domain == "example.com")
            #expect(!domain.isFullyQualified)
            #expect(input.first == Byte(bitPattern: 0x2E))
            #expect(input.count == 1)
        }

        @Test
        func `reads an absolute host name and stops before the dot and port`() throws {
            var input = [Byte](utf8: "example.com.:80")[...]
            #expect(try IETF.RFC.`1123`.Domain.coder.parse(&input) == "example.com")
            #expect(input.count == 4)
        }

        @Test
        func `reads a digit-led label and stops at whitespace`() throws {
            var input = [Byte](utf8: "123.example.com rest")[...]
            let domain = try IETF.RFC.`1123`.Domain.coder.parse(&input)
            #expect(domain.name == "123.example.com")
            #expect(domain.tld! == "com")
            #expect(input.first == Byte(bitPattern: 0x20))
        }

        @Test
        func `rejects a digit-led top-level domain and restores the cursor`() {
            var input = [Byte](utf8: "example.123com>")[...]
            #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidTLD("123com")) {
                try IETF.RFC.`1123`.Domain.coder.parse(&input)
            }
            #expect(input.count == 15)
        }

        @Test
        func `rejects an empty label and restores the cursor`() {
            var input = [Byte](utf8: "www..com")[...]
            #expect(throws: IETF.RFC.`1123`.Domain.Error.invalidLabel(.empty)) {
                try IETF.RFC.`1123`.Domain.coder.parse(&input)
            }
            #expect(input.count == 8)
        }

        @Test
        func `rejects input that does not start with a domain byte`() {
            var input = [Byte](utf8: "@example.com")[...]
            #expect(throws: IETF.RFC.`1123`.Domain.Error.empty) {
                try IETF.RFC.`1123`.Domain.coder.parse(&input)
            }
            #expect(input.count == 12)
        }

        @Test
        func `round-trips through its text form`() throws {
            let domain = try IETF.RFC.`1123`.Domain("api.v1.example.com")
            #expect(try IETF.RFC.`1123`.Domain.coder.serialize(domain) == [Byte](utf8: "api.v1.example.com"))
        }

        @Test
        func `decodes through the domain coder`() throws {
            var input = [Byte](utf8: "example.com")[...]
            let domain = try IETF.RFC.`1123`.Domain.coder.parse(&input)
            #expect(domain.sld! == "example")
            #expect(input.isEmpty)
        }
    }

    extension IETF.RFC.`1123`.Domain.Test.Unit {

        @Test
        func `stops at a byte outside ASCII`() throws {
            var input = ([Byte](utf8: "example.com") + [Byte(bitPattern: 0xE1)])[...]
            #expect(try IETF.RFC.`1123`.Domain.coder.parse(&input) == "example.com")
            #expect(Array(input) == [Byte(bitPattern: 0xE1)])
        }

        @Test
        func `a lone period is no domain and stays unread`() {
            var input = [Byte](utf8: ".")[...]
            #expect(throws: IETF.RFC.`1123`.Domain.Error.empty) {
                try IETF.RFC.`1123`.Domain.coder.parse(&input)
            }
            #expect(input.count == 1)
        }
    }

    extension IETF.RFC.`1123`.Domain.Label.Test.Unit {

        @Test
        func `stops at a byte outside ASCII`() throws {
            var input = ([Byte](utf8: "3-com") + [Byte(bitPattern: 0xE1)])[...]
            #expect(try IETF.RFC.`1123`.Domain.Label.coder.parse(&input) == "3-com")
            #expect(Array(input) == [Byte(bitPattern: 0xE1)])
        }

        @Test
        func `reads a label and stops at the dot`() throws {
            var input = [Byte](utf8: "host.example.com")[...]
            #expect(try IETF.RFC.`1123`.Domain.Label.coder.parse(&input) == "host")
            #expect(input.first == Byte(bitPattern: 0x2E))
        }

        @Test
        func `accepts interior hyphens`() throws {
            var input = [Byte](utf8: "xn--p1ai.")[...]
            #expect(try IETF.RFC.`1123`.Domain.Label.coder.parse(&input).rawValue == "xn--p1ai")
        }

        @Test
        func `rejects a leading hyphen and restores the cursor`() {
            var input = [Byte](utf8: "-bad.")[...]
            #expect(throws: IETF.RFC.`1123`.Domain.Label.Error.self) {
                try IETF.RFC.`1123`.Domain.Label.coder.parse(&input)
            }
            #expect(input.count == 5)
        }

        @Test
        func `rejects empty input`() {
            var input = [Byte](utf8: ".com")[...]
            #expect(throws: IETF.RFC.`1123`.Domain.Label.Error.empty) {
                try IETF.RFC.`1123`.Domain.Label.coder.parse(&input)
            }
        }

        @Test
        func `round-trips through its text form`() throws {
            let label = try IETF.RFC.`1123`.Domain.Label("3com")
            #expect(try IETF.RFC.`1123`.Domain.Label.coder.serialize(label) == [Byte](utf8: "3com"))
        }
    }
#endif
