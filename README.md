# ietf-rfc-4648

An independent implementation of IETF RFC 4648. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need to turn bytes or integers into Base64, Base64url, Base32, Base32hex or hexadecimal text, or read such text back.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main")`
- `.product(name: "IETF RFC 4648", package: "ietf-rfc-4648")`
- `.product(name: "IETF RFC 4648 Foundation Integration", package: "ietf-rfc-4648")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 4648` (library)
- `IETF RFC 4648 Foundation Integration` (library)

## Traits

- `Coder`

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
- `IETF.RFC.4648.Base64.Bytes.Error` (typealias)
- `IETF.RFC.4648.Base64.Encoder` (struct)
- `IETF.RFC.4648.Base64.SpanWrapper` (struct)
- `IETF.RFC.4648.Base64.URL` (enum)
- `IETF.RFC.4648.Base64.URL.Bytes` (struct)
- `IETF.RFC.4648.Base64.URL.Bytes.Error` (typealias)
- `IETF.RFC.4648.Base64.URL.Encoder` (struct)
- `IETF.RFC.4648.Base64.URL.SpanWrapper` (struct)
- `IETF.RFC.4648.Base64.URL.Unpadded` (struct)
- `IETF.RFC.4648.Base64.URL.Unpadded.Error` (typealias)
- `IETF.RFC.4648.Base64.URL.Wrapper` (struct)
- `IETF.RFC.4648.Base64.Wrapper` (struct)
- `IETF.RFC.4648.Error` (typealias)
- `IETF.RFC.4648.Hex` (typealias)
- `IETF.RFC.4648.Padding` (enum)
- `IETF.RFC.4648.Padding.Requirement` (enum)
- `IETF.RFC.4648.Strictness` (struct)

## Left out

- Section 1: advice that code cannot carry out. It says why the document exists and asks nothing of a program.
- Section 2: advice that code cannot carry out. It says how a reader takes words such as MUST in the text.
- Section 3: advice that code cannot carry out. One sentence that introduces sections 3.1 to 3.5, which hold the requirements.
- Section 11: advice that code cannot carry out. It links to an implementation in C, and says itself that this code is not normative.
- Section 13: advice that code cannot carry out. It lists what changed since RFC 3548. What was added stands in sections 7, 9, 10 and 12.
- Section 15: advice that code cannot carry out. It is the licence of the text of the document.
