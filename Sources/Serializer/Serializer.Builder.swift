extension Serializer where Output == Never, Buffer: ~Copyable & ~Escapable, Failure == Never {
    /// The result builder of the serializers that write into `Buffer`: `Serializer<Never, Buffer, Never>.Builder`.
    ///
    /// A builder reads only the buffer, so there is one for each `Buffer`. `Output` and `Failure` are `Never`
    /// in its path so that a block's output and failure stay free for inference.
    @resultBuilder
    public struct Builder {}
}

extension Serializer.Builder where Buffer: ~Copyable & ~Escapable {
    @inlinable
    public static func buildExpression<S: Serializing & ~Copyable>(_ serializer: consuming S) -> S
    where S.Output: ~Copyable & ~Escapable, S.Buffer: ~Copyable & ~Escapable, S.Buffer == Buffer {
        serializer
    }

    @inlinable
    public static func buildBlock<S: Serializing & ~Copyable>(_ serializer: consuming S) -> S
    where S.Output: ~Copyable & ~Escapable, S.Buffer: ~Copyable & ~Escapable, S.Buffer == Buffer {
        serializer
    }

    @inlinable
    public static func buildPartialBlock<S: Serializing & ~Copyable>(first: consuming S) -> S
    where S.Output: ~Copyable & ~Escapable, S.Buffer: ~Copyable & ~Escapable, S.Buffer == Buffer {
        first
    }
}

#if Either
    public import Either

    extension Serializer.Builder where Buffer: ~Copyable & ~Escapable {
        @inlinable
        public static func buildExpression<L: Serializing & ~Copyable, R: Serializing & ~Copyable>(
            _ either: consuming Either<L, R>
        ) -> Either<L, R>.Serializer
        where
            L.Buffer == Buffer,
            R.Buffer == Buffer,
            L.Output == R.Output,
            L.Buffer: ~Copyable & ~Escapable,
            R.Buffer: ~Copyable & ~Escapable,
            L.Output: ~Copyable & ~Escapable,
            R.Output: ~Copyable & ~Escapable
        {
            .init(either)
        }

        @inlinable
        public static func buildEither<
            First: Serializing & ~Copyable,
            Second: Serializing & ~Copyable
        >(
            first: consuming First
        ) -> Either<First, Second>.Serializer
        where
            First.Buffer == Buffer,
            Second.Buffer == Buffer,
            First.Buffer: ~Copyable & ~Escapable,
            Second.Buffer: ~Copyable & ~Escapable,
            First.Output == Second.Output,
            First.Output: ~Copyable & ~Escapable,
            Second.Output: ~Copyable & ~Escapable
        {
            .init(.left(first))
        }

        @inlinable
        public static func buildEither<
            First: Serializing & ~Copyable,
            Second: Serializing & ~Copyable
        >(
            second: consuming Second
        ) -> Either<First, Second>.Serializer
        where
            First.Buffer == Buffer,
            Second.Buffer == Buffer,
            First.Buffer: ~Copyable & ~Escapable,
            Second.Buffer: ~Copyable & ~Escapable,
            First.Output == Second.Output,
            First.Output: ~Copyable & ~Escapable,
            Second.Output: ~Copyable & ~Escapable
        {
            .init(.right(second))
        }
    }

#endif

#if Lazy
    public import Lazy
    public import Either
    extension Serializer.Builder where Buffer: ~Copyable & ~Escapable {
        @inlinable
        public static func buildExpression<S: Serializing & ~Copyable, E: Swift::Error>(
            _ lazy: Lazy<S, E>
        ) -> Lazy<S, E>.Serializer<Either<E, S.Failure>>
        where S.Output: ~Copyable & ~Escapable, S.Buffer: ~Copyable & ~Escapable, S.Buffer == Buffer {
            lazy.serializer()
        }
        @inlinable
        public static func buildExpression<S: Serializing & ~Copyable>(
            _ lazy: Lazy<S, Never>
        ) -> Lazy<S, Never>.Serializer<S.Failure>
        where S.Output: ~Copyable & ~Escapable, S.Buffer: ~Copyable & ~Escapable, S.Buffer == Buffer {
            lazy.serializer()
        }
    }
#endif

#if Pair
    public import Pair
    public import Either

    extension Serializer.Builder where Buffer: ~Copyable & ~Escapable {
        @inlinable
        @_disfavoredOverload
        public static func buildPartialBlock<A: Serializing & ~Copyable, N: Serializing & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Pair<A, N>.Serializer<Either<A.Failure, N.Failure>>
        where
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer == Buffer,
            N.Buffer == Buffer
        {
            Pair(accumulated, next).serializer()
        }

        @inlinable
        public static func buildPartialBlock<A: Serializing & ~Copyable, N: Serializing & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Pair<A, N>.Serializer<A.Failure>
        where
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Failure == N.Failure
        {
            Pair(accumulated, next).serializer()
        }
    }
#endif
