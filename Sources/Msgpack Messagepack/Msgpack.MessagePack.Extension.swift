public import Byte

extension Msgpack.MessagePack {

    public struct Extension: Sendable, Hashable {

        public var type: Int8

        public var data: [Byte]

        public init(type: Int8, data: [Byte]) {
            self.type = type
            self.data = data
        }
    }
}
