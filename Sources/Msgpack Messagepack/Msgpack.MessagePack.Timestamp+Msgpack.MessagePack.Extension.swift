extension Msgpack.MessagePack.Timestamp {

    public init(_ extension: Msgpack.MessagePack.Extension) throws(Error) {
        guard `extension`.type == Self.type else { throw .type(`extension`.type) }
        let data = `extension`.data
        func integer(_ range: Range<Int>) -> UInt64 {
            data[range].reduce(0) { $0 << 8 | UInt64($1.bitPattern) }
        }
        switch data.count {
        case 4:
            try self.init(seconds: Int64(integer(0..<4)), nanoseconds: 0)

        case 8:
            let packed = integer(0..<8)
            try self.init(
                seconds: Int64(packed & 0x3_ffff_ffff),
                nanoseconds: UInt32(truncatingIfNeeded: packed >> 34)
            )

        case 12:
            try self.init(
                seconds: Int64(bitPattern: integer(4..<12)),
                nanoseconds: UInt32(truncatingIfNeeded: integer(0..<4))
            )

        default:
            throw .length(data.count)
        }
    }
}
