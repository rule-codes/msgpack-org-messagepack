extension Msgpack.MessagePack {

    public struct Timestamp: Sendable, Hashable {

        public let seconds: Int64

        public let nanoseconds: UInt32

        public init(seconds: Int64, nanoseconds: UInt32) throws(Error) {
            guard nanoseconds <= 999_999_999 else { throw .nanoseconds(nanoseconds) }
            self.seconds = seconds
            self.nanoseconds = nanoseconds
        }
    }
}

extension Msgpack.MessagePack.Timestamp {

    public static let type: Int8 = -1
}
