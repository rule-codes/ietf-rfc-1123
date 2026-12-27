#if Coder
    import ASCII
    import Byte

    extension IETF.RFC.`1123` {
        enum Grammar {
        }
    }

    extension IETF.RFC.`1123`.Grammar {
        static func isLabelByte(_ byte: Byte) -> Bool {
            ASCII.Classification.isAlphanumeric(byte.bitPattern) || byte == ASCII.Code.hyphen.byte
        }

        static func isDomainByte(_ byte: Byte) -> Bool {
            isLabelByte(byte) || byte == ASCII.Code.period.byte
        }
    }
#endif
