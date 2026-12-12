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
    }
#endif
