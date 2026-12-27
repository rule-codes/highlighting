#if Swift
    import SwiftParser
    import SwiftSyntax
    import Testing

    @testable import Highlighting_Swift

    @Suite struct `Highlighting.Swift.Classifier Tests` {
        @Test func `a resolved reference takes its role from where its declaration is`() {
            let source = "a(b, c, d, E, F)"
            let tree = Parser.parse(source: source)
            let kinds: [Int: Highlighting.Swift.Reference.Kind] = [
                1: .project, 3: .local, 6: .system(emitted: false), 9: .system(emitted: true), 12: .system(emitted: false), 15: .project,
            ]
            let classifier = Highlighting.Swift.Classifier(
                converter: SourceLocationConverter(fileName: "a.swift", tree: tree),
                types: [],
                references: Dictionary(
                    uniqueKeysWithValues: kinds.map { column, kind in
                        (Highlighting.Swift.Reference.Position(line: 1, column: column), Highlighting.Swift.Reference(kind: kind))
                    }
                )
            )
            let roles = Highlighting.Swift.lines(of: tree, by: classifier).joined()
                .filter { ["a", "b", "c", "d", "E", "F"].contains($0.text) }
                .map(\.role)
            #expect(roles == [.projectMember, .plain, .systemMember, .plain, .systemType, .projectType])
        }

        @Test func `an at sign or a name that stands in no source is plain`() {
            let classifier = Highlighting.Swift.Classifier(converter: nil, types: ["Tide"], references: [:])
            #expect(classifier.role(of: .atSignToken()) == .plain)
            #expect(classifier.role(of: .identifier("Tide")) == .plain)
        }
    }
#endif
