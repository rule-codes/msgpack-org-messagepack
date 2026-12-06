import Msgpack_Messagepack
import Testing

enum `Msgpack.MessagePack.Value Tests` {}

extension `Msgpack.MessagePack.Value Tests` {
    static func bytes(_ values: [UInt8]) -> [Byte] {
        [Byte](bitPatterns: values)
    }

    static func encoded(_ value: Msgpack.MessagePack.Value) -> [UInt8] {
        value.bytes.map(\.bitPattern)
    }

    static func header(_ value: Msgpack.MessagePack.Value, _ count: Int) -> [UInt8] {
        Array(encoded(value).prefix(count))
    }

    static func string(_ length: Int) -> Msgpack.MessagePack.Value {
        .string(String(repeating: "a", count: length))
    }

    static let integers: [(Msgpack.MessagePack.Integer, [UInt8])] = [
        (0, [0x00]),
        (127, [0x7f]),
        (128, [0xcc, 0x80]),
        (255, [0xcc, 0xff]),
        (256, [0xcd, 0x01, 0x00]),
        (65535, [0xcd, 0xff, 0xff]),
        (65536, [0xce, 0x00, 0x01, 0x00, 0x00]),
        (4_294_967_295, [0xce, 0xff, 0xff, 0xff, 0xff]),
        (4_294_967_296, [0xcf, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00]),
        (Msgpack.MessagePack.Integer(UInt64.max), [0xcf, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff]),
        (-1, [0xff]),
        (-32, [0xe0]),
        (-33, [0xd0, 0xdf]),
        (-128, [0xd0, 0x80]),
        (-129, [0xd1, 0xff, 0x7f]),
        (-32768, [0xd1, 0x80, 0x00]),
        (-32769, [0xd2, 0xff, 0xff, 0x7f, 0xff]),
        (-2_147_483_648, [0xd2, 0x80, 0x00, 0x00, 0x00]),
        (-2_147_483_649, [0xd3, 0xff, 0xff, 0xff, 0xff, 0x7f, 0xff, 0xff, 0xff]),
        (Msgpack.MessagePack.Integer(Int64.min), [0xd3, 0x80, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00]),
    ]

    static let strings: [(Int, [UInt8])] = [
        (0, [0xa0]),
        (31, [0xbf]),
        (32, [0xd9, 0x20]),
        (255, [0xd9, 0xff]),
        (256, [0xda, 0x01, 0x00]),
        (65535, [0xda, 0xff, 0xff]),
        (65536, [0xdb, 0x00, 0x01, 0x00, 0x00]),
    ]

    static let binaries: [(Int, [UInt8])] = [
        (0, [0xc4, 0x00]),
        (255, [0xc4, 0xff]),
        (256, [0xc5, 0x01, 0x00]),
        (65535, [0xc5, 0xff, 0xff]),
        (65536, [0xc6, 0x00, 0x01, 0x00, 0x00]),
    ]

    static let collections: [(Int, [UInt8], [UInt8])] = [
        (0, [0x90], [0x80]),
        (15, [0x9f], [0x8f]),
        (16, [0xdc, 0x00, 0x10], [0xde, 0x00, 0x10]),
        (65535, [0xdc, 0xff, 0xff], [0xde, 0xff, 0xff]),
        (65536, [0xdd, 0x00, 0x01, 0x00, 0x00], [0xdf, 0x00, 0x01, 0x00, 0x00]),
    ]

    static let extensions: [(Int, [UInt8])] = [
        (0, [0xc7, 0x00, 0x07]),
        (1, [0xd4, 0x07]),
        (2, [0xd5, 0x07]),
        (3, [0xc7, 0x03, 0x07]),
        (4, [0xd6, 0x07]),
        (8, [0xd7, 0x07]),
        (16, [0xd8, 0x07]),
        (17, [0xc7, 0x11, 0x07]),
        (255, [0xc7, 0xff, 0x07]),
        (256, [0xc8, 0x01, 0x00, 0x07]),
        (65535, [0xc8, 0xff, 0xff, 0x07]),
        (65536, [0xc9, 0x00, 0x01, 0x00, 0x00, 0x07]),
    ]

    @Suite
    struct `Writing` {
        @Test(arguments: `Msgpack.MessagePack.Value Tests`.integers)
        func `an integer is written in its smallest format`(_ integer: Msgpack.MessagePack.Integer, _ expected: [UInt8]) throws {
            #expect(`Msgpack.MessagePack.Value Tests`.encoded(.integer(integer)) == expected)
            #expect(try Msgpack.MessagePack.Value(decoding: `Msgpack.MessagePack.Value Tests`.bytes(expected)) == .integer(integer))
        }

        @Test
        func `nil, booleans and floats are written in their one format`() {
            #expect(`Msgpack.MessagePack.Value Tests`.encoded(nil) == [0xc0])
            #expect(`Msgpack.MessagePack.Value Tests`.encoded(.boolean(false)) == [0xc2])
            #expect(`Msgpack.MessagePack.Value Tests`.encoded(.boolean(true)) == [0xc3])
            #expect(`Msgpack.MessagePack.Value Tests`.encoded(.float32(1.5)) == [0xca, 0x3f, 0xc0, 0x00, 0x00])
            #expect(`Msgpack.MessagePack.Value Tests`.encoded(1.5) == [0xcb, 0x3f, 0xf8, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00])
        }

        @Test(arguments: `Msgpack.MessagePack.Value Tests`.strings)
        func `a string length picks fixstr or str 8, 16 or 32`(_ length: Int, _ header: [UInt8]) throws {
            let value = `Msgpack.MessagePack.Value Tests`.string(length)
            let encoded = `Msgpack.MessagePack.Value Tests`.encoded(value)
            #expect(Array(encoded.prefix(header.count)) == header)
            #expect(encoded.count == header.count + length)
            #expect(try Msgpack.MessagePack.Value(decoding: value.bytes) == value)
        }

        @Test(arguments: `Msgpack.MessagePack.Value Tests`.binaries)
        func `a binary length picks bin 8, 16 or 32`(_ length: Int, _ header: [UInt8]) throws {
            let value = Msgpack.MessagePack.Value.binary([Byte](repeating: Byte(bitPattern: 0xab), count: length))
            let encoded = `Msgpack.MessagePack.Value Tests`.encoded(value)
            #expect(Array(encoded.prefix(header.count)) == header)
            #expect(encoded.count == header.count + length)
            #expect(try Msgpack.MessagePack.Value(decoding: value.bytes) == value)
        }

        @Test(arguments: `Msgpack.MessagePack.Value Tests`.collections)
        func `a count picks the fixed, 16 or 32 format of arrays and maps`(_ count: Int, _ array: [UInt8], _ map: [UInt8]) throws {
            let elements = Msgpack.MessagePack.Value.array([Msgpack.MessagePack.Value](repeating: nil, count: count))
            let pairs = Msgpack.MessagePack.Value.map([Msgpack.MessagePack.Pair](repeating: Msgpack.MessagePack.Pair(nil, .boolean(true)), count: count))
            #expect(`Msgpack.MessagePack.Value Tests`.header(elements, array.count) == array)
            #expect(`Msgpack.MessagePack.Value Tests`.encoded(elements).count == array.count + count)
            #expect(`Msgpack.MessagePack.Value Tests`.header(pairs, map.count) == map)
            #expect(`Msgpack.MessagePack.Value Tests`.encoded(pairs).count == map.count + 2 * count)
            #expect(try Msgpack.MessagePack.Value(decoding: elements.bytes) == elements)
            #expect(try Msgpack.MessagePack.Value(decoding: pairs.bytes) == pairs)
        }

        @Test(arguments: `Msgpack.MessagePack.Value Tests`.extensions)
        func `an extension length picks fixext or ext 8, 16 or 32`(_ length: Int, _ header: [UInt8]) throws {
            let value = Msgpack.MessagePack.Value.extension(
                Msgpack.MessagePack.Extension(type: 7, data: [Byte](repeating: Byte(bitPattern: 1), count: length))
            )
            let encoded = `Msgpack.MessagePack.Value Tests`.encoded(value)
            #expect(Array(encoded.prefix(header.count)) == header)
            #expect(encoded.count == header.count + length)
            #expect(try Msgpack.MessagePack.Value(decoding: value.bytes) == value)
        }
    }

    @Suite
    struct `Reading` {
        @Test
        func `the example of msgpack.org reads and writes back the same bytes`() throws {
            let input: [UInt8] = [
                0x82, 0xa7, 0x63, 0x6f, 0x6d, 0x70, 0x61, 0x63, 0x74, 0xc3,
                0xa6, 0x73, 0x63, 0x68, 0x65, 0x6d, 0x61, 0x00,
            ]
            let value = try Msgpack.MessagePack.Value(decoding: `Msgpack.MessagePack.Value Tests`.bytes(input))
            #expect(value == ["compact": .boolean(true), "schema": 0])
            #expect(`Msgpack.MessagePack.Value Tests`.encoded(value) == input)
        }

        @Test
        func `map keys keep their order and duplicates`() throws {
            let input: [UInt8] = [0x83, 0x02, 0xa1, 0x62, 0x01, 0xa1, 0x61, 0x02, 0xa1, 0x63]
            let value = try Msgpack.MessagePack.Value(decoding: `Msgpack.MessagePack.Value Tests`.bytes(input))
            #expect(value == .map([Msgpack.MessagePack.Pair(2, "b"), Msgpack.MessagePack.Pair(1, "a"), Msgpack.MessagePack.Pair(2, "c")]))
            #expect(`Msgpack.MessagePack.Value Tests`.encoded(value) == input)
        }

        @Test
        func `a string that is not UTF-8 is refused by the tree, and its bytes are left to the reader`() throws {
            let input = `Msgpack.MessagePack.Value Tests`.bytes([0x91, 0xa2, 0xc3, 0x28])
            #expect(throws: Msgpack.MessagePack.Value.Error.utf8(offset: 1)) {
                _ = try Msgpack.MessagePack.Value(decoding: input)
            }
            var reader = Msgpack.MessagePack.Reader(input)
            #expect(try reader.next() == .array(count: 1))
            #expect(try reader.next() == .string(2..<4))
        }

        @Test
        func `a value followed by more bytes is refused`() {
            #expect(throws: Msgpack.MessagePack.Value.Error.trailing(offset: 1)) {
                _ = try Msgpack.MessagePack.Value(decoding: `Msgpack.MessagePack.Value Tests`.bytes([0xc0, 0xc0]))
            }
        }

        @Test
        func `a stream of values is read one at a time`() throws {
            var reader = Msgpack.MessagePack.Reader(`Msgpack.MessagePack.Value Tests`.bytes([0x01, 0x92, 0x02, 0x03, 0xc0]))
            #expect(try Msgpack.MessagePack.Value(reading: &reader) == 1)
            #expect(try Msgpack.MessagePack.Value(reading: &reader) == [2, 3])
            #expect(try Msgpack.MessagePack.Value(reading: &reader) == nil)
            #expect(reader.isAtEnd)
        }

        @Test
        func `the never used byte is refused inside a value`() {
            #expect(throws: Msgpack.MessagePack.Value.Error.read(.unused(offset: 2))) {
                _ = try Msgpack.MessagePack.Value(decoding: `Msgpack.MessagePack.Value Tests`.bytes([0x92, 0x01, 0xc1]))
            }
        }

        @Test
        func `a missing element is truncation at the end of the input`() {
            #expect(throws: Msgpack.MessagePack.Value.Error.read(.truncated(offset: 4))) {
                _ = try Msgpack.MessagePack.Value(decoding: `Msgpack.MessagePack.Value Tests`.bytes([0x92, 0x01, 0x92, 0x01]))
            }
        }

        @Test
        func `nesting is read to 512 levels and refused beyond`() throws {
            let deepest = [UInt8](repeating: 0x91, count: 512) + [0xc0]
            _ = try Msgpack.MessagePack.Value(decoding: `Msgpack.MessagePack.Value Tests`.bytes(deepest))
            #expect(throws: Msgpack.MessagePack.Value.Error.depth(offset: 512)) {
                _ = try Msgpack.MessagePack.Value(decoding: `Msgpack.MessagePack.Value Tests`.bytes([0x91] + deepest))
            }
        }

        @Test
        func `a larger format than needed is read and written back in the smallest`() throws {
            let cases: [([UInt8], [UInt8])] = [
                ([0xd0, 0x05], [0x05]),
                ([0xcd, 0x00, 0x7f], [0x7f]),
                ([0xd3, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff], [0xff]),
                ([0xd9, 0x01, 0x61], [0xa1, 0x61]),
                ([0xdc, 0x00, 0x01, 0xc0], [0x91, 0xc0]),
                ([0xc7, 0x01, 0x07, 0xaa], [0xd4, 0x07, 0xaa]),
            ]
            for (input, smallest) in cases {
                let value = try Msgpack.MessagePack.Value(decoding: `Msgpack.MessagePack.Value Tests`.bytes(input))
                #expect(`Msgpack.MessagePack.Value Tests`.encoded(value) == smallest)
            }
        }

        @Test
        func `a document with every format reads, writes and reads back equal`() throws {
            let value = try Msgpack.MessagePack.Value(decoding: `Msgpack.MessagePack.Value Tests`.bytes(`Msgpack.MessagePack.Reader Tests`.document))
            let written = value.bytes
            let again = try Msgpack.MessagePack.Value(decoding: written)
            #expect(again == value)
            #expect(again.bytes == written)
        }

        @Test
        func `bytes in the smallest form read and write back the same`() throws {
            let value: Msgpack.MessagePack.Value = [
                nil, .boolean(true), .boolean(false), 0, 127, 128, -1, -32, -33, .integer(Msgpack.MessagePack.Integer(UInt64.max)),
                .float32(-0.0), .float64(.infinity), .float64(Double(nan: 0x1234, signaling: false)),
                "", "héllo", .binary([Byte(bitPattern: 0)]),
                [[], [:], ["key": [1, 2, 3]]],
                .extension(Msgpack.MessagePack.Extension(type: -128, data: [])),
            ]
            let written = value.bytes
            let read = try Msgpack.MessagePack.Value(decoding: written)
            #expect(read == value)
            #expect(read.bytes == written)
        }
    }

    @Suite
    struct `Integer` {
        @Test
        func `an integer answers in the Swift type that holds it`() {
            #expect(Msgpack.MessagePack.Integer(-1).signed == -1)
            #expect(Msgpack.MessagePack.Integer(-1).unsigned == nil)
            #expect(Msgpack.MessagePack.Integer(UInt64.max).signed == nil)
            #expect(Msgpack.MessagePack.Integer(UInt64.max).unsigned == .max)
            #expect(Msgpack.MessagePack.Integer(Int64.min).signed == .min)
            #expect(Msgpack.MessagePack.Integer(Int64(5)) == Msgpack.MessagePack.Integer(UInt64(5)))
        }
    }
}
