extension Microsoft.RIFF.WAVE {
    @frozen public enum Error: Swift.Error, Hashable {
        case form
        case format
        case data
        case channels
        case count
        case bits
        case range
    }
}
