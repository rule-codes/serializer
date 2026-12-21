#if (os(macOS) || os(Linux)) && !DEBUG
    import Always
    import Benchmark
    import Lazy
    import Serializer
    import Tagged
    import Testing

    extension Allocations {
        // CEILING: The call returns the buffer it filled.
        @Test
        func `Serializing.serialize(_:) returns its buffer`() {
            Self.record("Serializing.serialize(_:)", expected: 1) {
                Benchmark.consume(Listed.Element().serialize(1))
            }
        }

        @Test
        func `Serializing.serialize(_:into:) through its body`() {
            let serializer = Listed.Composed()
            Self.record("Serializing.serialize(_:into:)", expected: 0) {
                var buffer = 0
                do throws(Counting.Refused) {
                    try serializer.serialize(1, into: &buffer)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Lazy.Serializer.serialize(_:into:)`() {
            let serializer: Lazy<Counting.Number, Never>.Serializer<Counting.Refused> = Lazy(Counting.Number()).serializer()
            Self.record("Lazy::Lazy.Serializer.serialize(_:into:)", expected: 0) {
                var buffer = 0
                do throws(Counting.Refused) {
                    try serializer.serialize(1, into: &buffer)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Tagged.Serializer.serialize(_:into:)`() {
            let serializer = Tagged<Listed, Int>.Serializer(Counting.Number())
            let output = Tagged<Listed, Int>(_unchecked: 1)
            Self.record("Tagged::Tagged.Serializer.serialize(_:into:)", expected: 0) {
                var buffer = 0
                do throws(Counting.Refused) {
                    try serializer.serialize(output, into: &buffer)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Optional.Serializer.serialize(_:into:)`() {
            let serializer = Counting.Number?.Serializer(Counting.Number())
            let output: Int? = 1
            Self.record("Swift::Optional.Serializer.serialize(_:into:)", expected: 0) {
                var buffer = 0
                do throws(Counting.Refused) {
                    try serializer.serialize(output, into: &buffer)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Array.Serializer.serialize(_:into:)`() {
            let serializer = [Int].Serializer<[Int]>([1, 2, 3])
            var buffer: [Int] = []
            buffer.reserveCapacity(8)
            Self.record("Swift.Array.Serializer.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                serializer.serialize((), into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Always.serializer()`() {
            let always = Always(1)
            Self.record("Always::Always.serializer()", expected: 0) {
                let serializer: Always<Int>.Serializer<Int> = always.serializer()
                Benchmark.consume(serializer)
            }
        }
    }

    private enum Listed {}

    extension Listed {
        struct Element: Serializing, Sendable {
            func serialize(_ output: Int, into buffer: inout [Int]) {
                buffer.append(output)
            }
        }

        struct Composed: Serializing, Sendable {
            var body: some Serializing<Int, Int, Counting.Refused> {
                Counting.Number()
            }
        }
    }
#endif
