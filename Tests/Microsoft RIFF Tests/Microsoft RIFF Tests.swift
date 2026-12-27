import Byte
import Microsoft_RIFF
import Testing

enum `Microsoft RIFF Tests` {}

extension `Microsoft RIFF Tests` {
    fileprivate static func bytes(_ values: [UInt8]) -> [Byte] { values.map(Byte.init(bitPattern:)) }

    fileprivate static func identifier(_ text: String) -> Microsoft.RIFF.Identifier {
        guard let identifier = Microsoft.RIFF.Identifier(text) else {
            preconditionFailure("A test identifier is four bytes")
        }
        return identifier
    }

    fileprivate static let canonical: [UInt8] = [
        0x52, 0x49, 0x46, 0x46, 40, 0, 0, 0, 0x57, 0x41, 0x56, 0x45,
        0x66, 0x6D, 0x74, 0x20, 16, 0, 0, 0, 1, 0, 1, 0, 0x40, 0x1F, 0, 0, 0x80, 0x3E, 0, 0, 2, 0, 16, 0,
        0x64, 0x61, 0x74, 0x61, 4, 0, 0, 0, 1, 0, 0xFE, 0xFF,
    ]
}

extension `Microsoft RIFF Tests` {
    @Suite
    struct Container {
        @Test
        func `An identifier is exactly four bytes`() throws {
            #expect(Microsoft.RIFF.Identifier("WAVE") == .wave)
            #expect(Microsoft.RIFF.Identifier("fmt ") == .format)
            #expect(Microsoft.RIFF.Identifier("data") == .data)
            #expect(Microsoft.RIFF.Identifier("RIFF") == .riff)
            #expect(Microsoft.RIFF.Identifier("fact") == .fact)
            #expect(Microsoft.RIFF.Identifier("fmt") == nil)
            #expect(Microsoft.RIFF.Identifier("waves") == nil)
            #expect(Microsoft.RIFF.Identifier.format.description == "fmt ")
        }

        @Test
        func `A form is written as its type and its chunks, each padded to an even length`() throws {
            let form = Microsoft.RIFF.Form(
                type: `Microsoft RIFF Tests`.identifier("TEST"),
                chunks: [
                    Microsoft.RIFF.Chunk(`Microsoft RIFF Tests`.identifier("odd "), `Microsoft RIFF Tests`.bytes([1, 2, 3])),
                    Microsoft.RIFF.Chunk(`Microsoft RIFF Tests`.identifier("even"), `Microsoft RIFF Tests`.bytes([4, 5])),
                ]
            )
            let expected: [UInt8] = [
                0x52, 0x49, 0x46, 0x46, 26, 0, 0, 0, 0x54, 0x45, 0x53, 0x54,
                0x6F, 0x64, 0x64, 0x20, 3, 0, 0, 0, 1, 2, 3, 0,
                0x65, 0x76, 0x65, 0x6E, 2, 0, 0, 0, 4, 5,
            ]
            #expect(try Microsoft.RIFF.serialize(form) == `Microsoft RIFF Tests`.bytes(expected))
        }

        @Test
        func `Reading what was written gives the form back`() throws {
            let forms = [
                Microsoft.RIFF.Form(type: .wave, chunks: []),
                Microsoft.RIFF.Form(type: .wave, chunks: [Microsoft.RIFF.Chunk(.data, [])]),
                Microsoft.RIFF.Form(
                    type: `Microsoft RIFF Tests`.identifier("TEST"),
                    chunks: (0..<7).map { Microsoft.RIFF.Chunk(.data, `Microsoft RIFF Tests`.bytes((0..<$0).map { UInt8($0 * 37 % 251) })) }
                ),
            ]
            for form in forms {
                #expect(try Microsoft.RIFF.parse(Microsoft.RIFF.serialize(form)) == form)
            }
        }

        @Test
        func `Bytes after the announced end and a missing last padding byte are ignored`() throws {
            let form = Microsoft.RIFF.Form(type: .wave, chunks: [Microsoft.RIFF.Chunk(.data, `Microsoft RIFF Tests`.bytes([1, 2, 3]))])
            let written = try Microsoft.RIFF.serialize(form)
            #expect(try Microsoft.RIFF.parse(written + `Microsoft RIFF Tests`.bytes([9, 9, 9])) == form)
            var short = Array(written.dropLast())
            short[4] = Byte(bitPattern: 15)
            #expect(try Microsoft.RIFF.parse(short) == form)
        }

        @Test
        func `Bytes that are not a form, or end too soon, are refused`() throws {
            let written = try Microsoft.RIFF.serialize(Microsoft.RIFF.Form(type: .wave, chunks: [Microsoft.RIFF.Chunk(.data, `Microsoft RIFF Tests`.bytes([1, 2, 3, 4]))]))
            #expect(throws: Microsoft.RIFF.Error.truncated) { try Microsoft.RIFF.parse([]) }
            #expect(throws: Microsoft.RIFF.Error.signature) { try Microsoft.RIFF.parse(`Microsoft RIFF Tests`.bytes([0x52, 0x49, 0x46, 0x58, 4, 0, 0, 0, 1, 2, 3, 4])) }
            #expect(throws: Microsoft.RIFF.Error.truncated) { try Microsoft.RIFF.parse(Array(written.prefix(10))) }
            #expect(throws: Microsoft.RIFF.Error.truncated) { try Microsoft.RIFF.parse(Array(written.dropLast(2))) }
            var long = written
            long[16] = Byte(bitPattern: 5)
            #expect(throws: Microsoft.RIFF.Error.truncated) { try Microsoft.RIFF.parse(long) }
            #expect(throws: Microsoft.RIFF.Error.truncated) { try Microsoft.RIFF.parse(Array(written.prefix(3))) }
            #expect(throws: Microsoft.RIFF.Error.signature) { try Microsoft.RIFF.parse(`Microsoft RIFF Tests`.bytes([1, 2, 3, 4])) }
            #expect(throws: Microsoft.RIFF.Error.truncated) { try Microsoft.RIFF.parse(Array(written.prefix(4))) }
        }

        @Test
        func `Bytes left at the end that are too few for a chunk's head are refused`() throws {
            let written = try Microsoft.RIFF.serialize(Microsoft.RIFF.Form(type: .wave, chunks: []))
            for extra in 1...7 {
                var bytes = written + [Byte](repeating: Byte(bitPattern: 0x20), count: extra)
                bytes[4] = Byte(bitPattern: UInt8(4 + extra))
                #expect(throws: Microsoft.RIFF.Error.truncated) { try Microsoft.RIFF.parse(bytes) }
            }
        }

        @Test
        func `A form too large for its 32-bit size is refused before a byte is written`() {
            let chunk = Microsoft.RIFF.Chunk(.data, [Byte](repeating: Byte(bitPattern: 0), count: 1 << 24))
            var output = `Microsoft RIFF Tests`.bytes([7])
            #expect(throws: Microsoft.RIFF.Error.size) {
                try Microsoft.RIFF.serialize(Microsoft.RIFF.Form(type: .wave, chunks: Array(repeating: chunk, count: 256)), into: &output)
            }
            #expect(output == `Microsoft RIFF Tests`.bytes([7]))
        }
    }

    @Suite
    struct Sound {
        @Test
        func `Sixteen-bit samples are written as the canonical file, byte for byte`() throws {
            let wave = try Microsoft.RIFF.WAVE(rate: 8000, channels: 1, integers: [1, -2])
            #expect(try wave.serialize() == `Microsoft RIFF Tests`.bytes(`Microsoft RIFF Tests`.canonical))
            #expect(wave.format.alignment == 2 && wave.format.throughput == 16000 && wave.count == 2)
        }

        @Test
        func `Reading the canonical file gives its format and samples`() throws {
            let wave = try Microsoft.RIFF.WAVE(Microsoft.RIFF.parse(`Microsoft RIFF Tests`.bytes(`Microsoft RIFF Tests`.canonical)))
            #expect(wave.format == Microsoft.RIFF.WAVE.Format(encoding: .integer, channels: 1, rate: 8000, bits: 16))
            #expect(wave.integers == [1, -2])
            #expect(wave.floats == nil)
        }

        @Test
        func `Floating-point samples carry a fact chunk with the number of ticks`() throws {
            let wave = try Microsoft.RIFF.WAVE(rate: 48000, channels: 2, floats: [0, 1, -1, 0.5, 0.25, -0.125])
            let form = wave.form
            #expect(form.chunks.map(\.identifier) == [.format, .fact, .data])
            #expect(form.chunks[0].data.count == 18)
            #expect(form.chunks[1].data == `Microsoft RIFF Tests`.bytes([3, 0, 0, 0]))
            #expect(Array(form.chunks[2].data[4..<8]) == `Microsoft RIFF Tests`.bytes([0, 0, 0x80, 0x3F]))
            #expect(wave.format.alignment == 8 && wave.format.throughput == 384_000 && wave.count == 3)
        }

        @Test
        func `Reading what was written gives the sound back`() throws {
            let integers = try Microsoft.RIFF.WAVE(rate: 44100, channels: 2, integers: [0, 1, -1, .max, .min, 12345])
            let floats = try Microsoft.RIFF.WAVE(rate: 48000, channels: 1, floats: [0, 1, -1, 0.1, -.leastNonzeroMagnitude, .infinity])
            for wave in [integers, floats] {
                #expect(try Microsoft.RIFF.WAVE(Microsoft.RIFF.parse(wave.serialize())) == wave)
            }
            #expect(integers.integers == [0, 1, -1, .max, .min, 12345])
            #expect(floats.floats == [0, 1, -1, 0.1, -.leastNonzeroMagnitude, .infinity])
            #expect(integers.floats == nil && floats.integers == nil)
        }

        @Test
        func `An extensible format is read as the encoding its sub-format names`() throws {
            var header: [UInt8] = [0xFE, 0xFF, 2, 0, 0x80, 0xBB, 0, 0, 0, 0xDC, 0x05, 0, 8, 0, 32, 0, 22, 0, 32, 0, 3, 0, 0, 0]
            header += [3, 0, 0, 0, 0, 0, 0x10, 0, 0x80, 0, 0, 0xAA, 0, 0x38, 0x9B, 0x71]
            let form = Microsoft.RIFF.Form(
                type: .wave,
                chunks: [Microsoft.RIFF.Chunk(.format, `Microsoft RIFF Tests`.bytes(header)), Microsoft.RIFF.Chunk(.data, `Microsoft RIFF Tests`.bytes([0, 0, 0x80, 0x3F, 0, 0, 0, 0]))]
            )
            let wave = try Microsoft.RIFF.WAVE(form)
            #expect(wave.format == Microsoft.RIFF.WAVE.Format(encoding: .float, channels: 2, rate: 48000, bits: 32))
            #expect(wave.floats == [1, 0])
        }

        @Test
        func `A form that is not a sound, or lacks its format or its data, is refused`() throws {
            let wave = try Microsoft.RIFF.WAVE(rate: 8000, channels: 1, integers: [1, -2])
            var form = wave.form
            form.type = `Microsoft RIFF Tests`.identifier("AVI ")
            #expect(throws: Microsoft.RIFF.WAVE.Error.form) { try Microsoft.RIFF.WAVE(form) }
            #expect(throws: Microsoft.RIFF.WAVE.Error.format) { try Microsoft.RIFF.WAVE(Microsoft.RIFF.Form(type: .wave, chunks: [wave.form.chunks[1]])) }
            #expect(throws: Microsoft.RIFF.WAVE.Error.format) {
                try Microsoft.RIFF.WAVE(Microsoft.RIFF.Form(type: .wave, chunks: [Microsoft.RIFF.Chunk(.format, `Microsoft RIFF Tests`.bytes([1, 0, 1, 0])), wave.form.chunks[1]]))
            }
            let short = Array(wave.form.chunks[0].data.prefix(15))
            #expect(throws: Microsoft.RIFF.WAVE.Error.format) {
                try Microsoft.RIFF.WAVE(Microsoft.RIFF.Form(type: .wave, chunks: [Microsoft.RIFF.Chunk(.format, short), wave.form.chunks[1]]))
            }
            #expect(throws: Microsoft.RIFF.WAVE.Error.data) { try Microsoft.RIFF.WAVE(Microsoft.RIFF.Form(type: .wave, chunks: [wave.form.chunks[0]])) }
        }

        @Test
        func `Samples fill every channel equally, on at least one channel`() throws {
            #expect(throws: Microsoft.RIFF.WAVE.Error.channels) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 0, integers: []) }
            #expect(throws: Microsoft.RIFF.WAVE.Error.count) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 2, integers: [1, 2, 3]) }
            #expect(throws: Microsoft.RIFF.WAVE.Error.channels) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 0, floats: []) }
            #expect(throws: Microsoft.RIFF.WAVE.Error.count) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 2, floats: [1]) }
        }

        @Test
        func `A sound whose samples have no width holds none`() {
            let wave = Microsoft.RIFF.WAVE(
                format: Microsoft.RIFF.WAVE.Format(encoding: .integer, channels: 1, rate: 8000, bits: 0),
                data: `Microsoft RIFF Tests`.bytes([1, 2, 3])
            )
            #expect(wave.count == 0 && wave.wholes == nil)
        }

        @Test
        func `Bytes after the last whole sample are left out`() {
            func wave(_ encoding: Microsoft.RIFF.WAVE.Encoding, _ bits: UInt16, _ bytes: [UInt8]) -> Microsoft.RIFF.WAVE {
                Microsoft.RIFF.WAVE(
                    format: Microsoft.RIFF.WAVE.Format(encoding: encoding, channels: 1, rate: 8000, bits: bits),
                    data: `Microsoft RIFF Tests`.bytes(bytes)
                )
            }
            #expect(wave(.integer, 16, [1, 0, 2]).integers == [1])
            #expect(wave(.float, 32, [0, 0, 0x80, 0x3F, 0, 0, 0]).floats == [1])
            #expect(wave(.float, 64, [0, 0, 0, 0, 0, 0, 0xF0, 0x3F, 0, 0, 0, 0, 0, 0, 0]).doubles == [1])
            #expect(wave(.integer, 24, [1]).wholes == [])
        }

        @Test
        func `Other encodings keep their tag and their bytes`() throws {
            let wave = Microsoft.RIFF.WAVE(
                format: Microsoft.RIFF.WAVE.Format(encoding: .other(7), channels: 1, rate: 8000, bits: 8),
                data: `Microsoft RIFF Tests`.bytes([0xFF, 0x7F, 0x00])
            )
            #expect(Microsoft.RIFF.WAVE.Encoding(tag: 7) == .other(7) && Microsoft.RIFF.WAVE.Encoding(tag: 1) == .integer && Microsoft.RIFF.WAVE.Encoding(tag: 3) == .float)
            #expect(try Microsoft.RIFF.WAVE(Microsoft.RIFF.parse(wave.serialize())) == wave)
            #expect(wave.integers == nil && wave.floats == nil && wave.doubles == nil && wave.count == 3)
        }

        @Test
        func `Whole numbers of every width come back as written, extremes included`() throws {
            let cases: [(bits: UInt16, wholes: [Int32])] = [
                (8, [0, 1, -1, 127, -128]),
                (12, [0, 1, -1, 32767, -32768]),
                (16, [0, 1, -1, 32767, -32768]),
                (24, [0, 1, -1, 8_388_607, -8_388_608, -1000, -65536]),
                (32, [0, 1, -1, .max, .min]),
            ]
            for (bits, wholes) in cases {
                let wave = try Microsoft.RIFF.WAVE(rate: 8000, channels: 1, bits: bits, wholes: wholes)
                #expect(wave.data.count == wholes.count * (Int(bits + 7) / 8))
                #expect(wave.wholes == wholes)
                #expect(try Microsoft.RIFF.WAVE(Microsoft.RIFF.parse(wave.serialize())) == wave)
            }
        }

        @Test
        func `Eight-bit whole numbers are written unsigned around 128`() throws {
            let wave = try Microsoft.RIFF.WAVE(rate: 8000, channels: 1, bits: 8, wholes: [0, -128, 127, -1])
            #expect(wave.data == `Microsoft RIFF Tests`.bytes([128, 0, 255, 127]))
            let read = Microsoft.RIFF.WAVE(format: wave.format, data: `Microsoft RIFF Tests`.bytes([128, 0, 255]))
            #expect(read.wholes == [0, -128, 127])
        }

        @Test
        func `Every eight-bit whole number is its byte less 128`() throws {
            let wave = try Microsoft.RIFF.WAVE(rate: 8000, channels: 1, bits: 8, wholes: Array(-128...127))
            #expect(wave.data == `Microsoft RIFF Tests`.bytes(Array(0...255)))
            #expect(wave.wholes == Array(-128...127))
        }

        @Test
        func `Twenty-four-bit samples are read least significant byte first, sign-extended`() throws {
            let wave = Microsoft.RIFF.WAVE(
                format: Microsoft.RIFF.WAVE.Format(encoding: .integer, channels: 1, rate: 8000, bits: 24),
                data: `Microsoft RIFF Tests`.bytes([0x01, 0x02, 0x03, 0xFF, 0xFF, 0xFF, 0x00, 0x00, 0x80, 0xFF, 0xFF, 0x7F, 0x18, 0xFC, 0xFF, 0x09])
            )
            #expect(wave.wholes == [0x030201, -1, -8_388_608, 8_388_607, -1000])
        }

        @Test
        func `A twenty-four-bit stereo sound is written and read back`() throws {
            let wholes: [Int32] = [0, -1, 8_388_607, -8_388_608, 123_456, -654_321]
            let wave = try Microsoft.RIFF.WAVE(rate: 96000, channels: 2, bits: 24, wholes: wholes)
            #expect(wave.format.alignment == 6 && wave.count == 3)
            let read = try Microsoft.RIFF.WAVE(Microsoft.RIFF.parse(wave.serialize()))
            #expect(read.format == Microsoft.RIFF.WAVE.Format(encoding: .integer, channels: 2, rate: 96000, bits: 24))
            #expect(read.wholes == wholes)
        }

        @Test
        func `Whole numbers agree with sixteen-bit integers`() throws {
            let wave = try Microsoft.RIFF.WAVE(rate: 44100, channels: 2, integers: [0, 1, -1, .max, .min, 12345])
            #expect(wave.wholes == wave.integers?.map(Int32.init))
            #expect(try Microsoft.RIFF.WAVE(rate: 44100, channels: 2, bits: 16, wholes: [0, 1, -1, 32767, -32768, 12345]) == wave)
            #expect(try Microsoft.RIFF.WAVE(rate: 8000, channels: 1, floats: [1]).wholes == nil)
        }

        @Test
        func `Whole numbers need a width of one to thirty-two bits and samples that fit it`() throws {
            #expect(throws: Microsoft.RIFF.WAVE.Error.bits) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 1, bits: 0, wholes: []) }
            #expect(throws: Microsoft.RIFF.WAVE.Error.bits) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 1, bits: 33, wholes: []) }
            #expect(throws: Microsoft.RIFF.WAVE.Error.channels) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 0, bits: 16, wholes: []) }
            #expect(throws: Microsoft.RIFF.WAVE.Error.count) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 2, bits: 16, wholes: [1]) }
            #expect(throws: Microsoft.RIFF.WAVE.Error.range) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 1, bits: 8, wholes: [128]) }
            #expect(throws: Microsoft.RIFF.WAVE.Error.range) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 1, bits: 8, wholes: [-129]) }
            #expect(throws: Microsoft.RIFF.WAVE.Error.range) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 1, bits: 16, wholes: [32768]) }
            #expect(throws: Microsoft.RIFF.WAVE.Error.range) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 1, bits: 24, wholes: [-8_388_609]) }
            #expect(throws: Microsoft.RIFF.WAVE.Error.range) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 1, bits: 20, wholes: [8_388_608]) }
        }

        @Test
        func `Sixty-four-bit floating point comes back bit for bit`() throws {
            let payload = Double(bitPattern: 0x7FF8_0000_DEAD_BEEF)
            let doubles: [Double] = [0, -0.0, 1, -1, 0.1, .leastNonzeroMagnitude, -.infinity, payload]
            let wave = try Microsoft.RIFF.WAVE(rate: 48000, channels: 2, doubles: doubles)
            #expect(wave.format.bits == 64 && wave.format.alignment == 16 && wave.count == 4)
            let read = try Microsoft.RIFF.WAVE(Microsoft.RIFF.parse(wave.serialize()))
            #expect(read == wave)
            #expect(read.doubles?.map(\.bitPattern) == doubles.map(\.bitPattern))
            #expect(read.floats == nil && read.wholes == nil && wave.form.chunks.map(\.identifier) == [.format, .fact, .data])
            #expect(throws: Microsoft.RIFF.WAVE.Error.channels) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 0, doubles: []) }
            #expect(throws: Microsoft.RIFF.WAVE.Error.count) { try Microsoft.RIFF.WAVE(rate: 8000, channels: 2, doubles: [1]) }
        }
    }
}
