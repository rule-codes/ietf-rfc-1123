import ASCII
public import Byte

extension IETF.RFC.`1123`.Domain {

    @frozen public struct Label {

        public let rawValue: String

        init(
            __unchecked: Void,
            rawValue: String
        ) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`1123`.Domain.Label: Hashable {

    public func hash(into hasher: inout Hasher) {
        hasher.combine(folded)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.folded == rhs.folded
    }

    public static func == (lhs: Self, rhs: String) -> Bool {
        lhs.folded == rhs.lowercased()
    }
}

extension IETF.RFC.`1123`.Domain.Label {

    var folded: String {
        rawValue.lowercased()
    }

    var utf8: String.UTF8View {
        rawValue.utf8
    }
}

extension IETF.RFC.`1123`.Domain.Label: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`1123`.Domain.Label {

    @inlinable
    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(text: String(string))
    }

    @usableFromInline
    init(text: String) throws(Error) {
        try self.init(text: text, notASCII: nil)
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let text = String(decoding: bytes, as: UTF8.self)
        guard text.utf8.allSatisfy({ $0 < 0x80 }) else {
            try self.init(text: text, notASCII: bytes.first { $0.bitPattern >= 0x80 })
            return
        }
        try self.init(text: text)
    }

    init(text: String, notASCII: Byte?) throws(Error) {
        try Self.validate(text, notASCII: notASCII)
        self.init(__unchecked: (), rawValue: text)
    }

    static func validate(_ text: String, notASCII: Byte?) throws(Error) {
        guard let first = text.utf8.first, let last = text.utf8.last else {
            throw Error.empty
        }

        for unit in text.utf8 {
            let byte = Byte(bitPattern: unit)
            let code: ASCII.Code
            do throws(ASCII.Code.Error) {
                code = try ASCII.Code(byte)
            } catch {
                throw Error.invalidCharacters(
                    text,
                    byte: notASCII ?? byte,
                    reason: "Only letters, digits, and hyphens allowed"
                )
            }
            guard code.isLetter || code.isDigit || code == ASCII.Code.hyphen else {
                throw Error.invalidCharacters(
                    text,
                    byte: byte,
                    reason: "Only letters, digits, and hyphens allowed"
                )
            }
        }

        let count = text.utf8.count
        guard count <= IETF.RFC.`1123`.Domain.Limits.maxLabelLength else {
            throw Error.tooLong(count, label: text)
        }

        let hyphen = ASCII.Code.hyphen.underlying
        guard first != hyphen else {
            throw Error.invalidCharacters(
                text,
                byte: Byte(bitPattern: first),
                reason: "Must start with a letter or digit"
            )
        }
        guard last != hyphen else {
            throw Error.invalidCharacters(
                text,
                byte: Byte(bitPattern: last),
                reason: "Must end with a letter or digit"
            )
        }
    }
}

#if Coder
    extension IETF.RFC.`1123`.Domain.Label: Sendable {}
#endif
