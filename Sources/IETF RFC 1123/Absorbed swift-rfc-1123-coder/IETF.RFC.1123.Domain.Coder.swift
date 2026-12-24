#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`1123`.Domain {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`1123`.Domain.Coder {
        public typealias Output = IETF.RFC.`1123`.Domain

        public typealias Failure = IETF.RFC.`1123`.Domain.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            let bytes = IETF.RFC.`1123`.Scan.domain(&input)
            do throws(Failure) {
                return try IETF.RFC.`1123`.Domain(ascii: bytes)
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            IETF.RFC.`1123`.Scan.append(output.description, into: &buffer)
        }
    }
#endif
