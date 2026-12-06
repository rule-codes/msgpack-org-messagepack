import Msgpack_Messagepack
import Testing

enum `Msgpack.MessagePack.Reader Tests` {}

extension `Msgpack.MessagePack.Reader Tests` {
    static func bytes(_ values: [UInt8]) -> [Byte] {
        [Byte](bitPatterns: values)
    }

    static func token(_ values: [UInt8]) throws(Msgpack.MessagePack.Error) -> Msgpack.MessagePack.Token? {
        var reader = Msgpack.MessagePack.Reader(bytes(values))
        let token = try reader.next()
        #expect(reader.isAtEnd)
        return token
    }

    static let formats: [([UInt8], Msgpack.MessagePack.Token)] = [
        ([0x00], .unsigned(0)),
        ([0x7f], .unsigned(127)),
        ([0x80], .map(count: 0)),
        ([0x8f], .map(count: 15)),
        ([0x90], .array(count: 0)),
        ([0x9f], .array(count: 15)),
        ([0xa0], .string(1..<1)),
        ([0xa2, 0x61, 0x62], .string(1..<3)),
        ([0xc0], .nil),
        ([0xc2], .boolean(false)),
        ([0xc3], .boolean(true)),
        ([0xc4, 0x01, 0xff], .binary(2..<3)),
        ([0xc5, 0x00, 0x01, 0xff], .binary(3..<4)),
        ([0xc6, 0x00, 0x00, 0x00, 0x01, 0xff], .binary(5..<6)),
        ([0xc7, 0x01, 0x05, 0xaa], .extension(type: 5, data: 3..<4)),
        ([0xc8, 0x00, 0x01, 0xfb, 0xaa], .extension(type: -5, data: 4..<5)),
        ([0xc9, 0x00, 0x00, 0x00, 0x01, 0x05, 0xaa], .extension(type: 5, data: 6..<7)),
        ([0xca, 0x3f, 0xc0, 0x00, 0x00], .float32(1.5)),
        ([0xcb, 0x3f, 0xf8, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00], .float64(1.5)),
        ([0xcc, 0xff], .unsigned(255)),
        ([0xcd, 0xff, 0xff], .unsigned(65535)),
        ([0xce, 0xff, 0xff, 0xff, 0xff], .unsigned(4_294_967_295)),
        ([0xcf, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff], .unsigned(.max)),
        ([0xd0, 0x80], .signed(-128)),
        ([0xd1, 0x80, 0x00], .signed(-32768)),
        ([0xd2, 0x80, 0x00, 0x00, 0x00], .signed(-2_147_483_648)),
        ([0xd3, 0x80, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00], .signed(.min)),
        ([0xd4, 0x01, 0xaa], .extension(type: 1, data: 2..<3)),
        ([0xd5, 0x01, 0xaa, 0xbb], .extension(type: 1, data: 2..<4)),
        ([0xd6, 0x01] + [UInt8](repeating: 0, count: 4), .extension(type: 1, data: 2..<6)),
        ([0xd7, 0x01] + [UInt8](repeating: 0, count: 8), .extension(type: 1, data: 2..<10)),
        ([0xd8, 0x01] + [UInt8](repeating: 0, count: 16), .extension(type: 1, data: 2..<18)),
        ([0xd9, 0x01, 0x78], .string(2..<3)),
        ([0xda, 0x00, 0x01, 0x78], .string(3..<4)),
        ([0xdb, 0x00, 0x00, 0x00, 0x01, 0x78], .string(5..<6)),
        ([0xdc, 0xff, 0xff], .array(count: 65535)),
        ([0xdd, 0xff, 0xff, 0xff, 0xff], .array(count: .max)),
        ([0xde, 0xff, 0xff], .map(count: 65535)),
        ([0xdf, 0xff, 0xff, 0xff, 0xff], .map(count: .max)),
        ([0xe0], .signed(-32)),
        ([0xff], .signed(-1)),
    ]

    static let document: [UInt8] =
        ([
            [0xdc, 0x00, 0x25],
            [0x05],
            [0x81, 0xa1, 0x6b, 0x01],
            [0x92, 0xc0, 0xc2],
            [0xa3, 0x61, 0x62, 0x63],
            [0xc0, 0xc2, 0xc3],
            [0xc4, 0x01, 0xff],
            [0xc5, 0x00, 0x01, 0xff],
            [0xc6, 0x00, 0x00, 0x00, 0x01, 0xff],
            [0xc7, 0x01, 0x05, 0xaa],
            [0xc8, 0x00, 0x01, 0x05, 0xaa],
            [0xc9, 0x00, 0x00, 0x00, 0x01, 0x05, 0xaa],
            [0xca, 0x3f, 0xc0, 0x00, 0x00],
            [0xcb, 0x3f, 0xf8, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00],
            [0xcc, 0xff],
            [0xcd, 0xff, 0xff],
            [0xce, 0xff, 0xff, 0xff, 0xff],
            [0xcf, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff],
            [0xd0, 0x80],
            [0xd1, 0x80, 0x00],
            [0xd2, 0x80, 0x00, 0x00, 0x00],
            [0xd3, 0x80, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00],
            [0xd4, 0x01, 0xaa],
            [0xd5, 0x01, 0xaa, 0xbb],
            [0xd6, 0x01, 0x01, 0x02, 0x03, 0x04],
            [0xd7, 0x01, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08],
            [0xd8, 0x01], [UInt8](1...16),
            [0xd9, 0x01, 0x78],
            [0xda, 0x00, 0x01, 0x78],
            [0xdb, 0x00, 0x00, 0x00, 0x01, 0x78],
            [0xdc, 0x00, 0x01, 0x01],
            [0xdd, 0x00, 0x00, 0x00, 0x01, 0x01],
            [0xde, 0x00, 0x01, 0x01, 0x02],
            [0xdf, 0x00, 0x00, 0x00, 0x01, 0x01, 0x02],
            [0xe0, 0xff],
        ] as [[UInt8]]).flatMap { $0 }

    @Suite
    struct `Reader` {
        @Test(arguments: `Msgpack.MessagePack.Reader Tests`.formats)
        func `every format is read as one token`(_ input: [UInt8], _ expected: Msgpack.MessagePack.Token) throws {
            #expect(try `Msgpack.MessagePack.Reader Tests`.token(input) == expected)
        }

        @Test
        func `the end of the input is nil, not an error`() throws {
            var reader = Msgpack.MessagePack.Reader([])
            #expect(try reader.next() == nil)
            #expect(reader.isAtEnd)
        }

        @Test
        func `an array of strings is skimmed as ranges of the input`() throws {
            let input = `Msgpack.MessagePack.Reader Tests`.bytes([0x92, 0xa1, 0x61, 0xa2, 0x62, 0x63])
            var reader = Msgpack.MessagePack.Reader(input)
            #expect(try reader.next() == .array(count: 2))
            #expect(try reader.next() == .string(2..<3))
            #expect(try reader.next() == .string(4..<6))
            #expect(try reader.next() == nil)
        }

        @Test
        func `skip passes over one whole value`() throws {
            let input = `Msgpack.MessagePack.Reader Tests`.bytes([0x93, 0xa1, 0x61, 0x92, 0x01, 0x81, 0x02, 0x03, 0xc3, 0xc0])
            var reader = Msgpack.MessagePack.Reader(input)
            try reader.skip()
            #expect(reader.offset == 9)
            #expect(try reader.next() == .nil)
        }

        @Test
        func `the never used byte is refused with its offset`() throws {
            #expect(throws: Msgpack.MessagePack.Error.unused(offset: 0)) {
                _ = try `Msgpack.MessagePack.Reader Tests`.token([0xc1])
            }
            var reader = Msgpack.MessagePack.Reader(`Msgpack.MessagePack.Reader Tests`.bytes([0x92, 0x01, 0xc1]))
            #expect(try reader.next() == .array(count: 2))
            #expect(try reader.next() == .unsigned(1))
            #expect(throws: Msgpack.MessagePack.Error.unused(offset: 2)) {
                _ = try reader.next()
            }
            #expect(reader.offset == 2)
        }

        @Test
        func `a cut short token is refused at its own offset and leaves the reader where it was`() throws {
            var reader = Msgpack.MessagePack.Reader(`Msgpack.MessagePack.Reader Tests`.bytes([0xc0, 0xdb, 0x00, 0x00, 0x00, 0x05, 0x61]))
            #expect(try reader.next() == .nil)
            #expect(throws: Msgpack.MessagePack.Error.truncated(offset: 1)) {
                _ = try reader.next()
            }
            #expect(reader.offset == 1)
        }

        @Test
        func `a length past the end is truncation, even at the largest length`() throws {
            #expect(throws: Msgpack.MessagePack.Error.truncated(offset: 0)) {
                _ = try `Msgpack.MessagePack.Reader Tests`.token([0xc6, 0xff, 0xff, 0xff, 0xff])
            }
            #expect(throws: Msgpack.MessagePack.Error.truncated(offset: 0)) {
                _ = try `Msgpack.MessagePack.Reader Tests`.token([0xc9, 0xff, 0xff, 0xff, 0xff, 0x01])
            }
        }

        @Test
        func `every prefix of a document with every format is truncated, never a trap`() throws {
            let document = `Msgpack.MessagePack.Reader Tests`.document
            var whole = Msgpack.MessagePack.Reader(`Msgpack.MessagePack.Reader Tests`.bytes(document))
            try whole.skip()
            #expect(whole.isAtEnd)
            document.indices.forEach { (length: Int) in
                let prefix = `Msgpack.MessagePack.Reader Tests`.bytes(Array(document[..<length]))
                var reader = Msgpack.MessagePack.Reader(prefix)
                do throws(Msgpack.MessagePack.Error) {
                    try reader.skip()
                    Issue.record("prefix \(length) skipped")
                } catch .truncated(let offset) {
                    #expect(offset <= length)
                } catch {
                    Issue.record("unexpected \(error) at prefix \(length)")
                }
                var tokens = Msgpack.MessagePack.Reader(prefix)
                do throws(Msgpack.MessagePack.Error) {
                    while try tokens.next() != nil {}
                } catch .truncated(let offset) {
                    #expect(offset == tokens.offset)
                    #expect(offset < length)
                } catch {
                    Issue.record("unexpected \(error) at prefix \(length)")
                }
                do throws(Msgpack.MessagePack.Value.Error) {
                    _ = try Msgpack.MessagePack.Value(decoding: prefix)
                    Issue.record("prefix \(length) decoded")
                } catch .read(.truncated(let offset)) {
                    #expect(offset <= length)
                } catch {
                    Issue.record("unexpected \(error) at prefix \(length)")
                }
            }
        }
    }
}
