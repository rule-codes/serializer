#if Pair
    import Either
    import Pair
    import Serializer
    import Testing

    enum `Pair Integration Tests` {}

    extension `Pair Integration Tests` {
        @Suite
        struct `Pair Serializer Tests` {

            @Test
            func `serializes both halves of a nominal Pair in order`() throws(any Swift.Error) {
                var buffer: [UInt8] = []
                let serializer: Pair::Pair<Literal, OtherLiteral>.Serializer<Either<LiteralError, OtherError>> =
                    Pair::Pair(Literal("a"), OtherLiteral("b")).serializer()

                try serializer.serialize(Pair::Pair("a", "b"), into: &buffer)

                #expect(buffer == Array("ab".utf8))
            }

            @Test
            func `attributes first failure to Either left`() {
                var buffer: [UInt8] = []
                let serializer: Pair::Pair<Literal, OtherLiteral>.Serializer<Either<LiteralError, OtherError>> =
                    Pair::Pair(Literal("a"), OtherLiteral("b")).serializer()

                #expect(throws: Either<LiteralError, OtherError>.left(.expected("a"))) {
                    try serializer.serialize(Pair::Pair("x", "b"), into: &buffer)
                }
                #expect(buffer.isEmpty)
            }

            @Test
            func `attributes second failure to Either right`() {
                var buffer: [UInt8] = []
                let serializer: Pair::Pair<Literal, OtherLiteral>.Serializer<Either<LiteralError, OtherError>> =
                    Pair::Pair(Literal("a"), OtherLiteral("b")).serializer()

                #expect(throws: Either<LiteralError, OtherError>.right(.expected("b"))) {
                    try serializer.serialize(Pair::Pair("a", "x"), into: &buffer)
                }
                #expect(buffer == Array("a".utf8))
            }

            @Test
            func `equally typed failures collapse`() throws(any Swift.Error) {
                var buffer: [UInt8] = []
                let serializer: Pair::Pair<Literal, Literal>.Serializer<LiteralError> =
                    Pair::Pair(Literal("a"), Literal("b")).serializer()

                try serializer.serialize(Pair::Pair("a", "b"), into: &buffer)

                #expect(buffer == Array("ab".utf8))
            }

            @Test
            func `Never plus Never collapses to Never and requires no try`() {
                var buffer: [UInt8] = []
                let serializer: Pair::Pair<AnyCharacter, AnyCharacter>.Serializer<Never> =
                    Pair::Pair(AnyCharacter(), AnyCharacter()).serializer()

                serializer.serialize(Pair::Pair("a", "b"), into: &buffer)

                #expect(buffer == Array("ab".utf8))
            }
        }
    }

    private struct AnyCharacter: Serializer::Serializing {}

    extension AnyCharacter {
        borrowing func serialize(_ output: Character, into buffer: inout [UInt8]) {
            buffer.append(contentsOf: String(output).utf8)
        }
    }

    private enum LiteralError: Swift.Error, Equatable {
        case expected(Character)
    }

    private enum OtherError: Swift.Error, Equatable {
        case expected(Character)
    }

    private struct Literal: Serializer::Serializing {
        let expected: Character

        init(_ expected: Character) {
            self.expected = expected
        }
    }

    extension Literal {
        borrowing func serialize(
            _ output: Character,
            into buffer: inout [UInt8]
        ) throws(LiteralError) {
            guard output == expected else { throw .expected(expected) }
            buffer.append(contentsOf: String(output).utf8)
        }
    }

    private struct OtherLiteral: Serializer::Serializing {
        let expected: Character

        init(_ expected: Character) {
            self.expected = expected
        }
    }

    extension OtherLiteral {
        borrowing func serialize(
            _ output: Character,
            into buffer: inout [UInt8]
        ) throws(OtherError) {
            guard output == expected else { throw .expected(expected) }
            buffer.append(contentsOf: String(output).utf8)
        }
    }

    extension `Pair Integration Tests`.`Pair Serializer Tests` {
        @Test
        func `collapsed failures come from either half unchanged`() {
            let serializer: Pair::Pair<Literal, Literal>.Serializer<LiteralError> =
                Pair::Pair(Literal("a"), Literal("b")).serializer()
            var buffer: [UInt8] = []
            #expect(throws: LiteralError.expected("a")) {
                try serializer.serialize(Pair::Pair("x", "b"), into: &buffer)
            }
            #expect(throws: LiteralError.expected("b")) {
                try serializer.serialize(Pair::Pair("a", "x"), into: &buffer)
            }
        }

        @Test
        func `the builder keeps which of two differently failing parts failed`() {
            let serializer = Serializer.Witness {
                Literal("a")
                OtherLiteral("b")
            }
            var buffer: [UInt8] = []
            #expect(throws: Either<LiteralError, OtherError>.right(.expected("b"))) {
                try serializer.serialize(Pair::Pair("a", "x"), into: &buffer)
            }
        }
    }
#endif
