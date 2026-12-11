extension Microsoft.RIFF.WAVE {
    @frozen public struct Format: Hashable, Sendable {
        public var encoding: Encoding
        public var channels: UInt16
        public var rate: UInt32
        public var bits: UInt16

        public init(encoding: Encoding, channels: UInt16, rate: UInt32, bits: UInt16) {
            self.encoding = encoding
            self.channels = channels
            self.rate = rate
            self.bits = bits
        }
    }
}

extension Microsoft.RIFF.WAVE.Format {
    public var alignment: UInt16 { channels &* ((bits &+ 7) / 8) }

    public var throughput: UInt32 { rate &* UInt32(alignment) }
}
