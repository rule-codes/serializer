#if Tagged
    public import Tagged

    extension Tagged::Tagged
    where Tag: ~Copyable & ~Escapable, Underlying: ~Copyable {

        public struct Serializer<Upstream: Serializing & ~Copyable>: Serializing, ~Copyable
        where Upstream.Output: ~Copyable & Escapable, Upstream.Output == Underlying, Upstream.Buffer: ~Copyable & ~Escapable {

            public let upstream: Upstream

            @inlinable public init(_ upstream: consuming Upstream) { self.upstream = upstream }
        }
    }

    extension Tagged::Tagged.Serializer
    where
        Tag: ~Copyable & ~Escapable,
        Underlying: ~Copyable,
        Upstream: ~Copyable,
        Upstream.Output: ~Copyable,
        Upstream.Buffer: ~Copyable & ~Escapable
    {
        public typealias Output = Tagged::Tagged<Tag, Underlying>
        public typealias Buffer = Upstream.Buffer
        public typealias Failure = Upstream.Failure

        @inlinable
        public borrowing func serialize(
            _ output: borrowing Output,
            into buffer: inout Buffer
        ) throws(Failure) {
            try upstream.serialize(output.underlying, into: &buffer)
        }
    }

    extension Tagged::Tagged.Serializer: Copyable
    where
        Tag: ~Copyable & ~Escapable,
        Underlying: ~Copyable,
        Upstream: Serializing<Underlying, Upstream.Buffer, Upstream.Failure> & Copyable,
        Upstream.Output: ~Copyable,
        Upstream.Buffer: ~Copyable & ~Escapable
    {}

    extension Tagged::Tagged.Serializer: Swift.Equatable where Upstream: Swift.Equatable {}
    extension Tagged::Tagged.Serializer: Swift.Hashable where Upstream: Swift.Hashable {}

    extension Tagged::Tagged.Serializer: Swift.Sendable where Upstream: Swift.Sendable {}
#endif
