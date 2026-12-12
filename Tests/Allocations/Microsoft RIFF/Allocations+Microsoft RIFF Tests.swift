#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Microsoft_RIFF
    import Testing

    extension Allocations {
        @Test
        func `Microsoft RIFF WAVE counted by hand`() {
            let integers: [Int16] = [0, 1, -1, 2]
            let floats: [Float] = [0, 0.5, -0.5, 1]
            let doubles: [Double] = [0, 0.5, -0.5, 1]
            let wholes: [Int32] = [0, 1, -1, 2]
            Self.record("Microsoft.RIFF.WAVE.init(rate:channels:integers:)", expected: 1) {
                do { Benchmark.consume(try Microsoft.RIFF.WAVE(rate: 8000, channels: 2, integers: integers)) } catch {}
            }
            Self.record("Microsoft.RIFF.WAVE.init(rate:channels:floats:)", expected: 1) {
                do { Benchmark.consume(try Microsoft.RIFF.WAVE(rate: 8000, channels: 2, floats: floats)) } catch {}
            }
            Self.record("Microsoft.RIFF.WAVE.init(rate:channels:doubles:)", expected: 1) {
                do { Benchmark.consume(try Microsoft.RIFF.WAVE(rate: 8000, channels: 2, doubles: doubles)) } catch {}
            }
            Self.record("Microsoft.RIFF.WAVE.init(rate:channels:bits:wholes:)", expected: 1) {
                do {
                    Benchmark.consume(try Microsoft.RIFF.WAVE(rate: 8000, channels: 2, bits: 24, wholes: wholes))
                } catch {}
            }
        }

        @Test
        func `Microsoft RIFF serialization counted by hand`() throws {
            let wave = try Microsoft.RIFF.WAVE(rate: 8000, channels: 2, integers: [0, 1, -1, 2])
            let form = wave.form
            var output: [Byte] = []
            output.reserveCapacity(1024)
            Self.record("Microsoft.RIFF.WAVE.form", expected: 2) { Benchmark.consume(wave.form) }
            Self.record("Microsoft.RIFF.WAVE.serialize()", expected: 3) {
                do { Benchmark.consume(try wave.serialize()) } catch {}
            }
            Self.record("Microsoft.RIFF.serialize(_:)", expected: 1) {
                do { Benchmark.consume(try Microsoft.RIFF.serialize(form)) } catch {}
            }
            Self.record("Microsoft.RIFF.serialize(_:into:)", expected: 0) {
                output.removeAll(keepingCapacity: true)
                do { try Microsoft.RIFF.serialize(form, into: &output) } catch {}
                Benchmark.consume(output.count)
            }
        }
    }
#endif
