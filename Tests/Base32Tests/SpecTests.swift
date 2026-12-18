// SPDX-License-Identifier: Apache-2.0

import Testing
import Base32

/// Behaviour beyond the upstream test file. Error positions were checked
/// against a reference implementation of data-encoding's `decode_pad_mut` /
/// `decode_base_mut` rules; cross-check vectors come from CPython's
/// `base64.b32encode` / `b32hexencode` (RFC 4648).
@Suite("Spec and edge cases")
struct SpecTests {
    static let vectors: [(String, String, String)] = [
        ("", "", ""),
        ("27", "E4======", "4S======"),
        ("6d4a", "NVFA====", "DL50===="),
        ("9b79fe", "TN474===", "JDSVS==="),
        ("0c1333a6", "BQJTHJQ=", "1G9J79G="),
        ("a91df0bd00", "VEO7BPIA", "L4EV1F80"),
        ("4004f8679367", "IACPQZ4TM4======", "802FGPSJCS======"),
        ("e429ab3d123951", "4QU2WPISHFIQ====", "SGKQMF8I758G===="),
        ("e00adc1913b47453ef", "4AFNYGITWR2FH3Y=", "S05DO68JMHQ57RO="),
        ("9efc55992a10947593a8", "T36FLGJKCCKHLE5I", "JRU5B69A22A7B4T8"),
        ("287ccd94da23f4045ce453", "FB6M3FG2EP2AIXHEKM======", "51UCR56Q4FQ08N74AC======"),
        ("2e1f4385189a4ac41c6312fa03a7b8", "FYPUHBIYTJFMIHDDCL5AHJ5Y", "5OFK718OJ95C87332BT079TO"),
        ("fbf57fa57773c4c0bd6341b3bd467e00", "7P2X7JLXOPCMBPLDIGZ32RT6AA======", "VFQNV9BNEF2C1FB386PRQHJU00======"),
        ("ff0e370055a1d573e9cd2aa3de55bb9b2a6b4286", "74HDOACVUHKXH2ONFKR54VN3TMVGWQUG", "VS73E02LK7AN7QED5AHTSLDRJCL6MGK6"),
        ("f7bbc12f115d011865a4c1703acca2614f75e21de60d02ed81082342b22b3d", "6654CLYRLUARQZNEYFYDVTFCMFHXLYQ54YGQF3MBBARUFMRLHU======", "UUTS2BOHBK0HGPD4O5O3LJ52C57NBOGTSO6G5RC110HK5CHB7K======"),
        ("71ad269c5c7621335e09087ea3bab25e04ba050b0d5b372c73c0f21b41e58c69", "OGWSNHC4OYQTGXQJBB7KHOVSLYCLUBILBVNTOLDTYDZBWQPFRRUQ====", "E6MID72SEOGJ6NG911VA7ELIBO2BK18B1LDJEB3JO3P1MGF5HHKG===="),
        ("649b2dc87013a4e4894e6df29a3f0dbde3468299977901e54e4c1876d77c2b0226", "MSNS3SDQCOSOJCKONXZJUPYNXXRUNAUZS54QDZKOJQMHNV34FMBCM===", "CIDIRI3G2EIE92AEDNP9KFODNNHKD0KPITSG3PAE9GC7DLRS5C12C==="),
    ]

    @Test("cross-check vectors, all four variants")
    func crossCheck() throws {
        for (hex, std, hx) in Self.vectors {
            let bytes = hexBytes(hex)
            #expect(Base32.encode(bytes, variant: .standard) == std)
            #expect(Base32.encode(bytes, variant: .hex) == hx)
            #expect(Base32.encode(bytes, variant: .standardNoPadding) == stripPadding(std))
            #expect(Base32.encode(bytes, variant: .hexNoPadding) == stripPadding(hx))
            #expect(try Base32.decode(std, variant: .standard) == bytes)
            #expect(try Base32.decode(hx, variant: .hex) == bytes)
            #expect(try Base32.decode(stripPadding(std), variant: .standardNoPadding) == bytes)
            #expect(try Base32.decode(stripPadding(hx), variant: .hexNoPadding) == bytes)
        }
    }

    @Test("round trip and encodedLength for lengths 0..<64")
    func roundTrip() throws {
        var state: UInt64 = 0x9E37_79B9_7F4A_7C15
        for n in 0..<64 {
            let bytes: [UInt8] = (0..<n).map { _ in
                state = state &* 6364136223846793005 &+ 1442695040888963407
                return UInt8(truncatingIfNeeded: state >> 56)
            }
            for v in Base32.Variant.allCases {
                let s = Base32.encode(bytes, variant: v)
                #expect(s.utf8.count == Base32.encodedLength(n, variant: v))
                #expect(try Base32.decode(s, variant: v) == bytes)
            }
        }
    }

    @Test("padded blocks may be concatenated")
    func concatenatedBlocks() throws {
        #expect(try Base32.decode("MY======MY======") == hexBytes("6666"))
        #expect(try Base32.decode("MZXW6YQ=MY======") == hexBytes("666f6f6266"))
    }

    @Test("padding is checked before symbols in a padded block")
    func paddingBeforeSymbol() {
        #expect(throws: Base32Error.invalidPadding(atIndex: 3)) { try Base32.decode("M[A=====") }
    }

    @Test("lowercase is rejected (strict alphabet)")
    func lowercase() {
        #expect(throws: Base32Error.invalidCharacter(byte: UInt8(ascii: "m"), atIndex: 0)) {
            try Base32.decode("my======")
        }
        #expect(throws: Base32Error.invalidCharacter(byte: UInt8(ascii: "m"), atIndex: 0)) {
            try Base32.decode("my", variant: .standardNoPadding)
        }
        #expect(throws: Base32Error.invalidCharacter(byte: UInt8(ascii: "c"), atIndex: 0)) {
            try Base32.decode("co======", variant: .hex)
        }
    }

    @Test("unpadded length errors report the greatest valid length")
    func unpaddedLength() {
        #expect(throws: Base32Error.invalidLength(0)) { try Base32.decode("M", variant: .standardNoPadding) }
        #expect(throws: Base32Error.invalidLength(2)) { try Base32.decode("MZX", variant: .standardNoPadding) }
        #expect(throws: Base32Error.invalidLength(5)) { try Base32.decode("MZXW6Y", variant: .standardNoPadding) }
    }

    @Test("unpadded symbol and trailing-bit errors")
    func unpaddedErrors() {
        #expect(throws: Base32Error.nonZeroTrailingBits(atIndex: 1)) {
            try Base32.decode("MB", variant: .standardNoPadding)
        }
        #expect(throws: Base32Error.nonZeroTrailingBits(atIndex: 9)) {
            try Base32.decode("MZXW6YTBOJ", variant: .standardNoPadding)
        }
        #expect(throws: Base32Error.invalidCharacter(byte: UInt8(ascii: "="), atIndex: 2)) {
            try Base32.decode("MZ=W", variant: .standardNoPadding)
        }
        #expect(throws: Base32Error.nonZeroTrailingBits(atIndex: 1)) {
            try Base32.decode("CP======", variant: .hex)
        }
    }

    @Test("hex alphabet preserves byte order")
    func hexSortOrder() {
        let a = Base32.encode([0x00, 0x10], variant: .hexNoPadding)
        let b = Base32.encode([0x00, 0x11], variant: .hexNoPadding)
        let c = Base32.encode([0xFF, 0x00], variant: .hexNoPadding)
        #expect(a < b && b < c)
    }

    @Test("error descriptions")
    func descriptions() {
        #expect(Base32Error.invalidLength(0).description == "invalid length at 0")
        #expect(Base32Error.invalidPadding(atIndex: 3).description == "invalid padding length at 3")
    }
}
