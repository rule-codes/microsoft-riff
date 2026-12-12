internal import Binary
public import Byte

extension Microsoft.RIFF {
    public static func serialize<Output>(
        _ form: Form,
        into output: inout Output
    ) throws(Error) where Output: RangeReplaceableCollection, Output.Element == Byte {
        var length = 4
        for chunk in form.chunks {
            guard chunk.data.count <= Int(UInt32.max) else { throw .size }
            length += 8 + chunk.data.count + chunk.data.count % 2
            guard length <= Int(UInt32.max) else { throw .size }
        }
        output.reserveCapacity(output.count + 8 + length)
        append(Identifier.riff, to: &output)
        UInt32(length).bytes(into: &output, endianness: .little)
        append(form.type, to: &output)
        for chunk in form.chunks {
            append(chunk.identifier, to: &output)
            UInt32(chunk.data.count).bytes(into: &output, endianness: .little)
            output.append(contentsOf: chunk.data)
            if chunk.data.count % 2 == 1 {
                output.append(Byte(bitPattern: 0))
            }
        }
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
