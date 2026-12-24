#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`1123`.Domain.Label {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`1123`.Domain.Label.Coder {
        public typealias Output = IETF.RFC.`1123`.Domain.Label

        public typealias Failure = IETF.RFC.`1123`.Domain.Label.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            let bytes = IETF.RFC.`1123`.Scan.run(&input, while: IETF.RFC.`1123`.Grammar.isLabelByte)
            do throws(Failure) {
                return try IETF.RFC.`1123`.Domain.Label(ascii: bytes)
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
