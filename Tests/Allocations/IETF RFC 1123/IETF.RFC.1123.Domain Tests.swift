#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_1035
    import IETF_RFC_1123
    import Testing

    extension Allocations {
        @Test
        func `IETF.RFC.1123.Domain.root(_:_:) keeps one array of labels`() {
            Self.record("IETF.RFC.`1123`.Domain.root(_:_:)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1123`.Domain.Error) in try IETF.RFC.`1123`.Domain.root("example", "com") }
                )
            }
        }

        @Test
        func `IETF.RFC.1123.Domain.subdomain(_:) keeps one array of labels`() {
            Self.record("IETF.RFC.`1123`.Domain.subdomain(_:)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1123`.Domain.Error) in try IETF.RFC.`1123`.Domain.subdomain("com", "example") }
                )
            }
        }

        @Test
        func `IETF.RFC.1123.Domain.init(ascii:) keeps one array of labels`() {
            let bytes = [Byte](utf8: "example.com")
            Self.record("IETF.RFC.`1123`.Domain.init(ascii:)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1123`.Domain.Error) in try IETF.RFC.`1123`.Domain(ascii: bytes) }
                )
            }
        }

        @Test
        func `an RFC 1123 domain from an RFC 1035 domain keeps one array of labels`() throws {
            let domain = try IETF.RFC.`1035`.Domain("example.com")
            Self.record("IETF.RFC.`1123`.Domain.init(_: IETF.RFC.`1035`.Domain)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1123`.Domain.Error) in try IETF.RFC.`1123`.Domain(domain) }
                )
            }
        }

        @Test
        func `IETF.RFC.1123.Domain.init(_: some StringProtocol) keeps one array of labels`() {
            let name = "example.com"
            Self.record("IETF.RFC.`1123`.Domain.init(_: some StringProtocol)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1123`.Domain.Error) in try IETF.RFC.`1123`.Domain(name) }
                )
            }
        }

        @Test
        func `IETF.RFC.1123.Domain.init(labels:) allocates only its name`() throws {
            let domain = try IETF.RFC.`1123`.Domain("host.example.com")
            let labels = domain.labels
            Self.record("IETF.RFC.`1123`.Domain.init(labels:)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1123`.Domain.Error) in try IETF.RFC.`1123`.Domain(labels: labels) }
                )
            }
        }

        @Test
        func `IETF.RFC.1123.Domain.addingSubdomain(_:) allocates its labels and its name`() throws {
            let domain = try IETF.RFC.`1123`.Domain("host.example.com")
            let components = ["api"]
            Self.record("IETF.RFC.`1123`.Domain.addingSubdomain(_: [String])", expected: 2) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1123`.Domain.Error) in try domain.addingSubdomain(components) }
                )
            }
        }

        @Test
        func `IETF.RFC.1123.Domain.parent() allocates its labels`() throws {
            let domain = try IETF.RFC.`1123`.Domain("host.example.com")
            Self.record("IETF.RFC.`1123`.Domain.parent()", expected: 1) {
                Benchmark.consume(domain.parent())
            }
        }

        @Test
        func `IETF.RFC.1123.Domain.root() allocates its labels`() throws {
            let domain = try IETF.RFC.`1123`.Domain("host.example.com")
            Self.record("IETF.RFC.`1123`.Domain.root()", expected: 1) {
                Benchmark.consume(domain.root())
            }
        }

        @Test
        func `IETF.RFC.1123.Domain.Coder.parse(_:) allocates its bytes, its name and its labels`() {
            let bytes = [Byte](utf8: "host.example.com")
            Self.record("IETF.RFC.`1123`.Domain.Coder.parse(_:)", expected: 4) {
                var input = bytes[...]
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1123`.Domain.Error) in try IETF.RFC.`1123`.Domain.coder.parse(&input) }
                )
            }
        }

        @Test
        func `IETF.RFC.1123.Domain.Label.Coder.parse(_:) allocates its bytes and its text`() {
            let bytes = [Byte](utf8: "a-host-name-of-23-bytes")
            Self.record("IETF.RFC.`1123`.Domain.Label.Coder.parse(_:)", expected: 3) {
                var input = bytes[...]
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1123`.Domain.Label.Error) in try IETF.RFC.`1123`.Domain.Label.coder.parse(&input) }
                )
            }
        }
    }
#endif
