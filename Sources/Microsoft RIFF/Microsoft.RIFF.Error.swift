extension Microsoft.RIFF {
    @frozen public enum Error: Swift.Error, Hashable, Sendable {
        case signature
        case truncated
        case size
    }
}
