// SPDX-License-Identifier: Apache-2.0

import Testing
import Base32

/// Ported from data-encoding `lib/tests/lib.rs`: `base32`, `base32hex` and
/// `base32_error`. The `test` helper there checks encode and decode both ways.
@Suite("data-encoding upstream vectors")
struct UpstreamTests {
    static func check(_ variant: Base32.Variant, _ plain: String, _ encoded: String) throws {
        #expect(Base32.encode(Array(plain.utf8), variant: variant) == encoded)
        #expect(try Base32.decode(encoded, variant: variant) == Array(plain.utf8))
    }

    static let words = ["", "f", "fo", "foo", "foob", "fooba", "foobar"]

    @Test("base32")
    func base32() throws {
        let expected = ["", "MY======", "MZXQ====", "MZXW6===", "MZXW6YQ=", "MZXW6YTB", "MZXW6YTBOI======"]
        for (w, e) in zip(Self.words, expected) {
            try Self.check(.standard, w, e)
            try Self.check(.standardNoPadding, w, stripPadding(e))
        }
    }

    @Test("base32hex")
    func base32hex() throws {
        let expected = ["", "CO======", "CPNG====", "CPNMU===", "CPNMUOG=", "CPNMUOJ1", "CPNMUOJ1E8======"]
        for (w, e) in zip(Self.words, expected) {
            try Self.check(.hex, w, e)
            try Self.check(.hexNoPadding, w, stripPadding(e))
        }
    }

    @Test("base32_error")
    func base32Error() {
        #expect(throws: Base32Error.invalidLength(0)) { try Base32.decode("ABC") }
        #expect(throws: Base32Error.invalidPadding(atIndex: 0)) { try Base32.decode("========") }
        #expect(throws: Base32Error.nonZeroTrailingBits(atIndex: 1)) { try Base32.decode("MB======") }
        #expect(throws: Base32Error.invalidCharacter(byte: UInt8(ascii: "="), atIndex: 2)) {
            try Base32.decode("MA===AAA")
        }
        #expect(throws: Base32Error.invalidPadding(atIndex: 3)) { try Base32.decode("MAA=====") }
        #expect(throws: Base32Error.invalidPadding(atIndex: 6)) { try Base32.decode("MAABBB==") }
    }
}
