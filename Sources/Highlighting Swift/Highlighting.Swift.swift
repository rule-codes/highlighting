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
            #else
                let references: [Reference.Position: Reference] = [:]
            #endif
            let classifier = Classifier(
                converter: references.isEmpty ? nil : SourceLocationConverter(fileName: shown.name, tree: tree),
                types: types,
                references: references
            )
            return lines(of: tree, by: classifier)
        }

        public static func lines(of source: String) -> [[Highlighting.Token]] {
            let tree = Parser.parse(source: source)
            var types: Set<String> = []
            insertTypes(declaredIn: tree, into: &types)
            return lines(of: tree, by: Classifier(converter: nil, types: types, references: [:]))
        }

        static func lines(of tree: SourceFileSyntax, by classifier: Classifier) -> [[Highlighting.Token]] {
            var lines: [[Highlighting.Token]] = [[]]
            for token in tree.tokens(viewMode: .sourceAccurate) {
                append(token.leadingTrivia, to: &lines)
                append(token.text, role: classifier.role(of: token), to: &lines)
                append(token.trailingTrivia, to: &lines)
            }
            return lines
        }

        static func append(_ trivia: Trivia, to lines: inout [[Highlighting.Token]]) {
            for piece in trivia.pieces {
                var text = ""
                piece.write(to: &text)
                switch piece {
                case .lineComment, .blockComment, .docLineComment, .docBlockComment: append(text, role: .comment, to: &lines)
                default: append(text, role: .plain, to: &lines)
                }
            }
        }

        static func append(_ text: String, role: Highlighting.Role, to lines: inout [[Highlighting.Token]]) {
            var rest = Substring(text)
            while let newline = rest.firstIndex(of: "\n") {
                appendToLast(String(rest[..<newline]), role: role, of: &lines)
                lines.append([])
                rest = rest[rest.index(after: newline)...]
            }
            appendToLast(String(rest), role: role, of: &lines)
        }

        static func appendToLast(_ text: String, role: Highlighting.Role, of lines: inout [[Highlighting.Token]]) {
            guard !text.isEmpty else { return }
            let last = lines.index(before: lines.endIndex)
            if lines[last].isEmpty { lines[last].reserveCapacity(16) }
            lines[last].append(Highlighting.Token(text: text, role: role))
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
            node.is(StructDeclSyntax.self) || node.is(ClassDeclSyntax.self) || node.is(EnumDeclSyntax.self) || node.is(ActorDeclSyntax.self)
                || node.is(ProtocolDeclSyntax.self) || node.is(TypeAliasDeclSyntax.self)
        }
    }
#endif
