extension Msgpack.MessagePack {

    public enum Error: Swift::Error, Sendable, Hashable {

        case truncated(offset: Int)

        case unused(offset: Int)
    }
}
