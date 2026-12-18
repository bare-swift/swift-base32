// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Sendable, Foundation-free Base32 encoding and decoding (RFC 4648 §6 and §7).
///
/// Behaviour, including every error position, follows the `BASE32`,
/// `BASE32_NOPAD`, `BASE32HEX` and `BASE32HEX_NOPAD` encodings of the Rust
/// `data-encoding` crate.
public enum Base32: Sendable {
    /// Selects the alphabet and padding rule.
    public enum Variant: Sendable, Equatable, Hashable, CaseIterable {
        /// RFC 4648 §6 alphabet (`A-Z2-7`), with `=` padding.
        case standard
        /// RFC 4648 §6 alphabet, without padding (common for TOTP secrets).
        case standardNoPadding
        /// RFC 4648 §7 "extended hex" alphabet (`0-9A-V`), with `=` padding.
        /// Encoded strings sort in the same order as the bytes.
        case hex
        /// RFC 4648 §7 alphabet, without padding.
        case hexNoPadding

        /// Whether this variant emits and requires `=` padding.
        @inlinable
        public var isPadded: Bool {
            switch self {
            case .standard, .hex: return true
            case .standardNoPadding, .hexNoPadding: return false
            }
        }

        /// Whether this variant uses the extended hex alphabet.
        @inlinable
        public var isHex: Bool {
            switch self {
            case .hex, .hexNoPadding: return true
            case .standard, .standardNoPadding: return false
            }
        }

        var alphabet: Base32Alphabet {
            isHex ? .hex : .standard
        }
    }

    /// The number of characters ``encode(_:variant:)`` produces for `byteCount`
    /// input bytes.
    public static func encodedLength(_ byteCount: Int, variant: Variant = .standard) -> Int {
        precondition(byteCount >= 0, "byteCount must not be negative")
        if variant.isPadded {
            return (byteCount + 4) / 5 * 8
        }
        return (byteCount * 8 + 4) / 5
    }

    /// Encode bytes as a Base32 string using the requested variant.
    public static func encode(_ bytes: some Sequence<UInt8>, variant: Variant = .standard) -> String {
        let input = ContiguousArray(bytes)
        let table = variant.alphabet.symbols
        var out: [UInt8] = []
        out.reserveCapacity(encodedLength(input.count, variant: variant))

        var i = 0
        while i < input.count {
            let n = min(5, input.count - i)
            // Pack up to 5 bytes, MSB first, into the top 40 bits of a UInt64.
            var block: UInt64 = 0
            for j in 0..<n {
                block |= UInt64(input[i + j]) << (32 - 8 * j)
            }
            let chars = (n * 8 + 4) / 5
            for k in 0..<chars {
                out.append(table[Int((block >> (35 - 5 * k)) & 0x1F)])
            }
            if variant.isPadded {
                for _ in chars..<8 { out.append(0x3D) }  // '='
            }
            i += n
        }
        return String(decoding: out, as: UTF8.self)
    }

    /// Decode a Base32 string.
    ///
    /// Padded variants accept any concatenation of padded 8-character blocks,
    /// so `MY======MY======` decodes to `ff`, as in data-encoding.
    ///
    /// - Throws: ``Base32Error``. Checks run in data-encoding's order: length
    ///   first, then for the first block with a non-alphabet byte its padding,
    ///   then symbols, then trailing bits.
    public static func decode(_ string: String, variant: Variant = .standard) throws(Base32Error) -> [UInt8] {
        let input = Array(string.utf8)
        let alphabet = variant.alphabet

        guard variant.isPadded else {
            let trail = (5 * input.count) % 8
            if trail >= 5 {
                throw .invalidLength(input.count - trail / 5)
            }
            var out: [UInt8] = []
            out.reserveCapacity(input.count * 5 / 8)
            try decodeBase(input[...], offset: 0, alphabet: alphabet, into: &out)
            return out
        }

        if input.count % 8 != 0 {
            throw .invalidLength(input.count / 8 * 8)
        }
        var out: [UInt8] = []
        out.reserveCapacity(input.count / 8 * 5)
        var pos = 0
        while pos < input.count {
            let rest = input[pos...]
            guard let bad = rest.firstIndex(where: { alphabet.value(of: $0) == nil }) else {
                try decodeBase(rest, offset: pos, alphabet: alphabet, into: &out)
                break
            }
            // Decode the whole blocks before the block holding `bad`.
            let blockStart = pos + (bad - pos) / 8 * 8
            try decodeBase(input[pos..<blockStart], offset: pos, alphabet: alphabet, into: &out)
            pos = blockStart

            // That block must be symbols followed by valid padding.
            var len = 8
            while len > 0 && input[pos + len - 1] == 0x3D { len -= 1 }
            if !(len > 0 && (5 * len) % 8 < 5) {
                throw .invalidPadding(atIndex: pos + len)
            }
            try decodeBase(input[pos..<(pos + len)], offset: pos, alphabet: alphabet, into: &out)
            pos += 8
        }
        return out
    }

    /// Decode an unpadded run of symbols whose length is already valid.
    /// `offset` is the absolute input position of `chars.startIndex` for error
    /// reporting (slices keep their parent's indices, so it equals it).
    static func decodeBase(
        _ chars: ArraySlice<UInt8>,
        offset: Int,
        alphabet: Base32Alphabet,
        into out: inout [UInt8]
    ) throws(Base32Error) {
        var values: [UInt8] = []
        values.reserveCapacity(chars.count)
        for (k, c) in chars.enumerated() {
            guard let v = alphabet.value(of: c) else {
                throw .invalidCharacter(byte: c, atIndex: offset + k)
            }
            values.append(v)
        }
        let trail = (5 * values.count) % 8
        if trail != 0, let last = values.last, last & ((1 << trail) - 1) != 0 {
            throw .nonZeroTrailingBits(atIndex: offset + values.count - 1)
        }
        var acc: UInt32 = 0
        var bits = 0
        for v in values {
            acc = (acc << 5) | UInt32(v)
            bits += 5
            if bits >= 8 {
                bits -= 8
                out.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
                acc &= (1 << UInt32(bits)) - 1
            }
        }
    }
}
