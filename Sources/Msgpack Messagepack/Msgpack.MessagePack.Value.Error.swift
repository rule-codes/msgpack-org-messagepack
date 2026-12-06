extension Msgpack.MessagePack.Value {

    public enum Error: Swift::Error, Sendable, Hashable {

        case read(Msgpack.MessagePack.Error)

        case utf8(offset: Int)

        case depth(offset: Int)

        case trailing(offset: Int)
    }
}
