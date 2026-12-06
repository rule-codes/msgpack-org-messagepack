public import Byte

extension Msgpack.MessagePack {

    public struct Reader: Sendable {

        public let bytes: [Byte]

        public private(set) var offset: Int

        public init(_ bytes: [Byte]) {
            self.bytes = bytes
            self.offset = 0
        }
    }
}

extension Msgpack.MessagePack.Reader {

    public var isAtEnd: Bool { offset == bytes.count }

    public mutating func next() throws(Msgpack.MessagePack.Error) -> Msgpack.MessagePack.Token? {
        let start = offset
        guard start < bytes.count else { return nil }
        let lead = bytes[start].bitPattern
        var cursor = start + 1
        let token: Msgpack.MessagePack.Token
        switch lead {
        case 0x00...0x7f:
            token = .unsigned(UInt64(lead))

        case 0x80...0x8f:
            token = .map(count: UInt32(lead & 0x0f))

        case 0x90...0x9f:
            token = .array(count: UInt32(lead & 0x0f))

        case 0xa0...0xbf:
            token = .string(try range(UInt64(lead & 0x1f), &cursor, start))

        case 0xc0:
            token = .nil

        case 0xc1:
            throw .unused(offset: start)

        case 0xc2:
            token = .boolean(false)

        case 0xc3:
            token = .boolean(true)

        case 0xc4...0xc6:
            let length = try integer(1 << (lead - 0xc4), &cursor, start)
            token = .binary(try range(length, &cursor, start))

        case 0xc7...0xc9:
            let length = try integer(1 << (lead - 0xc7), &cursor, start)
            let type = Int8(truncatingIfNeeded: try integer(1, &cursor, start))
            token = .extension(type: type, data: try range(length, &cursor, start))

        case 0xca:
            token = .float32(Float(bitPattern: UInt32(truncatingIfNeeded: try integer(4, &cursor, start))))

        case 0xcb:
            token = .float64(Double(bitPattern: try integer(8, &cursor, start)))

        case 0xcc...0xcf:
            token = .unsigned(try integer(1 << (lead - 0xcc), &cursor, start))

        case 0xd0:
            token = .signed(Int64(Int8(truncatingIfNeeded: try integer(1, &cursor, start))))

        case 0xd1:
            token = .signed(Int64(Int16(truncatingIfNeeded: try integer(2, &cursor, start))))

        case 0xd2:
            token = .signed(Int64(Int32(truncatingIfNeeded: try integer(4, &cursor, start))))

        case 0xd3:
            token = .signed(Int64(bitPattern: try integer(8, &cursor, start)))

        case 0xd4...0xd8:
            let type = Int8(truncatingIfNeeded: try integer(1, &cursor, start))
            token = .extension(type: type, data: try range(1 << UInt64(lead - 0xd4), &cursor, start))

        case 0xd9...0xdb:
            let length = try integer(1 << (lead - 0xd9), &cursor, start)
            token = .string(try range(length, &cursor, start))

        case 0xdc, 0xdd:
            token = .array(count: UInt32(truncatingIfNeeded: try integer(lead == 0xdc ? 2 : 4, &cursor, start)))

        case 0xde, 0xdf:
            token = .map(count: UInt32(truncatingIfNeeded: try integer(lead == 0xde ? 2 : 4, &cursor, start)))

        default:
            token = .signed(Int64(Int8(bitPattern: lead)))
        }
        offset = cursor
        return token
    }

    public mutating func skip() throws(Msgpack.MessagePack.Error) {
        var pending: UInt64 = 1
        while pending > 0 {
            guard let token = try next() else { throw .truncated(offset: offset) }
            pending -= 1
            switch token {
            case .array(let count):
                pending += UInt64(count)

            case .map(let count):
                pending += 2 * UInt64(count)

            default:
                break
            }
        }
    }

    private func integer(_ width: UInt8, _ cursor: inout Int, _ start: Int) throws(Msgpack.MessagePack.Error) -> UInt64 {
        let count = Int(width)
        guard bytes.count - cursor >= count else { throw .truncated(offset: start) }
        var value: UInt64 = 0
        for byte in bytes[cursor..<cursor + count] {
            value = value << 8 | UInt64(byte.bitPattern)
        }
        cursor += count
        return value
    }

    private func range(_ length: UInt64, _ cursor: inout Int, _ start: Int) throws(Msgpack.MessagePack.Error) -> Range<Int> {
        guard let count = Int(exactly: length), count <= bytes.count - cursor else {
            throw .truncated(offset: start)
        }
        defer { cursor += count }
        return cursor..<cursor + count
    }
}
