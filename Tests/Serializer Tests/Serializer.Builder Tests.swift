import Serializer
import Testing

@Suite
struct `Serializer.Builder Tests` {

    @Test
    func `the block of one serializer hands it back unchanged`() {
        let witness = Serializer.Witness<UInt8, [UInt8], Never> { value, buffer in buffer.append(value) }
        let block = Serializer.Builder<[UInt8]>.buildBlock(witness)
        var buffer: [UInt8] = []
        block.serialize(7, into: &buffer)
        #expect(buffer == [7])
    }

    @Test
    func `an empty closure is a witness that writes nothing`() {
        let witness = Serializer.Witness<UInt8, [UInt8], Never>({ _, _ in })
        var buffer: [UInt8] = [1]
        witness.serialize(7, into: &buffer)
        #expect(buffer == [1])
    }
}
