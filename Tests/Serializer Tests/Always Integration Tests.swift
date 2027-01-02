#if Always
    import Always
    import Serializer
    import Testing

    enum `Always Integration Tests` {}

    extension `Always Integration Tests` {
        @Suite
        struct `Always.Serializer` {
            @Suite struct Unit {}
        }
    }

    extension `Always Integration Tests`.`Always.Serializer`.Unit {
        @Test
        func `writes nothing to the buffer`() {
            let serializer = Always<Void>.Serializer<[UInt8]>(Always())
            var buffer: [UInt8] = [0xFF]

            serializer.serialize((), into: &buffer)

            #expect(buffer == [0xFF])
        }

        @Test
        func `lifts an Always through serializer()`() {
            let serializer: Always<Void>.Serializer<[UInt8]> = Always().serializer()
            var buffer: [UInt8] = []

            serializer.serialize((), into: &buffer)

            #expect(buffer.isEmpty)
        }
    }

#endif
