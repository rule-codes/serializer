#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Serializer
    import Testing

    extension Allocations {
        // CEILING: The literal keeps its bytes in an array.
        @Test
        func `Serializer.Literal.init(_: Bytes)`() {
            let bytes: [Byte] = [Byte(bitPattern: 1), Byte(bitPattern: 2)]
            Self.record("Serializer.Literal.init(_: Bytes)", expected: 1) {
                Benchmark.consume(Serializer.Literal<[Byte]>(bytes))
            }
        }

        // CEILING: The literal keeps its bytes in an array.
        @Test
        func `Serializer.Literal.init(_: StaticString)`() {
            let string: StaticString = "true"
            Self.record("Serializer.Literal.init(_: StaticString)", expected: 1) {
                Benchmark.consume(Serializer.Literal<[Byte]>(string))
            }
        }

        // CEILING: The literal keeps its bytes in an array.
        @Test
        func `Serializer.Literal.init(stringLiteral:)`() {
            Self.record("Serializer.Literal.init(stringLiteral:)", expected: 1) {
                Benchmark.consume(Serializer.Literal<[Byte]>(stringLiteral: "true"))
            }
        }

        // CEILING: The literal keeps its bytes in an array.
        @Test
        func `Serializer.Literal.init(unicodeScalarLiteral:)`() {
            let scalar: Unicode.Scalar = "t"
            Self.record("Serializer.Literal.init(unicodeScalarLiteral:)", expected: 1) {
                Benchmark.consume(Serializer.Literal<[Byte]>(unicodeScalarLiteral: scalar))
            }
        }

        // CEILING: The literal keeps its bytes in an array.
        @Test
        func `Serializer.Literal.init(extendedGraphemeClusterLiteral:)`() {
            let character: Character = "t"
            Self.record("Serializer.Literal.init(extendedGraphemeClusterLiteral:)", expected: 1) {
                Benchmark.consume(Serializer.Literal<[Byte]>(extendedGraphemeClusterLiteral: character))
            }
        }

        @Test
        func `Serializer.Literal.serialize(_:into:)`() {
            let serializer: Serializer.Literal<[Byte]> = "true"
            var buffer: [Byte] = []
            buffer.reserveCapacity(8)
            Self.record("Serializer.Literal.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                serializer.serialize((), into: &buffer)
                Benchmark.consume(buffer)
            }
        }
    }
#endif
