#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Either
    import Pair
    import Serializer
    import Testing

    extension Allocations {
        @Test
        func `Serializer.Builder.buildExpression(_: Either<L, R>)`() {
            let either = Either<Counting.Number, Counting.Digit>.left(Counting.Number())
            Self.record("Serializer.Builder.buildExpression(_: Either<L, R>)", expected: 0) {
                Benchmark.consume(Serializer.Builder<Int>.buildExpression(either))
            }
        }

        @Test
        func `Serializer.Builder.buildEither(first:)`() {
            Self.record("Serializer.Builder.buildEither(first:)", expected: 0) {
                let built: Either<Counting.Number, Counting.Digit>.Serializer = Serializer.Builder<Int>.buildEither(first: Counting.Number())
                Benchmark.consume(built)
            }
        }

        @Test
        func `Serializer.Builder.buildEither(second:)`() {
            Self.record("Serializer.Builder.buildEither(second:)", expected: 0) {
                let built: Either<Counting.Number, Counting.Digit>.Serializer = Serializer.Builder<Int>.buildEither(second: Counting.Digit())
                Benchmark.consume(built)
            }
        }

        @Test
        func `Serializer.Builder.buildPartialBlock(accumulated:next:) of one failure`() {
            Self.record("Serializer.Builder.buildPartialBlock(accumulated:next:)", expected: 0) {
                Benchmark.consume(Serializer.Builder<Int>.buildPartialBlock(accumulated: Counting.Number(), next: Counting.Number()))
            }
        }

        @Test
        func `Serializer.Builder.buildPartialBlock(accumulated:next:) of two failures`() {
            Self.record("Serializer.Builder.buildPartialBlock(accumulated:next:)", expected: 0) {
                Benchmark.consume(Serializer.Builder<Int>.buildPartialBlock(accumulated: Counting.Number(), next: Counting.Digit()))
            }
        }
    }

    enum Counting {}

    extension Counting {
        enum Refused: Swift::Error, Sendable {
            case negative
        }

        enum Overflow: Swift::Error, Sendable {
            case digit
        }

        struct Number: Serializing, Sendable {
            func serialize(_ output: Int, into buffer: inout Int) throws(Refused) {
                guard output >= 0 else { throw .negative }
                buffer += output
            }
        }

        struct Digit: Serializing, Sendable {
            func serialize(_ output: Int, into buffer: inout Int) throws(Overflow) {
                guard output < 10 else { throw .digit }
                buffer += output
            }
        }

        struct Separator: Serializing, Sendable {
            func serialize(_ output: Void, into buffer: inout Int) {
                buffer += 1
            }
        }
    }
#endif
