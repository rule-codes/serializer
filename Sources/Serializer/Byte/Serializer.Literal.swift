#if Byte
    public import Carrier
    public import struct Byte.Byte

    extension Serializer {
        public struct Literal<Buffer: RangeReplaceableCollection>
        where Buffer.Element == Byte {
            @usableFromInline
            let bytes: [Byte]

            @inlinable
            public init<Bytes: Swift::Sequence>(_ bytes: Bytes) where Bytes.Element: Carrier.`Protocol`, Bytes.Element.Underlying == UInt8 {
                self.bytes = Swift::Array(bytes.lazy.map({ $0.byte }))
            }

            @inlinable
            public init(_ string: StaticString) {
                self.bytes = string.withUTF8Buffer { unsafe $0.map(Byte.init(bitPattern:)) }
            }
        }
    }

    extension Serializer.Literal: Serializing {

        public typealias Output = Void

        @inlinable
        public func serialize(_ output: Void, into buffer: inout Buffer) {
            buffer.append(contentsOf: bytes)
        }
    }

    extension Serializer.Literal: ExpressibleByStringLiteral {

        @inlinable
        public init(stringLiteral value: String) {
            self.bytes = value.utf8.map(Byte.init(bitPattern:))
        }
    }

    extension Serializer.Literal: ExpressibleByUnicodeScalarLiteral {

        @inlinable
        public init(unicodeScalarLiteral value: Unicode.Scalar) {
            self.bytes = String(value).utf8.map(Byte.init(bitPattern:))
        }
    }

    extension Serializer.Literal: ExpressibleByExtendedGraphemeClusterLiteral {

        @inlinable
        public init(extendedGraphemeClusterLiteral value: Character) {
            self.bytes = String(value).utf8.map(Byte.init(bitPattern:))
        }
    }

    extension Serializer.Literal: Swift.Sendable where Buffer: Swift.Sendable {}
    extension Serializer.Literal: Swift.Equatable where Buffer: Swift.Equatable {}
    extension Serializer.Literal: Swift.Hashable where Buffer: Swift.Hashable {}
#endif
