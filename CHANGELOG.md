# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.1.0] - 2026-12-18

### Added
- `Base32.encode(_:variant:)` and `Base32.decode(_:variant:)` for RFC 4648 Base32, with four variants: `.standard`, `.standardNoPadding`, `.hex` and `.hexNoPadding`.
- `Base32.encodedLength(_:variant:)`.
- `Base32Error`, the single error enum. Its cases carry the same input positions as data-encoding's `DecodeError`.
- Padded decoding accepts concatenated padded blocks, as data-encoding does.
- Tests port data-encoding's `base32`, `base32hex` and `base32_error` cases, plus cross-check vectors and round trips.

### Limitations
- Strict alphabets only: no lowercase, Crockford, DNSSEC or DNSCurve variants yet. `swift-uuid`'s `ULID` already covers Crockford for ULIDs.
- No wrapping or ignored characters (data-encoding's `Specification` builder is not ported).
