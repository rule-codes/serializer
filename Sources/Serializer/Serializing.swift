public protocol Serializing<Output, Buffer, Failure>: ~Copyable {
    associatedtype Output: ~Copyable & ~Escapable
    associatedtype Buffer: ~Copyable & ~Escapable
    associatedtype Failure: Swift::Error = Never
    // TRACKING: rule-codes/toolchain-issues#25. Body is copyable: with a noncopyable Body the default body is a read
    // coroutine that reaches a conforming module as a shared function without a body, and a compiler with assertions
    // (Windows) stops on it.
    associatedtype Body = Never

    @Serializer.Builder<Buffer>
    var body: Body { borrowing get }

    borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) throws(Failure)
}

extension Serializing
where
    Self: ~Copyable,
    Output: ~Copyable & ~Escapable,
    Buffer: ~Copyable & ~Escapable,
    Body == Never
{
    public var body: Never {
        borrowing get {
            fatalError("\(Self.self) is a leaf serializer: implement serialize(_:into:) directly")
        }
    }
}

extension Serializing
where
    Self: ~Copyable,
    Output: ~Copyable & ~Escapable,
    Buffer: ~Copyable & ~Escapable,
    Body: Serializing,
    Body.Output: ~Copyable & ~Escapable,
    Body.Buffer: ~Copyable & ~Escapable
{
    @inlinable
    public borrowing func serialize(_ output: borrowing Body.Output, into buffer: inout Body.Buffer) throws(Body.Failure) {
        try body.serialize(output, into: &buffer)
    }
}

extension Serializing
where
    Self: ~Copyable,
    Output: ~Copyable & ~Escapable,
    Buffer: RangeReplaceableCollection
{
    @inlinable
    public borrowing func serialize(_ output: borrowing Output) throws(Failure) -> Buffer {
        var buffer = Buffer()
        try serialize(output, into: &buffer)
        return buffer
    }
}

#if Map
    public import Map
    public import Either

    extension Serializing
    where Self: ~Copyable, Output: ~Copyable & Escapable, Buffer: ~Copyable & ~Escapable {
        @inlinable
        public consuming func contramap<NewOutput: ~Copyable & ~Escapable>(
            _ transform: @escaping (borrowing NewOutput) -> Output
        ) -> Map<NewOutput, Output, Failure>.Serializer<Self> {
            .init(upstream: self, transform: { value throws(Failure) in transform(value) }, failure: { $0 })
        }

        @inlinable
        @_disfavoredOverload
        public consuming func contramap<NewOutput: ~Copyable & ~Escapable, E: Swift::Error>(
            _ transform: @escaping (borrowing NewOutput) throws(E) -> Output
        ) -> Map<NewOutput, Output, Either<Failure, E>>.Serializer<Self> {
            .init(
                upstream: self,
                transform: { value throws(Either<Failure, E>) in
                    do throws(E) { return try transform(value) } catch { throw .right(error) }
                },
                failure: { .left($0) }
            )
        }
    }

    extension Serializing
    where Self: ~Copyable, Output: ~Copyable & Escapable, Buffer: ~Copyable & ~Escapable, Failure == Never {
        @inlinable
        public consuming func contramap<NewOutput: ~Copyable & ~Escapable, E: Swift::Error>(
            _ transform: @escaping (borrowing NewOutput) throws(E) -> Output
        ) -> Map<NewOutput, Output, E>.Serializer<Self> {
            .init(upstream: self, transform: transform, failure: { $0 })
        }
    }
#endif

#if Map
    public import Map
    extension Serializing
    where Self: ~Copyable, Output: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {

        @inlinable
        public consuming func failure<E: Swift::Error>(
            map transform: @escaping (consuming Failure) -> E
        ) -> Map<Failure, E, Never>.Error.Serializer<Self> {
            .init(Map(transform), self)
        }
    }
#endif

#if Optic
    public import Either
    public import Map
    public import Optic

    extension Serializing where Self: ~Copyable, Buffer: ~Copyable & ~Escapable {

        @inlinable
        public consuming func map<Source, Target, Focus, Replacement, ForwardFailure: Swift::Error>(
            backward adapter: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Adapter<ForwardFailure, Never>
        ) -> Map<Replacement, Output, Failure>.Serializer<Self>
        where Output == Target {
            .init(
                upstream: self,
                transform: { replacement throws(Failure) in adapter.backward(copy replacement) },
                failure: { $0 }
            )
        }

        @_disfavoredOverload
        @inlinable
        public consuming func map<
            Source,
            Target,
            Focus,
            Replacement,
            ForwardFailure: Swift::Error,
            BackwardFailure: Swift::Error
        >(
            backward adapter: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Adapter<ForwardFailure, BackwardFailure>
        ) -> Map<Replacement, Output, Either<Failure, BackwardFailure>>.Serializer<Self>
        where Output == Target {
            .init(
                upstream: self,
                transform: { replacement throws(Either<Failure, BackwardFailure>) in
                    do throws(BackwardFailure) { return try adapter.backward(copy replacement) } catch { throw .right(error) }
                },
                failure: { .left($0) }
            )
        }
    }

#endif

#if Optic
    public import Map
    public import Optic

    extension Serializing where Self: ~Copyable, Buffer: ~Copyable & ~Escapable {

        @inlinable
        public consuming func map<Source, Target, Focus, Replacement>(
            backward isomorphism: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Isomorphism
        ) -> Map<Replacement, Output, Failure>.Serializer<Self>
        where Output == Target {
            .init(
                upstream: self,
                transform: { replacement throws(Failure) in isomorphism.backward(copy replacement) },
                failure: { $0 }
            )
        }
    }

#endif

#if Optic
    public import Either
    public import Map
    public import Optic

    extension Serializing where Self: ~Copyable, Buffer: ~Copyable & ~Escapable {

        @inlinable
        public consuming func map<Source, Target, Focus, Replacement>(
            embedding prism: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Prism
        ) -> Map<Replacement, Output, Failure>.Serializer<Self>
        where Output == Target {
            .init(
                upstream: self,
                transform: { replacement throws(Failure) in prism.embed(copy replacement) },
                failure: { $0 }
            )
        }

        @inlinable
        public consuming func map<Source, Target, Focus, Replacement>(
            matching prism: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Prism
        ) -> Map<Source, Output, Failure>.Serializer<Self>
        where Output == Either<Target, Focus> {
            .init(
                upstream: self,
                transform: { source throws(Failure) in prism.match(copy source) },
                failure: { $0 }
            )
        }

        @_disfavoredOverload
        @inlinable
        public consuming func map<Source, Target, Focus, Replacement, MatchFailure: Swift::Error>(
            matching prism: Optic::Optic<
                Source,
                Target,
                Focus,
                Replacement
            >.Prism,
            failure transform: @escaping (consuming Target) -> MatchFailure
        ) -> Map<Source, Output, Either<Failure, MatchFailure>>.Serializer<Self>
        where Output == Focus {
            .init(
                upstream: self,
                transform: { source throws(Either<Failure, MatchFailure>) in
                    switch prism.match(copy source) {
                    case .left(let target):
                        throw .right(transform(target))

                    case .right(let focus):
                        return focus
                    }
                },
                failure: { .left($0) }
            )
        }
    }

#endif
