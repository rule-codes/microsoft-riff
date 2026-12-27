internal import Binary
internal import Byte

extension Microsoft.RIFF.WAVE {
    public init(rate: UInt32, channels: UInt16, integers: [Int16]) throws(Error) {
        guard channels > 0 else { throw .channels }
        guard integers.count % Int(channels) == 0 else { throw .count }
        var data: [Byte] = []
        data.reserveCapacity(integers.count * 2)
        for sample in integers {
            sample.bytes(into: &data, endianness: .little)
        }
        self.init(format: Format(encoding: .integer, channels: channels, rate: rate, bits: 16), data: data)
    }

    public init(rate: UInt32, channels: UInt16, floats: [Float]) throws(Error) {
        guard channels > 0 else { throw .channels }
        guard floats.count % Int(channels) == 0 else { throw .count }
        var data: [Byte] = []
        data.reserveCapacity(floats.count * 4)
        for sample in floats {
            sample.bitPattern.bytes(into: &data, endianness: .little)
        }
        self.init(format: Format(encoding: .float, channels: channels, rate: rate, bits: 32), data: data)
    }

    public init(rate: UInt32, channels: UInt16, bits: UInt16, wholes: [Int32]) throws(Error) {
        guard channels > 0 else { throw .channels }
        guard (1...32).contains(bits) else { throw .bits }
        guard wholes.count % Int(channels) == 0 else { throw .count }
        let width = Int(bits + 7) / 8
        let shift = 32 - width * 8
        var data: [Byte] = []
        data.reserveCapacity(wholes.count * width)
        for sample in wholes {
            var pattern = UInt32(bitPattern: sample)
            guard Int32(bitPattern: pattern << shift) >> shift == sample else { throw .range }
            if width == 1 { pattern ^= 0x80 }
            for _ in 0..<width {
                data.append(Byte(bitPattern: UInt8(truncatingIfNeeded: pattern)))
                pattern >>= 8
            }
        }
        self.init(format: Format(encoding: .integer, channels: channels, rate: rate, bits: bits), data: data)
    }

    public init(rate: UInt32, channels: UInt16, doubles: [Double]) throws(Error) {
        guard channels > 0 else { throw .channels }
        guard doubles.count % Int(channels) == 0 else { throw .count }
        var data: [Byte] = []
        data.reserveCapacity(doubles.count * 8)
        for sample in doubles {
            sample.bitPattern.bytes(into: &data, endianness: .little)
        }
        self.init(format: Format(encoding: .float, channels: channels, rate: rate, bits: 64), data: data)
    }

    public var integers: [Int16]? {
        guard format.encoding == .integer, format.bits == 16 else { return nil }
        return samples(of: 2) { Int16($0, endianness: .little) }
    }

    public var floats: [Float]? {
        guard format.encoding == .float, format.bits == 32 else { return nil }
        return samples(of: 4) { UInt32($0, endianness: .little).map(Float.init(bitPattern:)) }
    }

    public var wholes: [Int32]? {
        guard format.encoding == .integer, (1...32).contains(format.bits) else { return nil }
        let width = Int(format.bits + 7) / 8
        let shift = 32 - width * 8
        let middle: UInt32 = width == 1 ? 1 << 31 : 0
        return samples(of: width) { bytes in
            guard bytes.count == width else { return nil }
            var pattern: UInt32 = 0
            for index in bytes.indices { pattern = pattern >> 8 | UInt32(bytes[index].bitPattern) << 24 }
            return Int32(bitPattern: pattern ^ middle) >> shift
        }
    }

    public var doubles: [Double]? {
        guard format.encoding == .float, format.bits == 64 else { return nil }
        return samples(of: 8) { UInt64($0, endianness: .little).map(Double.init(bitPattern:)) }
    }

    @inline(__always)
    private func samples<Sample>(of width: Int, _ read: (borrowing Swift.Span<Byte>) -> Sample?) -> [Sample] {
        var samples: [Sample] = []
        samples.reserveCapacity(data.count / width)
        var rest = data.span
        while let sample = read(rest.part(count: width)) {
            samples.append(sample)
            rest = rest.part(from: width)
        }
        return samples
    }
}
