# ietf-rfc-1123

An independent implementation of IETF RFC 1123. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need a host name checked against RFC 1123, the rules that let a label start with a digit, as in 123.example.com.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-1123", branch: "main")`
- `.product(name: "IETF RFC 1123", package: "ietf-rfc-1123")`
- `.product(name: "IETF RFC 1123 Foundation Integration", package: "ietf-rfc-1123")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 1123` (library)
- `IETF RFC 1123 Foundation Integration` (library)

## Traits

- `Coder`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_1123

- `IETF.RFC.1123` (enum)
- `IETF.RFC.1123.Domain` (struct)
- `IETF.RFC.1123.Domain.Coder` (struct)
- `IETF.RFC.1123.Domain.Coder.Failure` (typealias)
- `IETF.RFC.1123.Domain.Coder.Output` (typealias)
- `IETF.RFC.1123.Domain.Error` (enum)
- `IETF.RFC.1123.Domain.Label` (struct)
- `IETF.RFC.1123.Domain.Label.Coder` (struct)
- `IETF.RFC.1123.Domain.Label.Coder.Failure` (typealias)
- `IETF.RFC.1123.Domain.Label.Coder.Output` (typealias)
- `IETF.RFC.1123.Domain.Label.Error` (enum)
- `IETF.RFC.1123.Scan` (enum)
