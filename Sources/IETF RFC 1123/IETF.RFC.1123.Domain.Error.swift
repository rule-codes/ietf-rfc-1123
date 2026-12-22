extension IETF.RFC.`1123`.Domain {

    @frozen public enum Error: Swift::Error, Equatable {

        case empty

        case tooLong(_ length: Int)

        case tooManyLabels

        case invalidLabel(_ error: Label.Error)

        case invalidTLD(_ tld: String)
    }
}

extension IETF.RFC.`1123`.Domain.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .empty:
            return "Domain name cannot be empty"

        case .tooLong(let length):
            return "Domain name is too long (\(length) bytes, maximum 255)"

        case .tooManyLabels:
            return "Domain has too many labels (maximum 127)"

        case .invalidLabel(let error):
            return "Invalid label: \(error.description)"

        case .invalidTLD(let tld):
            return
                "Invalid TLD '\(tld)': highest-level component label must be alphabetic or an A-label (RFC 1123 Section 2.1)"
        }
    }
}

extension IETF.RFC.`1123`.Domain.Error: Swift.Hashable {}
