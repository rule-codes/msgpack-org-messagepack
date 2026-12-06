import Byte

extension Msgpack.MessagePack.Extension {

    public init(_ timestamp: Msgpack.MessagePack.Timestamp) {
        let nanoseconds = UInt64(timestamp.nanoseconds)
        var data: [Byte] = []
        if timestamp.seconds >= 0, timestamp.seconds >> 34 == 0 {
            let packed = nanoseconds << 34 | UInt64(timestamp.seconds)
            if packed >> 32 == 0 {
                Self.append(packed, width: 4, to: &data)
            } else {
                Self.append(packed, width: 8, to: &data)
            }
        } else {
            Self.append(nanoseconds, width: 4, to: &data)
            Self.append(UInt64(bitPattern: timestamp.seconds), width: 8, to: &data)
        }
        self.init(type: Msgpack.MessagePack.Timestamp.type, data: data)
    }

    private static func append(_ value: UInt64, width: Int, to data: inout [Byte]) {
        for shift in stride(from: (width - 1) * 8, through: 0, by: -8) {
            data.append(Byte(bitPattern: UInt8(truncatingIfNeeded: value >> UInt64(shift))))
        }
    }
}
