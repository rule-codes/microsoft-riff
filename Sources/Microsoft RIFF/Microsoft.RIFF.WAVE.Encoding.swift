extension Microsoft.RIFF.WAVE {
    @frozen public enum Encoding: Hashable, Sendable {
        case integer
        case float
        case other(UInt16)
    }
}

extension Microsoft.RIFF.WAVE.Encoding {
    public init(tag: UInt16) {
        switch tag {
        case 1: self = .integer
        case 3: self = .float
        default: self = .other(tag)
        }
    }

    public var tag: UInt16 {
        switch self {
        case .integer: 1
        case .float: 3
        case .other(let tag): tag
        }
    }
}
