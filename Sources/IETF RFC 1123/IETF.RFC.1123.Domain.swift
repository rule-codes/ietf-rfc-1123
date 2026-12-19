import ASCII
public import Byte

extension IETF.RFC.`1123` {

    @frozen public struct Domain: Sendable {

        public let rawValue: String

        public let labels: [Domain.Label]

        public let isFullyQualified: Bool

        init(
            __unchecked: Void,
            rawValue: String,
            labels: [Domain.Label],
            isFullyQualified: Bool = false
        ) {
            self.rawValue = rawValue
            self.labels = labels
            self.isFullyQualified = isFullyQualified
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

    var folded: String {
        rawValue.lowercased()
    }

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

        var length = bytes.count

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

        var isFullyQualified = false
        if labelSlices.count > 1, labelSlices.last?.isEmpty == true {
            labelSlices.removeLast()
            isFullyQualified = true
            length -= 1
        }

        guard length <= Limits.maxLength else {
            throw Error.tooLong(length)
        }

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

        let rawValue = String(decoding: bytes.prefix(length), as: UTF8.self)
        self.init(
            __unchecked: (),
            rawValue: rawValue,
            labels: labels,
            isFullyQualified: isFullyQualified
        )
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
        guard components.count + labels.count <= Limits.maxLabels else {
            throw Error.tooManyLabels
        }
        var allLabels: [Label] = []
        allLabels.reserveCapacity(components.count + labels.count)
        for component in components {
            do throws(Label.Error) {
                allLabels.append(try Label(component))
            } catch {
                throw Error.invalidLabel(error)
            }
        }
        allLabels.append(contentsOf: labels)
        let newName = Self.name(of: allLabels)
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
        let parentName = Self.name(of: parentLabels)
        return IETF.RFC.`1123`.Domain(__unchecked: (), rawValue: parentName, labels: parentLabels)
    }

    public func root() -> IETF.RFC.`1123`.Domain? {
        guard labels.count >= 2 else { return nil }
        let rootLabels = Array(labels.suffix(2))
        let rootName = Self.name(of: rootLabels)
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

        let name = Self.name(of: labels)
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
        labels.reserveCapacity(components.count)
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

    static func name(of labels: [Label]) -> String {
        var name = ""
        var length = labels.dropFirst().count
        for label in labels { length += label.description.utf8.count }
        name.reserveCapacity(length)
        for label in labels {
            if !name.isEmpty { name.append(".") }
            name.append(label.description)
        }
        return name
    }

    static func isPunycode(_ label: Label) -> Bool {
        label.description.utf8.prefix(4).lazy.map { $0 | 0x20 }.elementsEqual("xn--".utf8)
    }

    static func validateTopLevel(_ tld: Label) throws(Error) {
        guard !isPunycode(tld) else { return }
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
