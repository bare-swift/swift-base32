# ``Base32``

Sendable, Foundation-free Base32 encoding and decoding for Swift 6: the RFC 4648 standard and extended-hex alphabets, padded and unpadded.

## Overview

```swift
import Base32

Base32.encode(Array("foobar".utf8))                        // "MZXW6YTBOI======"
Base32.encode(secret, variant: .standardNoPadding)         // TOTP-style secret
let bytes = try Base32.decode("CPNMUOJ1", variant: .hex)   // "fooba"
```

Decoding is strict. It rejects lowercase letters, malformed padding and non-zero trailing bits, and every error carries the same input position that the Rust `data-encoding` crate reports.

## Topics

### Encoding and decoding

- ``Base32/encode(_:variant:)``
- ``Base32/decode(_:variant:)``
- ``Base32/encodedLength(_:variant:)``
- ``Base32/Variant``

### Errors

- ``Base32Error``
