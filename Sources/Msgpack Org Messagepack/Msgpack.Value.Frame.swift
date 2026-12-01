extension Msgpack.Value {

    struct Frame {

        let kind: Kind

        var remaining: UInt64

        var elements: [Msgpack.Value]

        init(kind: Kind, count: UInt64, limit: Int) {
            self.kind = kind
            self.remaining = count
            self.elements = []
            self.elements.reserveCapacity(min(Int(clamping: count), limit))
        }
    }
}

extension Msgpack.Value.Frame {

    var value: Msgpack.Value {
        switch kind {
        case .array:
            return .array(elements)

        case .map:
            let pairs = stride(from: 0, to: elements.count, by: 2).map { index in
                Msgpack.Pair(elements[index], elements[index + 1])
            }
            return .map(pairs)
        }
    }
}
