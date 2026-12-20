#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Serializer
    import Testing

    extension Allocations {
        // CEILING: The witness keeps the composition its builder made in the context of the closure it stores.
        @Test
        func `Serializer.Witness.init(_: () -> S) keeps its composition`() {
            let composition = Serializer.Witness<Int, Int, CancellationError>({ _, _ in })
            Self.record("Serializer.Witness.init(_: () -> S)", expected: 1) {
                Benchmark.consume(Serializer.Witness<Int, Int, CancellationError>({ composition }))
            }
        }

        // CEILING: Map keeps the transform as a closure with a lifetime dependence, so the transform is
        //   converted to that type, and the conversion keeps it in a context.
        @Test
        func `Serializing.failure(map:) keeps its transform`() {
            let witness = Serializer.Witness<Int, Int, CancellationError>({ _, _ in })
            Self.record("Serializing.failure(map:)", expected: 1) {
                Benchmark.consume(witness.failure(map: { _ in CancellationError() }))
            }
        }
    }
#endif
