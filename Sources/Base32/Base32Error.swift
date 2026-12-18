// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Errors thrown by ``Base32/decode(_:variant:)``.
///
/// Each case carries the input position that data-encoding's `DecodeError`
/// reports for the same input, so the two libraries agree byte for byte.
public enum Base32Error: Error, Equatable, Sendable {
    /// The input length is not valid for the variant. The associated value is
    /// the greatest valid length not above the input length (a multiple of 8
    /// for padded variants).
    case invalidLength(Int)

    /// A byte that is not in the variant's alphabet. Lowercase letters are
    /// rejected, as in data-encoding's `BASE32` and `BASE32HEX`.
    case invalidCharacter(byte: UInt8, atIndex: Int)

    /// An 8-character block has a number of `=` characters that no encoder
    /// produces (or is all padding). The index is that of the first `=` of
    /// the block's padding.
    case invalidPadding(atIndex: Int)

    /// The last character of a group has non-zero bits beyond the end of the
    /// data. RFC 4648 §3.5 says a strict decoder rejects this. The index is
    /// that character's position.
    case nonZeroTrailingBits(atIndex: Int)
}

extension Base32Error: CustomStringConvertible {
    /// A message in the style of data-encoding's `DecodeError` display.
    public var description: String {
        switch self {
        case .invalidLength(let p): return "invalid length at \(p)"
        case .invalidCharacter(_, let p): return "invalid symbol at \(p)"
        case .invalidPadding(let p): return "invalid padding length at \(p)"
        case .nonZeroTrailingBits(let p): return "non-zero trailing bits at \(p)"
        }
    }
}
