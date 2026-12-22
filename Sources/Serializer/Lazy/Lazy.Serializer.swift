#if Lazy
    public import Lazy
    public import Either

    extension Lazy::Lazy
    where
        Value: Serializing & ~Copyable,
        Value.Buffer: ~Copyable & ~Escapable,
        Value.Output: ~Copyable & ~Escapable
    {

        public struct Serializer<Failure: Swift::Error>: Serializing {

            public let wrapped: Lazy::Lazy<Value, FactoryFailure>
            @usableFromInline internal let failure: (Either<FactoryFailure, Value.Failure>) -> Failure

            @inlinable
            public init(_ wrapped: Lazy::Lazy<Value, FactoryFailure>)
            where FactoryFailure == Never, Failure == Value.Failure {
                self.wrapped = wrapped
                self.failure = {
                    switch $0 {
                    case .right(let error): error
                    }
                }
            }

            @inlinable
            public init(_ wrapped: Lazy::Lazy<Value, FactoryFailure>)
            where Failure == Either<FactoryFailure, Value.Failure> {
                self.wrapped = wrapped
                self.failure = { $0 }
            }
        }

        @inlinable
        public func serializer() -> Serializer<Either<FactoryFailure, Value.Failure>> {
            .init(self)
        }

        @inlinable
        public func serializer() -> Serializer<Value.Failure> where FactoryFailure == Never {
            .init(self)
        }
    }

    extension Lazy::Lazy.Serializer
    where
        Value: ~Copyable,
        Value.Buffer: ~Copyable & ~Escapable,
        Value.Output: ~Copyable & ~Escapable
    {
        public typealias Buffer = Value.Buffer
        public typealias Output = Value.Output

        @inlinable
        public borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) throws(Failure) {
            let serializer: Value
            do throws(FactoryFailure) {
                serializer = try wrapped()
            } catch {
                throw failure(.left(error))
            }
            do throws(Value.Failure) {
                try serializer.serialize(output, into: &buffer)
            } catch {
                throw failure(.right(error))
            }
        }
    }
#endif
