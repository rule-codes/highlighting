#if Swift
    import SwiftSyntax

    extension Highlighting.Swift {
        struct Lines {
            var ended: [[Highlighting.Token]] = []
            var last: [Highlighting.Token] = []
        }
    }

    extension Highlighting.Swift.Lines {
        mutating func append(_ trivia: Trivia) {
            for piece in trivia.pieces {
                var text = ""
                piece.write(to: &text)
                switch piece {
                case .lineComment, .blockComment, .docLineComment, .docBlockComment: append(text, role: .comment)
                default: append(text, role: .plain)
                }
            }
        }

        mutating func append(_ text: String, role: Highlighting.Role) {
            var rest = Substring(text)
            while let newline = rest.firstIndex(of: "\n") {
                appendToLast(String(rest[..<newline]), role: role)
                ended.append(last)
                last = []
                rest = rest[rest.index(after: newline)...]
            }
            appendToLast(String(rest), role: role)
        }

        mutating func appendToLast(_ text: String, role: Highlighting.Role) {
            guard !text.isEmpty else { return }
            if last.isEmpty { last.reserveCapacity(16) }
            last.append(Highlighting.Token(text: text, role: role))
        }
    }
#endif
