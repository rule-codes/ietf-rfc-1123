import Byte
import IETF_RFC_1123
import Testing

@Suite
struct `IETF.RFC.1123.Domain.Error Tests` {

    @Test
    func `each domain error states what is wrong`() {
        let errors: [IETF.RFC.`1123`.Domain.Error] = [
            .empty, .tooLong(256), .tooManyLabels, .invalidLabel(.empty), .invalidTLD("c0m"),
        ]

        #expect(
            errors.map(\.description) == [
                "Domain name cannot be empty",
                "Domain name is too long (256 bytes, maximum 255)",
                "Domain has too many labels (maximum 127)",
                "Invalid label: Domain label cannot be empty",
                "Invalid TLD 'c0m': highest-level component label must be alphabetic or an A-label (RFC 1123 Section 2.1)",
            ]
        )
    }

    @Test
    func `each label error states what is wrong`() {
        let errors: [IETF.RFC.`1123`.Domain.Label.Error] = [
            .empty,
            .tooLong(64, label: "long"),
            .invalidCharacters("a_b", byte: Byte(bitPattern: 0x5F), reason: "Only letters, digits, and hyphens allowed"),
        ]

        #expect(
            errors.map(\.description) == [
                "Domain label cannot be empty",
                "Domain label 'long' is too long (64 bytes, maximum 63)",
                "Domain label 'a_b' has invalid byte 0x5f: Only letters, digits, and hyphens allowed",
            ]
        )
    }
}
