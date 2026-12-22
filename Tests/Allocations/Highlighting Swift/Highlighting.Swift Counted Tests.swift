#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Highlighting_Swift
    import Testing

    extension Allocations {
        static let source = "let a = 1"
        static let shown = Highlighting.Swift.File(name: "a.swift", text: source)
        static let other = [Highlighting.Swift.File(name: "b.swift", text: "let b = 2")]

        @Test
        func `one line is two arrays, past swift-syntax's 15 for the parse and 6 for three spaces`() {
            Self.record("Highlighting.Swift.lines(of:)", expected: 23) {
                Benchmark.consume(Highlighting.Swift.lines(of: Self.source))
            }
        }

        @Test
        func `a project adds the parse of its other file, with no compiler run as the shown file is not in it`() {
            Self.record("Highlighting.Swift.lines(of:in:)", expected: 38) {
                Benchmark.consume(Highlighting.Swift.lines(of: Self.shown, in: Self.other))
            }
        }
    }
#endif
