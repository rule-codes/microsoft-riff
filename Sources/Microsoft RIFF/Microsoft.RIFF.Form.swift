extension Microsoft.RIFF {
    @frozen public struct Form: Hashable, Sendable {
        public var type: Identifier
        public var chunks: [Chunk]

        public init(type: Identifier, chunks: [Chunk]) {
            self.type = type
            self.chunks = chunks
        }
    }
}

extension Microsoft.RIFF.Form {
    public func chunk(_ identifier: Microsoft.RIFF.Identifier) -> Microsoft.RIFF.Chunk? {
        chunks.first { $0.identifier == identifier }
    }
}
