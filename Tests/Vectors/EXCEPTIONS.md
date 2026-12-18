# Test-parity exceptions

Per [RFC-0002](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0002-test-parity-policy.md), this file documents why some upstream test cases are not ported.

## Source: `data-encoding` (Rust crate), `lib/tests/lib.rs`

Ported, in `Tests/Base32Tests/UpstreamTests.swift`:

- `base32`, `base32hex` (each also checked unpadded)
- `base32_error` (all six cases, with identical positions)

Not ported:

- `base2`, `base4`, `base8`, `hexlower`, `hexupper`, `base64*`: other bases, covered by `swift-hex` and `swift-base64`.
- `base32_dnscurve` and the DNSSEC encoding: little-endian and lowercase variants that this package does not offer in v0.1.
- `Specification`-builder tests (`round_trip`, `is_canonical`, wrap, ignore and translate tests, and their error messages): the builder is not ported. This package exposes four fixed encodings.

## Additional vectors

`SpecTests.swift` adds cross-check vectors produced by CPython's `base64.b32encode` / `b32hexencode`, and error-position cases checked against a reference implementation of data-encoding's `decode_pad_mut` / `decode_base_mut` logic.

## Refresh

- `data-encoding`: 2.6.0 (tests from the `ia0/data-encoding` main branch), 2026-12-18
