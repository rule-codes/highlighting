#if Swift
    import Foundation
    import Highlighting_Swift
    import Synchronization
    import Testing

    #if canImport(SwiftUI)
        let canResolveSwiftUI = true
    #else
        let canResolveSwiftUI = false
    #endif

    @Suite struct `Highlight Tests` {
        @Test(.enabled(if: canResolveSwiftUI))
        func `every word of Harbor's ContentView has the role Xcode 27.2 draws it in`() {
            let lines = Highlighting.Swift.lines(of: Harbor.content, in: Harbor.project)
            let words = lines.enumerated().flatMap { line in
                line.element.filter { $0.text.contains { !$0.isWhitespace } }.map { "\(line.offset + 1) \($0.text) \($0.role)" }
            }
            #expect(
                words == [
                    "1 import keyword", "1 SwiftUI plain",
                    "3 struct keyword", "3 ContentView declarationType", "3 : plain", "3 View systemType", "3 { plain",
                    "4 @ systemMember", "4 State systemMember", "4 private keyword", "4 var keyword", "4 tides declarationOther", "4 : plain",
                    "4 [ plain", "4 Tide projectType", "4 ] plain", "4 = plain", "4 [ plain", "4 ] plain",
                    "6 var keyword", "6 body declarationOther", "6 : plain", "6 some keyword", "6 View systemType", "6 { plain",
                    "7 List systemType", "7 ( plain", "7 tides projectMember", "7 ) plain", "7 { plain", "7 tide plain", "7 in keyword",
                    "8 TideRow projectType", "8 ( plain", "8 tide projectLabel", "8 : plain", "8 tide plain", "8 ) plain",
                    "9 } plain",
                    "10 . plain", "10 navigationTitle systemMember", "10 ( plain", "10 \" string", "10 Harbor string", "10 \" string", "10 ) plain",
                    "11 . plain", "11 task plain", "11 { plain", "11 tides projectMember", "11 = plain", "11 await keyword", "11 Tide projectType",
                    "11 . plain", "11 today projectMember", "11 ( plain", "11 ) plain", "11 } plain",
                    "12 } plain",
                    "13 } plain",
                ]
            )
        }

        @Test func `the lines keep every character of the file`() {
            let lines = Highlighting.Swift.lines(of: Harbor.content, in: Harbor.project)
            #expect(lines.map { $0.map(\.text).joined() }.joined(separator: "\n") == Harbor.content.text)
        }

        @Test func `source alone is highlighted from its syntax, with no compiler`() {
            let source = "// A tide.\nstruct Tide { let height = 2 }\nlet low = Tide().height.formatted(\"ebb\")"
            let lines = Highlighting.Swift.lines(of: source)
            #expect(lines.map { $0.map(\.text).joined() }.joined(separator: "\n") == source)
            let roles = Dictionary(lines.joined().map { ($0.text, $0.role) }, uniquingKeysWith: { first, _ in first })
            #expect(roles["// A tide."] == .comment)
            #expect(roles["struct"] == .keyword)
            #expect(roles["Tide"] == .declarationType)
            #expect(roles["2"] == .number)
            #expect(roles["ebb"] == .string)
            #expect(roles["formatted"] == .systemMember)
            #expect(roles["low"] == .declarationOther)
        }

        @Test(
            arguments: [
                ("struct Tide { var height = 2 }", "height", .declarationOther),
                ("let low = 2", "low", .declarationOther),
                ("func ebb() { let low = 2 }", "low", .plain),
                ("for low in tides {}", "low", .plain),
                ("struct Tide { var height: Int { if let low { 1 } else { 0 } } }", "low", .plain),
                ("let low: Tide\nstruct Tide {}", "Tide", .projectType),
                ("let low: Int", "Int", .systemType),
                ("@Tidal var low: Int\nstruct Tidal {}", "Tidal", .projectType),
                ("@State var low: Int", "State", .systemMember),
                ("let low = Tide()\nstruct Tide {}", "Tide", .projectType),
                ("let low = Text()", "Text", .systemType),
                ("let low = Tide(height: 2)\nstruct Tide {}", "height", .projectLabel),
                ("let low = Text(height: 2)", "height", .systemMember),
                ("let low = ebb(height: 2)", "height", .plain),
                ("let low = (height: 2)", "height", .plain),
            ] as [(source: String, word: String, role: Highlighting.Role)]
        )
        func `a word takes its role from where it stands and from the types the source declares`(source: String, word: String, role: Highlighting.Role) {
            #expect(Highlighting.Swift.lines(of: source).joined().first { $0.text == word }?.role == role)
        }

        @Test func `a type another file of the project declares is a project type`() {
            let shown = Highlighting.Swift.File(name: "Low.swift", text: "let low: Tide")
            let lines = Highlighting.Swift.lines(of: shown, in: [Highlighting.Swift.File(name: "Tide.swift", text: "struct Tide {}")])
            #expect(lines.joined().first { $0.text == "Tide" }?.role == .projectType)
        }

        @Test func `a comment over several lines is a comment on each`() {
            #expect(
                Highlighting.Swift.lines(of: "/* ebb\nflow */") == [
                    [Highlighting.Token(text: "/* ebb", role: .comment)],
                    [Highlighting.Token(text: "flow */", role: .comment)],
                ]
            )
        }

        @Test func `a struct, class, enum, actor, protocol and typealias colour their name as a declared type, and nothing else does`() {
            let cases: [(source: String, declares: Bool)] = [
                ("struct A {}", true),
                ("class A {}", true),
                ("enum A {}", true),
                ("actor A {}", true),
                ("protocol A {}", true),
                ("typealias A = Int", true),
                ("extension A {}", false),
                ("associatedtype A", false),
                ("func A() {}", false),
                ("macro A() = #externalMacro(module: \"m\", type: \"t\")", false),
            ]
            for (source, declares) in cases {
                let role = Highlighting.Swift.lines(of: source).joined().first { $0.text == "A" }?.role
                #expect((role == .declarationType) == declares, "\(source) has the role \(String(describing: role))")
            }
        }
    }

    @MainActor @Suite struct `Resolution Tests` {
        @Test func `resolving references waits for the compiler without running the main run loop`() {
            let ran = Flag()
            RunLoop.main.perform { ran.value.store(true, ordering: .relaxed) }
            _ = Highlighting.Swift.lines(of: Harbor.content, in: Harbor.project)
            let ranDuringResolution = ran.value.load(ordering: .relaxed)
            #expect(!ranDuringResolution)
        }

        final class Flag: Sendable {
            let value = Atomic(false)
        }
    }
#endif
