#if Swift
    import SwiftParser
    import SwiftSyntax

    extension Highlighting {
        public enum Swift {}
    }

    extension Highlighting.Swift {
        public static func lines(of shown: File, in project: [File]) -> [[Highlighting.Token]] {
            let tree = Parser.parse(source: shown.text)
            var types: Set<String> = []
            for file in project {
                insertTypes(declaredIn: file.text == shown.text ? tree : Parser.parse(source: file.text), into: &types)
            }
            #if os(macOS)
                let references = Reference.resolve(shown, in: project)
                let classifier = Classifier(
                    converter: references.isEmpty ? nil : SourceLocationConverter(fileName: shown.name, tree: tree),
                    types: types,
                    references: references
                )
            #else
                let classifier = Classifier(converter: nil, types: types, references: [:])
            #endif
            return lines(of: tree, by: classifier)
        }

        public static func lines(of source: String) -> [[Highlighting.Token]] {
            let tree = Parser.parse(source: source)
            var types: Set<String> = []
            insertTypes(declaredIn: tree, into: &types)
            return lines(of: tree, by: Classifier(converter: nil, types: types, references: [:]))
        }

        static func lines(of tree: SourceFileSyntax, by classifier: Classifier) -> [[Highlighting.Token]] {
            var lines = Lines()
            for token in tree.tokens(viewMode: .sourceAccurate) {
                lines.append(token.leadingTrivia)
                lines.append(token.text, role: classifier.role(of: token))
                lines.append(token.trailingTrivia)
            }
            lines.ended.append(lines.last)
            return lines.ended
        }

        static func insertTypes(declaredIn tree: SourceFileSyntax, into types: inout Set<String>) {
            for token in tree.tokens(viewMode: .sourceAccurate) {
                guard let parent = token.parent, declaresType(parent), identifies(token.tokenKind) else { continue }
                types.insert(token.text)
            }
        }

        static func identifies(_ kind: TokenKind) -> Bool {
            if case .identifier = kind { true } else { false }
        }

        static func declaresType(_ node: Syntax) -> Bool {
            let namedGroup = node.asProtocol((any DeclGroupSyntax).self) != nil && node.asProtocol((any NamedDeclSyntax).self) != nil
            return namedGroup || node.is(TypeAliasDeclSyntax.self)
        }
    }
#endif
