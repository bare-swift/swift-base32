// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

func hexBytes(_ hex: String) -> [UInt8] {
    let u = Array(hex.utf8)
    func nibble(_ c: UInt8) -> UInt8 { c <= 0x39 ? c - 0x30 : (c | 0x20) - 0x61 + 10 }
    return stride(from: 0, to: u.count, by: 2).map { nibble(u[$0]) << 4 | nibble(u[$0 + 1]) }
}

func stripPadding(_ s: String) -> String {
    String(s.utf8.prefix { $0 != UInt8(ascii: "=") }.map { Character(Unicode.Scalar($0)) })
}
