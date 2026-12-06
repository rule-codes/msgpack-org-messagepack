extension Msgpack.MessagePack {

    public enum Token: Sendable, Equatable {

        case `nil`

        case boolean(Bool)

        case signed(Int64)

        case unsigned(UInt64)

        case float32(Float)

        case float64(Double)

        case string(Range<Int>)

        case binary(Range<Int>)

        case array(count: UInt32)

        case map(count: UInt32)

        case `extension`(type: Int8, data: Range<Int>)
    }
}
