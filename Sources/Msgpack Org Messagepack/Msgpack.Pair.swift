extension Msgpack {

    public struct Pair: Sendable, Equatable {

        public var key: Msgpack.Value

        public var value: Msgpack.Value

        public init(_ key: Msgpack.Value, _ value: Msgpack.Value) {
            self.key = key
            self.value = value
        }
    }
}
