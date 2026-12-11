public import Byte

extension Microsoft.RIFF {
    @frozen public struct WAVE: Hashable, Sendable {
        public var format: Format
        public var data: [Byte]

        public init(format: Format, data: [Byte]) {
            self.format = format
            self.data = data
        }
    }
}

extension Microsoft.RIFF.WAVE {
    public var count: Int {
        let alignment = Int(format.alignment)
        return alignment == 0 ? 0 : data.count / alignment
    }
}
