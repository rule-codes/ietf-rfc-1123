#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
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
    }
#endif
