# ietf-rfc-4648

Use this package when you need to turn bytes or integers into Base64, Base64url, Base32, Base32hex or hexadecimal text, or read such text back.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main")`
- `.product(name: "IETF RFC 4648", package: "ietf-rfc-4648")`
- `.product(name: "IETF RFC 4648 Foundation Integration", package: "ietf-rfc-4648")`

## Products

- `IETF RFC 4648` (library)
- `IETF RFC 4648 Foundation Integration` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_4648

- `IETF.RFC.4648` (enum)
- `IETF.RFC.4648.Base16` (enum)
- `IETF.RFC.4648.Base16.Encoder` (struct)
- `IETF.RFC.4648.Base16.Prefix` (enum)
- `IETF.RFC.4648.Base16.SpanWrapper` (struct)
- `IETF.RFC.4648.Base16.Width` (enum)
- `IETF.RFC.4648.Base16.Wrapper` (struct)
- `IETF.RFC.4648.Base32` (enum)
- `IETF.RFC.4648.Base32.Encoder` (struct)
- `IETF.RFC.4648.Base32.Hex` (enum)
- `IETF.RFC.4648.Base32.Hex.Encoder` (struct)
- `IETF.RFC.4648.Base32.Hex.SpanWrapper` (struct)
- `IETF.RFC.4648.Base32.Hex.Wrapper` (struct)
- `IETF.RFC.4648.Base32.SpanWrapper` (struct)
- `IETF.RFC.4648.Base32.Wrapper` (struct)
- `IETF.RFC.4648.Base64` (enum)
- `IETF.RFC.4648.Base64.Bytes` (struct)
- `IETF.RFC.4648.Base64.Bytes.Error` (enum)
- `IETF.RFC.4648.Base64.Encoder` (struct)
- `IETF.RFC.4648.Base64.SpanWrapper` (struct)
- `IETF.RFC.4648.Base64.URL` (enum)
- `IETF.RFC.4648.Base64.URL.Encoder` (struct)
- `IETF.RFC.4648.Base64.URL.SpanWrapper` (struct)
- `IETF.RFC.4648.Base64.URL.Wrapper` (struct)
- `IETF.RFC.4648.Base64.Wrapper` (struct)
- `IETF.RFC.4648.EncodingTable` (struct)
- `IETF.RFC.4648.EncodingTable.Sensitivity` (enum)
- `IETF.RFC.4648.Hex` (typealias)
- `IETF.RFC.4648.Padding` (enum)
- `IETF.RFC.4648.Strictness` (struct)

## Left out

- Ignoring every character outside the alphabet, a pad character before the end and excess pad characters (RFC 4648 section 3.3): allowed only where another specification says so. MIME does, and that belongs to `ietf-rfc-2045`.
- Reading `0` as `O` and `1` as `I` or `L` in Base32 (section 3.4): off by default in the RFC. It belongs to the specification or product that wants it.
- Which alphabet to choose (section 3.4), and that an encoding hides nothing and adds no entropy (section 12): advice that code cannot carry out.
- The C implementation (section 11): not normative.
