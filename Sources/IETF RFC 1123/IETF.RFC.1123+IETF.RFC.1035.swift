public import IETF_RFC_1035

extension IETF.RFC.`1035`.Domain {
    public init(_ domain: IETF.RFC.`1123`.Domain) throws(IETF.RFC.`1035`.Domain.Error) {
        try self.init(domain.name)
    }
}

extension IETF.RFC.`1123`.Domain {

    public init(_ domain: IETF.RFC.`1035`.Domain) throws(Error) {
        try self.init(domain.name)
    }
}
