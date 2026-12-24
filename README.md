# highlighting

Use this package when source code is to be drawn the way an editor draws it, with each word coloured by the role it plays: on a page, in a slide, in a film.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/highlighting", branch: "main")`
- `.product(name: "Highlighting", package: "highlighting")`
- `.product(name: "Highlighting Swift", package: "highlighting")`, which needs `traits: ["Swift"]` on the `.package` line

## Products

- `Highlighting` (library)
- `Highlighting Swift` (library)

## Traits

- `Swift`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Highlighting

- `Highlighting` (enum)
- `Highlighting.Role` (enum)
- `Highlighting.Token` (struct)

### Highlighting_Swift

- `Highlighting.Swift` (enum)
- `Highlighting.Swift.File` (struct)
