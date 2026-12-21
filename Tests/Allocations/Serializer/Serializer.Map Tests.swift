#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Either
    import Map
    import Optic
    import Serializer
    import Testing

    extension Allocations {
        @Test
        func `Map.Serializer.serialize(_:into:)`() {
            let serializer = Map<Bool, Int, Counting.Refused>.Serializer(
                upstream: Counting.Number(),
                transform: { $0 ? 1 : 0 },
                failure: { $0 }
            )
            Self.record("Map.Serializer.serialize(_:into:)", expected: 0) {
                var buffer = 0
                do throws(Counting.Refused) {
                    try serializer.serialize(true, into: &buffer)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Map.Error.Serializer.init(_:_:)`() {
            let map = Map<Counting.Refused, Counting.Overflow, Never>({ _ in .digit })
            Self.record("Map.Error.Serializer.init(_:_:)", expected: 0) {
                Benchmark.consume(Map<Counting.Refused, Counting.Overflow, Never>.Error.Serializer(map, Counting.Number()))
            }
        }

        @Test
        func `Map.Error.Serializer.serialize(_:into:)`() {
            let serializer = Map<Counting.Refused, Counting.Overflow, Never>.Error.Serializer(Map<Counting.Refused, Counting.Overflow, Never>({ _ in .digit }), Counting.Number())
            Self.record("Map.Error.Serializer.serialize(_:into:)", expected: 0) {
                var buffer = 0
                do throws(Counting.Overflow) {
                    try serializer.serialize(1, into: &buffer)
                } catch {
                    Benchmark.consume(error)
                }
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Serializing.contramap(_:) with a transform that can fail`() {
            Self.record("Serializing.contramap(_: (borrowing NewOutput) throws(E) -> Output)", expected: 0) {
                Benchmark.consume(Counting.Number().contramap { (value: Bool) throws(Counting.Overflow) -> Int in value ? 1 : 0 })
            }
        }

        @Test
        func `Serializing.contramap(_:) of a serializer that cannot fail`() {
            Self.record("Serializing.contramap(_: (borrowing NewOutput) throws(E) -> Output)", expected: 0) {
                Benchmark.consume(Counting.Separator().contramap { (_: Bool) throws(Counting.Overflow) in })
            }
        }

        // CEILING: The serializer keeps the optic in the context of its transform.
        @Test
        func `Serializing.map(backward:) with an adapter that cannot fail backward`() {
            let adapter = Optics.Widen.Adapter<Never, Never>(forward: { $0 == 1 }, backward: { $0 ? 1 : 0 })
            Self.record(
                "Serializing.map(backward: Optic::Optic<Source, Target, Focus, Replacement>.Adapter<ForwardFailure, Never>)",
                expected: 1
            ) {
                Benchmark.consume(Counting.Number().map(backward: adapter))
            }
        }

        // CEILING: The serializer keeps the optic in the context of its transform.
        @Test
        func `Serializing.map(backward:) with an adapter that can fail backward`() {
            let adapter = Optics.Widen.Adapter<Never, Counting.Overflow>(
                forward: { $0 == 1 },
                backward: { (value: Bool) throws(Counting.Overflow) in value ? 1 : 0 }
            )
            Self.record(
                "Serializing.map(backward: Optic::Optic<Source, Target, Focus, Replacement>.Adapter<ForwardFailure, BackwardFailure>)",
                expected: 1
            ) {
                Benchmark.consume(Counting.Number().map(backward: adapter))
            }
        }

        // CEILING: The serializer keeps the optic in the context of its transform.
        @Test
        func `Serializing.map(backward:) with an isomorphism`() {
            let isomorphism = Optics.Widen.Isomorphism(forward: { $0 == 1 }, backward: { $0 ? 1 : 0 })
            Self.record(
                "Serializing.map(backward: Optic::Optic<Source, Target, Focus, Replacement>.Isomorphism)",
                expected: 1
            ) {
                Benchmark.consume(Counting.Number().map(backward: isomorphism))
            }
        }

        // CEILING: The serializer keeps the optic in the context of its transform.
        @Test
        func `Serializing.map(embedding:)`() {
            let prism = Optics.Widen.Prism(match: { .right($0 == 1) }, embed: { $0 ? 1 : 0 })
            Self.record("Serializing.map(embedding:)", expected: 1) {
                Benchmark.consume(Counting.Number().map(embedding: prism))
            }
        }

        // CEILING: The serializer keeps the optic in the context of its transform.
        @Test
        func `Serializing.map(matching:)`() {
            let prism = Optics.Widen.Prism(match: { .right($0 == 1) }, embed: { $0 ? 1 : 0 })
            Self.record("Serializing.map(matching:)", expected: 1) {
                Benchmark.consume(Optics.Matched().map(matching: prism))
            }
        }

        // CEILING: The serializer keeps the optic in the context of its transform.
        @Test
        func `Serializing.map(matching:failure:)`() {
            let prism = Optic<Bool, Bool, Int, Int>.Prism(match: { .right($0 ? 1 : 0) }, embed: { $0 == 1 })
            Self.record("Serializing.map(matching:failure:)", expected: 1) {
                Benchmark.consume(Counting.Number().map(matching: prism, failure: { _ in Counting.Overflow.digit }))
            }
        }
    }

    private enum Optics {}

    extension Optics {
        typealias Widen = Optic<Int, Int, Bool, Bool>

        struct Matched: Serializing, Sendable {
            func serialize(_ output: Either<Int, Bool>, into buffer: inout Int) {
                buffer += 1
            }
        }
    }
#endif
