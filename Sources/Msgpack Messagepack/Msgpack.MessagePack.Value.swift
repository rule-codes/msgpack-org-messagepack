public import Byte

extension Msgpack.MessagePack {

    public indirect enum Value: Sendable {

        case `nil`

        case boolean(Bool)

        case integer(Msgpack.MessagePack.Integer)

        case float32(Float)

        case float64(Double)

        case string(String)

        case binary([Byte])

        case array([Msgpack.MessagePack.Value])

        case map([Msgpack.MessagePack.Pair])

        case `extension`(Msgpack.MessagePack.Extension)
    }
}

extension Msgpack.MessagePack.Value {

    static let depth = 512

    public init(decoding bytes: [Byte]) throws(Error) {
        var reader = Msgpack.MessagePack.Reader(bytes)
        try self.init(reading: &reader)
        guard reader.isAtEnd else { throw .trailing(offset: reader.offset) }
    }

    public init(reading reader: inout Msgpack.MessagePack.Reader) throws(Error) {
        var frames: [Frame] = []
        while true {
            let start = reader.offset
            let token: Msgpack.MessagePack.Token
            do throws(Msgpack.MessagePack.Error) {
                guard let next = try reader.next() else {
                    throw .truncated(offset: start)
                }
                token = next
            } catch {
                throw .read(error)
            }
            var value: Self
            switch token {
            case .nil:
                value = .nil

            case .boolean(let boolean):
                value = .boolean(boolean)

            case .signed(let signed):
                value = .integer(Msgpack.MessagePack.Integer(signed))

            case .unsigned(let unsigned):
                value = .integer(Msgpack.MessagePack.Integer(unsigned))

            case .float32(let float):
                value = .float32(float)

            case .float64(let double):
                value = .float64(double)

            case .string(let range):
                guard let string = String(validating: reader.bytes[range].lazy.map(\.bitPattern), as: UTF8.self) else {
                    throw .utf8(offset: start)
                }
                value = .string(string)

            case .binary(let range):
                value = .binary(Array(reader.bytes[range]))

            case .extension(let type, let range):
                value = .extension(Msgpack.MessagePack.Extension(type: type, data: Array(reader.bytes[range])))

            case .array(let count):
                guard count > 0 else {
                    value = .array([])
                    break
                }
                guard frames.count < Self.depth else { throw .depth(offset: start) }
                frames.append(Frame(kind: .array, count: UInt64(count), limit: reader.bytes.count - reader.offset))
                continue

            case .map(let count):
                guard count > 0 else {
                    value = .map([])
                    break
                }
                guard frames.count < Self.depth else { throw .depth(offset: start) }
                frames.append(Frame(kind: .map, count: 2 * UInt64(count), limit: reader.bytes.count - reader.offset))
                continue
            }
            while let last = frames.indices.last {
                frames[last].elements.append(value)
                frames[last].remaining -= 1
                guard frames[last].remaining == 0 else { break }
                value = frames.removeLast().value
            }
            if frames.isEmpty {
                self = value
                return
            }
        }
    }
}

extension Msgpack.MessagePack.Value {

    public var bytes: [Byte] {
        var bytes: [Byte] = []
        encode(into: &bytes)
        return bytes
    }

    public func encode(into bytes: inout [Byte]) {
        switch self {
        case .nil:
            bytes.append(Byte(bitPattern: 0xc0))

        case .boolean(let boolean):
            bytes.append(Byte(bitPattern: boolean ? 0xc3 : 0xc2))

        case .integer(let integer):
            Self.encode(integer, into: &bytes)

        case .float32(let float):
            bytes.append(Byte(bitPattern: 0xca))
            Self.append(UInt64(float.bitPattern), width: 4, to: &bytes)

        case .float64(let double):
            bytes.append(Byte(bitPattern: 0xcb))
            Self.append(double.bitPattern, width: 8, to: &bytes)

        case .string(let string):
            let length = Self.length(string.utf8.count)
            switch length {
            case ...31:
                bytes.append(Byte(bitPattern: 0xa0 | UInt8(length)))

            case ...0xff:
                Self.header(0xd9, length, width: 1, to: &bytes)

            case ...0xffff:
                Self.header(0xda, length, width: 2, to: &bytes)

            default:
                Self.header(0xdb, length, width: 4, to: &bytes)
            }
            bytes.append(contentsOf: string.utf8.lazy.map(Byte.init(bitPattern:)))

        case .binary(let binary):
            Self.sized(0xc4, Self.length(binary.count), to: &bytes)
            bytes.append(contentsOf: binary)

        case .array(let elements):
            Self.counted(0x90, 0xdc, Self.length(elements.count), to: &bytes)
            for element in elements {
                element.encode(into: &bytes)
            }

        case .map(let pairs):
            Self.counted(0x80, 0xde, Self.length(pairs.count), to: &bytes)
            for pair in pairs {
                pair.key.encode(into: &bytes)
                pair.value.encode(into: &bytes)
            }

        case .extension(let `extension`):
            let length = Self.length(`extension`.data.count)
            switch length {
            case 1:
                bytes.append(Byte(bitPattern: 0xd4))

            case 2:
                bytes.append(Byte(bitPattern: 0xd5))

            case 4:
                bytes.append(Byte(bitPattern: 0xd6))

            case 8:
                bytes.append(Byte(bitPattern: 0xd7))

            case 16:
                bytes.append(Byte(bitPattern: 0xd8))

            default:
                Self.sized(0xc7, length, to: &bytes)
            }
            bytes.append(Byte(bitPattern: UInt8(bitPattern: `extension`.type)))
            bytes.append(contentsOf: `extension`.data)
        }
    }

    private static func encode(_ integer: Msgpack.MessagePack.Integer, into bytes: inout [Byte]) {
        let magnitude = integer.magnitude
        if !integer.negative {
            switch magnitude {
            case ...0x7f:
                bytes.append(Byte(bitPattern: UInt8(magnitude)))

            case ...0xff:
                header(0xcc, magnitude, width: 1, to: &bytes)

            case ...0xffff:
                header(0xcd, magnitude, width: 2, to: &bytes)

            case ...0xffff_ffff:
                header(0xce, magnitude, width: 4, to: &bytes)

            default:
                header(0xcf, magnitude, width: 8, to: &bytes)
            }
            return
        }
        let pattern = 0 &- magnitude
        switch magnitude {
        case ...32:
            bytes.append(Byte(bitPattern: UInt8(truncatingIfNeeded: pattern)))

        case ...0x80:
            header(0xd0, pattern, width: 1, to: &bytes)

        case ...0x8000:
            header(0xd1, pattern, width: 2, to: &bytes)

        case ...0x8000_0000:
            header(0xd2, pattern, width: 4, to: &bytes)

        default:
            header(0xd3, pattern, width: 8, to: &bytes)
        }
    }

    private static func length(_ count: Int) -> UInt64 {
        guard let length = UInt64(exactly: count), length <= 0xffff_ffff else {
            preconditionFailure("MessagePack holds at most 2^32 - 1 bytes, elements or pairs in one value")
        }
        return length
    }

    private static func sized(_ format: UInt8, _ length: UInt64, to bytes: inout [Byte]) {
        switch length {
        case ...0xff:
            header(format, length, width: 1, to: &bytes)

        case ...0xffff:
            header(format + 1, length, width: 2, to: &bytes)

        default:
            header(format + 2, length, width: 4, to: &bytes)
        }
    }

    private static func counted(_ fixed: UInt8, _ format: UInt8, _ count: UInt64, to bytes: inout [Byte]) {
        switch count {
        case ...15:
            bytes.append(Byte(bitPattern: fixed | UInt8(count)))

        case ...0xffff:
            header(format, count, width: 2, to: &bytes)

        default:
            header(format + 1, count, width: 4, to: &bytes)
        }
    }

    private static func header(_ format: UInt8, _ value: UInt64, width: Int, to bytes: inout [Byte]) {
        bytes.append(Byte(bitPattern: format))
        append(value, width: width, to: &bytes)
    }

    private static func append(_ value: UInt64, width: Int, to bytes: inout [Byte]) {
        for shift in stride(from: (width - 1) * 8, through: 0, by: -8) {
            bytes.append(Byte(bitPattern: UInt8(truncatingIfNeeded: value >> UInt64(shift))))
        }
    }
}

extension Msgpack.MessagePack.Value: Equatable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.nil, .nil):
            true

        case (.boolean(let left), .boolean(let right)):
            left == right

        case (.integer(let left), .integer(let right)):
            left == right

        case (.float32(let left), .float32(let right)):
            left.bitPattern == right.bitPattern

        case (.float64(let left), .float64(let right)):
            left.bitPattern == right.bitPattern

        case (.string(let left), .string(let right)):
            left.utf8.elementsEqual(right.utf8)

        case (.binary(let left), .binary(let right)):
            left == right

        case (.array(let left), .array(let right)):
            left == right

        case (.map(let left), .map(let right)):
            left == right

        case (.extension(let left), .extension(let right)):
            left == right

        default:
            false
        }
    }
}

extension Msgpack.MessagePack.Value: ExpressibleByNilLiteral {

    public init(nilLiteral: ()) {
        self = .nil
    }
}

extension Msgpack.MessagePack.Value: ExpressibleByIntegerLiteral {

    public init(integerLiteral value: Int64) {
        self = .integer(Msgpack.MessagePack.Integer(value))
    }
}

extension Msgpack.MessagePack.Value: ExpressibleByFloatLiteral {

    public init(floatLiteral value: Double) {
        self = .float64(value)
    }
}

extension Msgpack.MessagePack.Value: ExpressibleByStringLiteral {

    public init(stringLiteral value: String) {
        self = .string(value)
    }
}

extension Msgpack.MessagePack.Value: ExpressibleByArrayLiteral {

    public init(arrayLiteral elements: Msgpack.MessagePack.Value...) {
        self = .array(elements)
    }
}

extension Msgpack.MessagePack.Value: ExpressibleByDictionaryLiteral {

    public init(dictionaryLiteral elements: (Msgpack.MessagePack.Value, Msgpack.MessagePack.Value)...) {
        self = .map(elements.map { Msgpack.MessagePack.Pair($0.0, $0.1) })
    }
}
