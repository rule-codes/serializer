public import Serializer

extension Serializer {
    public enum Laws {}
}

extension Serializer.Laws {
    @inlinable
    public static func appends<S: Serializing & ~Copyable>(
        _ serializer: borrowing S,
        _ output: borrowing S.Output,
        after prefix: S.Buffer
    ) -> Bool
    where
        S.Output: ~Copyable & ~Escapable,
        S.Buffer: RangeReplaceableCollection,
        S.Buffer.Element: Equatable
    {
        var alone = S.Buffer()
        var behind = prefix
        var succeededAlone = true
        var succeededBehind = true
        do throws(S.Failure) { try serializer.serialize(output, into: &alone) } catch { succeededAlone = false }
        do throws(S.Failure) { try serializer.serialize(output, into: &behind) } catch { succeededBehind = false }
        guard succeededAlone else { return !succeededBehind }
        var expected = prefix
        expected.append(contentsOf: alone)
        return succeededBehind && behind.elementsEqual(expected)
    }
}
