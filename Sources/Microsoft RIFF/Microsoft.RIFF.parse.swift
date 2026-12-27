internal import Binary
public import Byte

extension Microsoft.RIFF {
    public static func parse(_ bytes: [Byte]) throws(Error) -> Form {
        guard let signature = identifier(bytes.span) else { throw .truncated }
        guard signature == .riff else { throw .signature }
        guard let size = size(bytes.span.part(from: 4)), size >= 4, size <= bytes.count - 8,
            let type = identifier(bytes.span.part(from: 8))
        else { throw .truncated }
        var chunks: [Chunk] = []
        var rest = bytes.span.part(from: 12, count: Int(size) - 4)
        while !rest.isEmpty {
            guard let identifier = identifier(rest), let size = Self.size(rest.part(from: 4)),
                size <= rest.count - 8
            else { throw .truncated }
            let data = rest.part(from: 8, count: Int(size))
            chunks.append(Chunk(identifier, data.withUnsafeBufferPointer { unsafe Array($0) }))
            rest = rest.part(from: 8 + Int(size) + Int(size % 2))
        }
        return Form(type: type, chunks: chunks)
    }

    private static func identifier(_ bytes: borrowing Swift.Span<Byte>) -> Identifier? {
        guard bytes.count >= 4 else { return nil }
        return Identifier(bytes[0], bytes[1], bytes[2], bytes[3])
    }

    private static func size(_ bytes: borrowing Swift.Span<Byte>) -> UInt32? {
        UInt32(bytes.part(count: 4), endianness: .little)
    }
}
