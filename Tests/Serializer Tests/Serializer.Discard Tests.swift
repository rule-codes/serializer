import Serializer
import Testing

@Suite
struct `Serializer.Discard Tests` {

    @Test(arguments: ["", "world"])
    func `writes nothing for any output`(output: String) {
        let serializer = Serializer::Serializer.Discard<String, [UInt8]>()
        var buffer: [UInt8] = [0x01, 0x02]

        serializer.serialize(output, into: &buffer)

        #expect(buffer == [0x01, 0x02])
    }
}
