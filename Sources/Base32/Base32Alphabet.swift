// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Internal: the two RFC 4648 Base32 alphabets and their decode tables.
struct Base32Alphabet: Sendable {
    let symbols: [UInt8]
    let values: [UInt8]  // 256 entries; 0xFF = not a symbol

    init(_ symbols: String) {
        self.symbols = Array(symbols.utf8)
        var values = [UInt8](repeating: 0xFF, count: 256)
        for (i, c) in self.symbols.enumerated() {
            values[Int(c)] = UInt8(i)
        }
        self.values = values
    }

    @inline(__always)
    func value(of byte: UInt8) -> UInt8? {
        let v = values[Int(byte)]
        return v == 0xFF ? nil : v
    }

    static let standard = Base32Alphabet("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567")
    static let hex = Base32Alphabet("0123456789ABCDEFGHIJKLMNOPQRSTUV")
}
