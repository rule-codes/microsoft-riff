internal import Binary
public import Byte

extension Microsoft.RIFF {
    public static func serialize<Output>(
        _ form: Form,
        into output: inout Output
    ) throws(Error) where Output: RangeReplaceableCollection, Output.Element == Byte {
        guard let length = length(of: form) else { throw .size }
        output.reserveCapacity(Int(clamping: UInt64(output.count) + 8 + UInt64(length)))
        append(Identifier.riff, to: &output)
        length.bytes(into: &output, endianness: .little)
        append(form.type, to: &output)
        for chunk in form.chunks {
            append(chunk.identifier, to: &output)
            UInt32(truncatingIfNeeded: chunk.data.count).bytes(into: &output, endianness: .little)
            output.append(contentsOf: chunk.data)
            if chunk.data.count % 2 == 1 {
                output.append(Byte(bitPattern: 0))
            }
        }
    }

    private static func length(of form: Form) -> UInt32? {
        var length: UInt64 = 4
        for chunk in form.chunks {
            let count = UInt64(chunk.data.count)
            length &+= 8 &+ count &+ count % 2
        }
        return UInt32(exactly: length)
    }

    private static func append<Output>(
        _ identifier: Identifier,
        to output: inout Output
    ) where Output: RangeReplaceableCollection, Output.Element == Byte {
        output.append(identifier.first)
        output.append(identifier.second)
        output.append(identifier.third)
        output.append(identifier.fourth)
    }

    public static func serialize(_ form: Form) throws(Error) -> [Byte] {
        var output: [Byte] = []
        try serialize(form, into: &output)
        return output
    }
}
