extension Msgpack.MessagePack {

    public struct Pair: Sendable, Equatable {

        public var key: Msgpack.MessagePack.Value

        public var value: Msgpack.MessagePack.Value

        public init(_ key: Msgpack.MessagePack.Value, _ value: Msgpack.MessagePack.Value) {
            self.key = key
            self.value = value
        }
    }
}
