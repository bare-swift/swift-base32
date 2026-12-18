# swift-base32

Sendable, Foundation-free Base32 encoding and decoding for Swift 6: RFC 4648 §6 (`A-Z2-7`) and §7 extended hex (`0-9A-V`), padded and unpadded.

Part of the [bare-swift](https://github.com/bare-swift) ecosystem.

## Install

```swift
.package(url: "https://github.com/bare-swift/swift-base32.git", from: "0.1.0")
```

```swift
.product(name: "Base32", package: "swift-base32")
```

## Usage

```swift
import Base32

Base32.encode(Array("foobar".utf8))                            // "MZXW6YTBOI======"
Base32.encode(Array("foobar".utf8), variant: .standardNoPadding) // "MZXW6YTBOI"
Base32.encode(Array("foobar".utf8), variant: .hex)              // "CPNMUOJ1E8======"

let bytes = try Base32.decode("MZXW6YQ=")                       // "foob"

do {
    _ = try Base32.decode("MB======")
} catch {
    print(error)                                                // non-zero trailing bits at 1
}
```

Decoding is strict, like data-encoding's predefined encodings: lowercase input, bad padding and non-zero trailing bits are errors. For user-typed secrets, uppercase the string and strip spaces before decoding.

## Documentation

Full DocC documentation: <https://bare-swift.github.io/swift-base32/>

## Source

Translated from the Base32 encodings of the Rust crate [`data-encoding`](https://crates.io/crates/data-encoding), including its error positions. See [NOTICE](NOTICE).

## License

Apache License 2.0 with LLVM exceptions. See [LICENSE](LICENSE).
