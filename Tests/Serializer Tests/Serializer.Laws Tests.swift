import Serializer
import Serializer_Test_Support
import Testing

@Suite
struct `Serializer.Laws Tests` {

    @Test
    func `A serializer appends the same elements whatever the buffer already holds`() {
        let witness = Serializer.Witness<Int, [Int], Never> { value, buffer in
            buffer.append(value)
        }
        #expect(Serializer.Laws.appends(witness, 40, after: []))
        #expect(Serializer.Laws.appends(witness, 40, after: [1, 2, 3]))
    }

    @Test
    func `A serializer that fails does so whatever the buffer already holds`() {
        struct Forbidden: Swift::Error {}
        let witness = Serializer.Witness<Int, [Int], Forbidden> { _, _ throws(Forbidden) in throw Forbidden() }
        #expect(Serializer.Laws.appends(witness, 0, after: [1]))
    }

    @Test
    func `An implementation that overwrites the buffer breaks the law`() {
        let witness = Serializer.Witness<Int, [Int], Never> { value, buffer in buffer = [value] }
        #expect(!Serializer.Laws.appends(witness, 4, after: [1]))
    }
}
