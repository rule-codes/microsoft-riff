internal import Binary
public import Byte

extension Microsoft.RIFF.WAVE {
    private static let extensible: UInt16 = 0xFFFE

    public init(_ form: Microsoft.RIFF.Form) throws(Error) {
        guard form.type == .wave else { throw .form }
        guard let header = form.chunk(.format)?.data,
            var tag = Self.short(header[...]),
            let channels = Self.short(header.dropFirst(2)),
            let rate = UInt32(bytes: header.dropFirst(4).prefix(4), endianness: .little),
            let bits = Self.short(header.dropFirst(14))
        else { throw .format }
        guard let samples = form.chunk(.data)?.data else { throw .data }
        if tag == Self.extensible, let format = Self.short(header.dropFirst(24)) {
            tag = format
        }
        self.init(
            format: Format(
                encoding: Encoding(tag: tag),
                channels: channels,
                rate: rate,
                bits: bits
            ),
            data: samples
        )
    }

    public var form: Microsoft.RIFF.Form {
        var header: [Byte] = []
        header.reserveCapacity(18)
        format.encoding.tag.bytes(into: &header, endianness: .little)
        format.channels.bytes(into: &header, endianness: .little)
        format.rate.bytes(into: &header, endianness: .little)
        format.throughput.bytes(into: &header, endianness: .little)
        format.alignment.bytes(into: &header, endianness: .little)
        format.bits.bytes(into: &header, endianness: .little)
        guard format.encoding != .integer else {
            return Microsoft.RIFF.Form(type: .wave, chunks: [Microsoft.RIFF.Chunk(.format, header), Microsoft.RIFF.Chunk(.data, data)])
        }
        UInt16(0).bytes(into: &header, endianness: .little)
        let ticks = UInt32(truncatingIfNeeded: count).bytes(endianness: .little)
        return Microsoft.RIFF.Form(
            type: .wave,
            chunks: [Microsoft.RIFF.Chunk(.format, header), Microsoft.RIFF.Chunk(.fact, ticks), Microsoft.RIFF.Chunk(.data, data)]
        )
    }

    private static func short(_ bytes: ArraySlice<Byte>) -> UInt16? {
        UInt16(bytes: bytes.prefix(2), endianness: .little)
    }
}

extension Microsoft.RIFF.WAVE {
    public func serialize() throws(Microsoft.RIFF.Error) -> [Byte] {
        try Microsoft.RIFF.serialize(form)
    }
}
