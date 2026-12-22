#if Map || Optic
    public import Map

    extension Map.Error where Source: Swift::Error, Target: Swift::Error, Failure == Never {

        public struct Serializer<Upstream: Serializing & ~Copyable>: Serializing, ~Copyable
        where
            Upstream.Buffer: ~Copyable & ~Escapable,
            Upstream.Output: ~Copyable & ~Escapable,
            Upstream.Failure == Source
        {

            public let base: Map
            public let upstream: Upstream

            @inlinable
            public init(_ base: Map, _ upstream: consuming Upstream) {
                self.base = base
                self.upstream = upstream
            }
        }
    }

    extension Map.Error.Serializer
    where
        Upstream: ~Copyable,
        Upstream.Buffer: ~Copyable & ~Escapable,
        Upstream.Output: ~Copyable & ~Escapable
    {
        public typealias Buffer = Upstream.Buffer
        public typealias Output = Upstream.Output
        public typealias Failure = Target

        @inlinable
        public borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) throws(Target) {
            do throws(Upstream.Failure) {
                try upstream.serialize(output, into: &buffer)
            } catch {
                throw base(error)
            }
        }
    }

    extension Map.Error.Serializer: Copyable
    where
        Upstream: Serializing<Upstream.Output, Upstream.Buffer, Upstream.Failure> & Copyable,
        Upstream.Buffer: ~Copyable & ~Escapable,
        Upstream.Output: ~Copyable & ~Escapable
    {}

#endif
