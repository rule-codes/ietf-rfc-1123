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
    }
#endif
