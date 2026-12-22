extension Microsoft.RIFF {
    @frozen public enum Error: Swift.Error, Hashable {
        case signature
        case truncated
        case size
    }
}
