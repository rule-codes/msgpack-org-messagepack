extension Msgpack.Timestamp {

    public enum Error: Swift::Error, Sendable, Hashable {

        case type(Int8)

        case length(Int)

        case nanoseconds(UInt32)
    }
}
