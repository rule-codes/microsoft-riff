public import Byte

extension Microsoft.RIFF {
    @frozen public struct Identifier: Hashable, Sendable {
        public let first: Byte
        public let second: Byte
        public let third: Byte
        public let fourth: Byte

        public init(_ first: Byte, _ second: Byte, _ third: Byte, _ fourth: Byte) {
            self.first = first
            self.second = second
            self.third = third
            self.fourth = fourth
        }
    }
}

extension Microsoft.RIFF.Identifier {
    public init?(_ text: String) {
        let utf8 = text.utf8
        guard utf8.count == 4 else { return nil }
        var index = utf8.startIndex
        let first = Byte(bitPattern: utf8[index])
        utf8.formIndex(after: &index)
        let second = Byte(bitPattern: utf8[index])
        utf8.formIndex(after: &index)
        let third = Byte(bitPattern: utf8[index])
        utf8.formIndex(after: &index)
        self.init(first, second, third, Byte(bitPattern: utf8[index]))
    }

    public var bytes: [Byte] { [first, second, third, fourth] }

    private init(codes first: UInt8, _ second: UInt8, _ third: UInt8, _ fourth: UInt8) {
        self.init(Byte(bitPattern: first), Byte(bitPattern: second), Byte(bitPattern: third), Byte(bitPattern: fourth))
    }

    public static let riff = Microsoft.RIFF.Identifier(codes: 0x52, 0x49, 0x46, 0x46)
    public static let wave = Microsoft.RIFF.Identifier(codes: 0x57, 0x41, 0x56, 0x45)
    public static let format = Microsoft.RIFF.Identifier(codes: 0x66, 0x6D, 0x74, 0x20)
    public static let fact = Microsoft.RIFF.Identifier(codes: 0x66, 0x61, 0x63, 0x74)
    public static let data = Microsoft.RIFF.Identifier(codes: 0x64, 0x61, 0x74, 0x61)
}

extension Microsoft.RIFF.Identifier: CustomStringConvertible {
    public var description: String { String(decoding: bytes, as: UTF8.self) }
}
