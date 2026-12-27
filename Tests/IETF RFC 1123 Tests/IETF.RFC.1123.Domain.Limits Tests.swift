import Byte
import IETF_RFC_1123
import Testing

@Suite
struct `IETF.RFC.1123.Domain.Limits Tests` {

    private func label(_ length: Int) throws -> IETF.RFC.`1123`.Domain.Label {
        try IETF.RFC.`1123`.Domain.Label(String(repeating: "a", count: length))
    }

    @Test
    func `a text of 127 labels is a domain and one of 128 is not`() throws {
        let most = Array(repeating: "a", count: 127).joined(separator: ".")

        #expect(try IETF.RFC.`1123`.Domain(most).labels.count == 127)
        #expect(throws: IETF.RFC.`1123`.Domain.Error.tooManyLabels) {
            try IETF.RFC.`1123`.Domain("a." + most)
        }
    }

    @Test
    func `127 labels are a domain and 128 are not`() throws {
        let label = try label(1)

        #expect(try IETF.RFC.`1123`.Domain(labels: Array(repeating: label, count: 127)).labels.count == 127)
        #expect(throws: IETF.RFC.`1123`.Domain.Error.tooManyLabels) {
            try IETF.RFC.`1123`.Domain(labels: Array(repeating: label, count: 128))
        }
    }

    @Test
    func `a subdomain has at most 127 labels`() throws {
        let domain = try IETF.RFC.`1123`.Domain("a.a")

        #expect(try domain.addingSubdomain(Array(repeating: "a", count: 125)).labels.count == 127)
        #expect(throws: IETF.RFC.`1123`.Domain.Error.tooManyLabels) {
            try domain.addingSubdomain(Array(repeating: "a", count: 126))
        }
    }

    @Test
    func `a text of 255 bytes is a domain, also before a trailing dot, and one of 256 is not`() throws {
        let full = String(repeating: "a", count: 63)
        let longest = [full, full, full, full].joined(separator: ".")
        let over = [full, full, full, String(repeating: "a", count: 61), "aa"].joined(separator: ".")

        #expect(try IETF.RFC.`1123`.Domain(longest).name == longest)
        #expect(try IETF.RFC.`1123`.Domain(longest + ".").name == longest)
        #expect(throws: IETF.RFC.`1123`.Domain.Error.tooLong(256)) {
            try IETF.RFC.`1123`.Domain(over)
        }
        #expect(throws: IETF.RFC.`1123`.Domain.Error.tooLong(256)) {
            try IETF.RFC.`1123`.Domain(over + ".")
        }
    }

    @Test
    func `labels that spell 255 bytes are a domain and those that spell 256 are not`() throws {
        let full = try label(63)

        #expect(try IETF.RFC.`1123`.Domain(labels: [full, full, full, full]).name.utf8.count == 255)
        #expect(throws: IETF.RFC.`1123`.Domain.Error.tooLong(256)) {
            try IETF.RFC.`1123`.Domain(labels: [full, full, full, try label(61), try label(2)])
        }
    }

    @Test
    func `the most labels of the greatest length are refused with their full length`() throws {
        let labels = Array(repeating: try label(63), count: 127)

        #expect(throws: IETF.RFC.`1123`.Domain.Error.tooLong(8127)) {
            try IETF.RFC.`1123`.Domain(labels: labels)
        }
    }

    @Test
    func `a subdomain has at most 255 bytes`() throws {
        let full = String(repeating: "a", count: 63)
        let domain = try IETF.RFC.`1123`.Domain([full, full, full].joined(separator: "."))

        #expect(try domain.addingSubdomain(full).name.utf8.count == 255)
        #expect(throws: IETF.RFC.`1123`.Domain.Error.tooLong(256)) {
            try domain.addingSubdomain("aa", String(repeating: "a", count: 61))
        }
    }

    @Test
    func `a label has at most 63 bytes`() throws {
        let over = String(repeating: "a", count: 64)

        #expect(try label(63).description.utf8.count == 63)
        #expect(throws: IETF.RFC.`1123`.Domain.Label.Error.tooLong(64, label: over)) {
            try IETF.RFC.`1123`.Domain.Label(over)
        }
    }
}
