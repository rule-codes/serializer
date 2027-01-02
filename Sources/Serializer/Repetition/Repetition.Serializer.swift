#if Repetition
    public import Repetition
    public import Cardinal
    public import Either

    extension Repetition
    where
        Bounds: Cardinal.Limits,
        Operation: Serializing & ~Copyable,
        Operation.Output: Copyable & Escapable,
        Operation.Buffer: ~Copyable & ~Escapable
    {

        public struct Serializer: Serializing, ~Copyable {

            public let wrapped: Repetition<Bounds, Operation>

            public init(_ wrapped: consuming Repetition<Bounds, Operation>) { self.wrapped = wrapped }
        }

        public consuming func serializer() -> Serializer { .init(self) }
    }

    extension Repetition.Serializer
    where
        Operation: ~Copyable,
        Operation.Buffer: ~Copyable & ~Escapable
    {
        public typealias Output = [Operation.Output]
        public typealias Buffer = Operation.Buffer
        public typealias Failure = Either<Repetition<Bounds, Operation>.Error, Operation.Failure>

        public borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) throws(Failure) {
            guard wrapped.bounds.bounds != .empty else { throw .left(.emptyBounds) }
            let count = Cardinal(UInt(output.count))
            guard wrapped.bounds.contains(count) else {
                throw .left(wrapped.bounds.continues(after: count) ? .insufficient(actual: count) : .excessive(actual: count))
            }
            for index in output.indices {
                do throws(Operation.Failure) { try wrapped.operation.serialize(output[index], into: &buffer) } catch { throw .right(error) }
            }
        }
    }

    extension Repetition.Serializer: Copyable
    where
        Bounds: Cardinal.Limits,
        Operation: Serializing<Operation.Output, Operation.Buffer, Operation.Failure> & Copyable,
        Operation.Output: Copyable & Escapable,
        Operation.Buffer: ~Copyable & ~Escapable
    {}
#endif
