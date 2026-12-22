public import IETF_RFC_1035

extension IETF.RFC.`1123`.Domain {

    public init(_ domain: IETF.RFC.`1035`.Domain) throws(Error) {
        try self.init(text: domain.name)
    }

    public func rfc1035() throws(IETF.RFC.`1035`.Domain.Error) -> IETF.RFC.`1035`.Domain {
        try IETF.RFC.`1035`.Domain(name)
    }
}
