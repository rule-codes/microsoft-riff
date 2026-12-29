# microsoft-riff

Not affiliated with or endorsed by Microsoft.

Use this package to read or write a .wav file, or any other file in the Resource Interchange File Format, as bytes.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/microsoft-riff", branch: "main")`
- `.product(name: "Microsoft RIFF", package: "microsoft-riff")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Microsoft RIFF` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Microsoft_RIFF

- `Microsoft.RIFF` (enum)
- `Microsoft.RIFF.Chunk` (struct)
- `Microsoft.RIFF.Error` (enum)
- `Microsoft.RIFF.Form` (struct)
- `Microsoft.RIFF.Identifier` (struct)
- `Microsoft.RIFF.WAVE` (struct)
- `Microsoft.RIFF.WAVE.Encoding` (enum)
- `Microsoft.RIFF.WAVE.Error` (enum)
- `Microsoft.RIFF.WAVE.Format` (struct)
