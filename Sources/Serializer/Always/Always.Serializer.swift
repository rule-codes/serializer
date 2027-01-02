#if Always
    public import Always

    extension Always::Always where Value == Void {

        @frozen
        public struct Serializer<Buffer: ~Copyable & ~Escapable>: Serializing {

            public let base: Always::Always<Void>

            @inlinable
            public init(_ base: Always::Always<Void>) {
                self.base = base
            }
        }

        @inlinable
        public func serializer<Buffer: ~Copyable & ~Escapable>() -> Serializer<Buffer> {
            .init(self)
        }
    }

    extension Always::Always.Serializer where Buffer: ~Copyable & ~Escapable {
        public typealias Output = Void

        @inlinable
        public borrowing func serialize(_ output: borrowing Void, into buffer: inout Buffer) {}
    }

#endif
