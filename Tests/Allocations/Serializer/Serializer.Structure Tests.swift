#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Either
    import Pair
    import Repetition
    import Serializer
    import Testing

    extension Allocations {
        @Test
        func `Either.Serializer.init(_:)`() {
            let either = Either<Counting.Number, Counting.Digit>.left(Counting.Number())
            Self.record("Either.Serializer.init(_:)", expected: 0) {
                Benchmark.consume(Either<Counting.Number, Counting.Digit>.Serializer(either))
            }
        }

        @Test
        func `Either.serializer()`() {
            let either = Either<Counting.Number, Counting.Digit>.left(Counting.Number())
            Self.record("Either.serializer()", expected: 0) {
                Benchmark.consume(either.serializer())
            }
        }

        @Test
        func `Either.Serializer.serialize(_:into:)`() {
            let serializer = Either<Counting.Number, Counting.Digit>.right(Counting.Digit()).serializer()
            Self.record("Either.Serializer.serialize(_:into:)", expected: 0) {
                var buffer = 0
                do throws(Either<Counting.Refused, Counting.Overflow>) {
                    try serializer.serialize(1, into: &buffer)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Pair.Serializer.init(upstream:failure:)`() {
            Self.record("Pair::Pair.Serializer.init(upstream:failure:)", expected: 0) {
                Benchmark.consume(
                    Pair<Counting.Number, Counting.Digit>.Serializer<Counting.Refused>(
                        upstream: Pair(Counting.Number(), Counting.Digit()),
                        failure: Pair({ $0 }, { _ in .negative })
                    )
                )
            }
        }

        @Test
        func `Pair.serializer() of one failure`() {
            Self.record("Pair::Pair.serializer()", expected: 0) {
                Benchmark.consume(Pair(Counting.Number(), Counting.Number()).serializer())
            }
        }

        @Test
        func `Pair.serializer() of two failures`() {
            Self.record("Pair::Pair.serializer()", expected: 0) {
                Benchmark.consume(Pair(Counting.Number(), Counting.Digit()).serializer())
            }
        }

        @Test
        func `Pair.Serializer.serialize(_:into:)`() {
            let serializer: Pair<Counting.Number, Counting.Digit>.Serializer<Either<Counting.Refused, Counting.Overflow>> = Pair(Counting.Number(), Counting.Digit()).serializer()
            let output = Pair(1, 2)
            Self.record("Pair.Serializer.serialize(_:into:)", expected: 0) {
                var buffer = 0
                do throws(Either<Counting.Refused, Counting.Overflow>) {
                    try serializer.serialize(output, into: &buffer)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Repetition.Serializer.serialize(_:into:)`() {
            let serializer = Repetition(Cardinal.zero..., operation: Counting.Number()).serializer()
            let output = [1, 2, 3]
            Self.record("Repetition.Serializer.serialize(_:into:)", expected: 0) {
                var buffer = 0
                do throws(Repetition<PartialRangeFrom<Cardinal>, Counting.Number>.Serializer.Failure) {
                    try serializer.serialize(output, into: &buffer)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Repetition.serializer(separator:)`() {
            let repetition = Repetition(Cardinal.zero..., operation: Counting.Number())
            Self.record("Repetition.serializer(separator:)", expected: 0) {
                Benchmark.consume(repetition.serializer(separator: Counting.Separator()))
            }
        }

        @Test
        func `Repetition.Serializer.Separated.init(_:separator:)`() {
            let repetition = Repetition(Cardinal.zero..., operation: Counting.Number())
            Self.record("Repetition.Serializer.Separated.init(_:separator:)", expected: 0) {
                Benchmark.consume(Repetition<PartialRangeFrom<Cardinal>, Counting.Number>.Serializer.Separated(repetition, separator: Counting.Separator()))
            }
        }

        @Test
        func `Repetition.Serializer.Separated.serialize(_:into:)`() {
            let serializer = Repetition(Cardinal.zero..., operation: Counting.Number()).serializer(separator: Counting.Separator())
            let output = [1, 2, 3]
            Self.record("Repetition.Serializer.Separated.serialize(_:into:)", expected: 0) {
                var buffer = 0
                do throws(Repetition<PartialRangeFrom<Cardinal>, Counting.Number>.Serializer.Separated<Counting.Separator>.Failure) {
                    try serializer.serialize(output, into: &buffer)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(buffer)
            }
        }
    }
#endif
