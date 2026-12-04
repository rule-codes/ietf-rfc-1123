import ASCII
public import Byte

extension IETF.RFC.`1123` {

    public struct Domain: Sendable {

        public let rawValue: String

        package let labels: [Domain.Label]

        init(
            __unchecked: Void,
            rawValue: String,
            labels: [Domain.Label]
        ) {
            self.rawValue = rawValue
            self.labels = labels
        }
    }
}

extension IETF.RFC.`1123`.Domain: Hashable {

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

extension IETF.RFC.`1123`.Domain {

    /// The text form in lowercase, which equality and hashing compare.
    var folded: String {
        rawValue.lowercased()
    }

    /// The UTF-8 bytes of the text form.
    var utf8: String.UTF8View {
        rawValue.utf8
    }
}

extension IETF.RFC.`1123`.Domain: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`1123`.Domain {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else {
            throw Error.empty
        }

        let length = bytes.count
        guard length <= Limits.maxLength else {
            throw Error.tooLong(length)
        }

        var labelSlices: [Bytes.SubSequence] = []
        var currentStart = bytes.startIndex
        var i = currentStart

        while i != bytes.endIndex {

            if bytes[i] == ASCII.Code.period.byte {

                labelSlices.append(bytes[currentStart..<i])
                currentStart = bytes.index(after: i)
            }
            i = bytes.index(after: i)
        }

        labelSlices.append(bytes[currentStart..<bytes.endIndex])

        guard labelSlices.count <= Limits.maxLabels else {
            throw Error.tooManyLabels
        }

        var labels: [Label] = []
        labels.reserveCapacity(labelSlices.count)

        for slice in labelSlices {
            do throws(Label.Error) {
                labels.append(try Label(ascii: slice))
            } catch {
                throw Error.invalidLabel(error)
            }
        }

        if let tld = labels.last {
            try Self.validateTopLevel(tld)
        }

        let rawValue = String(decoding: bytes, as: UTF8.self)
        self.init(__unchecked: (), rawValue: rawValue, labels: labels)
    }
}

extension IETF.RFC.`1123`.Domain {

    public var name: String {
        rawValue
    }

    public var tld: Label? {
        labels.last
    }

    public var sld: Label? {
        labels.dropLast().last
    }
}

extension IETF.RFC.`1123`.Domain {

    public func isSubdomain(of parent: IETF.RFC.`1123`.Domain) -> Bool {
        guard labels.count > parent.labels.count else { return false }
        return labels.suffix(parent.labels.count) == parent.labels
    }

    public func addingSubdomain(_ components: [String]) throws(Error) -> IETF.RFC.`1123`.Domain {
        var newLabels: [Label] = []
        for component in components {
            do throws(Label.Error) {
                newLabels.append(try Label(ascii: component.utf8.map(Byte.init(bitPattern:))))
            } catch {
                throw Error.invalidLabel(error)
            }
        }

        let allLabels = newLabels + labels
        guard allLabels.count <= Limits.maxLabels else {
            throw Error.tooManyLabels
        }

        let newName = (components + labels.map({ $0.description })).joined(separator: ".")
        guard newName.count <= Limits.maxLength else {
            throw Error.tooLong(newName.count)
        }

        return IETF.RFC.`1123`.Domain(__unchecked: (), rawValue: newName, labels: allLabels)
    }

    public func addingSubdomain(_ components: String...) throws(Error) -> IETF.RFC.`1123`.Domain {
        try self.addingSubdomain(components)
    }

    public func parent() -> IETF.RFC.`1123`.Domain? {
        guard labels.count > 1 else { return nil }
        let parentLabels = Array(labels.dropFirst())
        let parentName = parentLabels.map({ $0.description }).joined(separator: ".")
        return IETF.RFC.`1123`.Domain(__unchecked: (), rawValue: parentName, labels: parentLabels)
    }

    public func root() -> IETF.RFC.`1123`.Domain? {
        guard labels.count >= 2 else { return nil }
        let rootLabels = Array(labels.suffix(2))
        let rootName = rootLabels.map({ $0.description }).joined(separator: ".")
        return IETF.RFC.`1123`.Domain(__unchecked: (), rawValue: rootName, labels: rootLabels)
    }
}

extension IETF.RFC.`1123`.Domain {

    public init(labels: [Label]) throws(Error) {
        guard !labels.isEmpty else {
            throw Error.empty
        }

        guard labels.count <= Limits.maxLabels else {
            throw Error.tooManyLabels
        }

        let name = labels.map({ $0.description }).joined(separator: ".")
        guard name.count <= Limits.maxLength else {
            throw Error.tooLong(name.count)
        }

        if let tld = labels.last {
            try Self.validateTopLevel(tld)
        }

        self.init(__unchecked: (), rawValue: name, labels: labels)
    }

    public static func root(_ sld: String, _ tld: String) throws(Error) -> IETF.RFC.`1123`.Domain {
        let sldLabel: Label
        let tldLabel: Label
        do throws(Label.Error) {
            sldLabel = try Label(sld)
        } catch {
            throw Error.invalidLabel(error)
        }
        do throws(Label.Error) {
            tldLabel = try Label(tld)
        } catch {
            throw Error.invalidLabel(error)
        }
        return try IETF.RFC.`1123`.Domain(labels: [sldLabel, tldLabel])
    }

    public static func subdomain(_ components: String...) throws(Error) -> IETF.RFC.`1123`.Domain {
        guard !components.isEmpty else {
            throw Error.empty
        }

        var labels: [Label] = []
        for label in components.reversed() {
            do throws(Label.Error) {
                labels.append(try Label(label))
            } catch {
                throw Error.invalidLabel(error)
            }
        }

        return try IETF.RFC.`1123`.Domain(labels: labels)
    }
}

extension IETF.RFC.`1123`.Domain {

    static func validateTopLevel(_ tld: Label) throws(Error) {
        guard !tld.description.lowercased().hasPrefix("xn--") else { return }
        for byte in tld.description.utf8 {
            let isLetter: Bool
            do throws(ASCII.Code.Error) {
                isLetter = try ASCII.Code(Byte(bitPattern: byte)).isLetter
            } catch {
                isLetter = false
            }
            guard isLetter else {
                throw Error.invalidTLD(tld.description)
            }
        }
    }
}
