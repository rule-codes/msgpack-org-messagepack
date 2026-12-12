#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Msgpack_Messagepack
    import Testing

    extension Allocations {
        nonisolated(unsafe) static let msgpack7: Msgpack.MessagePack.Value = Msgpack.MessagePack.Value.`nil`
        nonisolated(unsafe) static let msgpack14: (Msgpack.MessagePack.Value, Msgpack.MessagePack.Value) = (Self.msgpack7, Self.msgpack7)

        @Test
        func `Msgpack.MessagePack.Value.init(dictionaryLiteral:) allocates 1`() {
            Self.record("Msgpack.MessagePack.Value.init(dictionaryLiteral:)", expected: 1) { Benchmark.consume(Msgpack.MessagePack.Value(dictionaryLiteral: Self.msgpack14)) }
        }
    }
#endif
