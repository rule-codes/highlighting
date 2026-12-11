#if Swift
    extension Highlighting.Swift {
        public struct File: Sendable, Hashable {
            public var name: String
            public var text: String

            public init(name: String, text: String) {
                self.name = name
                self.text = text
            }
        }
    }
#endif
