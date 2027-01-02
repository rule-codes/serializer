extension Serializer {

    @frozen
    public struct Discard<Output: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable>: Serializing {

        @inlinable
        public init() {}
    }
}

extension Serializer.Discard where Output: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {

    @inlinable
    public borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) {}
}

extension Serializer.Discard: Swift.Equatable
where Output: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {}

extension Serializer.Discard: Swift.Hashable
where Output: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {}
