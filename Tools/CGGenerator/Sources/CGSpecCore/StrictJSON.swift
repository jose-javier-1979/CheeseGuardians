import Foundation

/// Used only after Foundation validates JSON syntax. Tracks object keys at each depth,
/// including escaped spellings of the same key. Bounds recursion and string scanning.
struct StrictJSON {
    private let bytes: [UInt8]
    private var cursor = 0

    static func rejectDuplicateKeys(_ data: Data) throws {
        var scan = StrictJSON(bytes: Array(data))
        try scan.value(depth: 0)
        scan.whitespace()
        guard scan.cursor == scan.bytes.count else { throw SpecError.invalid("Trailing JSON bytes.") }
    }

    private mutating func whitespace() {
        while cursor < bytes.count && [9, 10, 13, 32].contains(bytes[cursor]) { cursor += 1 }
    }
    private mutating func take(_ byte: UInt8) -> Bool {
        whitespace()
        guard cursor < bytes.count, bytes[cursor] == byte else { return false }
        cursor += 1
        return true
    }
    private mutating func require(_ byte: UInt8) throws {
        guard take(byte) else { throw SpecError.invalid("Unexpected JSON token.") }
    }
    private mutating func string() throws -> String {
        whitespace()
        let start = cursor
        try require(34)
        while cursor < bytes.count {
            let byte = bytes[cursor]
            cursor += 1
            if byte == 92 {
                guard cursor < bytes.count else { break }
                cursor += 1
            } else if byte == 34 {
                return try JSONDecoder().decode(String.self, from: Data(bytes[start..<cursor]))
            }
        }
        throw SpecError.invalid("Unterminated JSON string.")
    }
    private mutating func value(depth: Int) throws {
        guard depth <= 32 else { throw SpecError.invalid("JSON nesting exceeds 32.") }
        whitespace()
        guard cursor < bytes.count else { throw SpecError.invalid("Missing JSON value.") }
        switch bytes[cursor] {
        case 123:
            try require(123)
            if take(125) { return }
            var keys = Set<String>()
            repeat {
                let key = try string()
                guard keys.insert(key).inserted else { throw SpecError.invalid("Duplicate JSON key: \(key)") }
                try require(58)
                try value(depth: depth + 1)
            } while take(44)
            try require(125)
        case 91:
            try require(91)
            if take(93) { return }
            repeat { try value(depth: depth + 1) } while take(44)
            try require(93)
        case 34:
            _ = try string()
        default:
            let start = cursor
            while cursor < bytes.count && ![9, 10, 13, 32, 44, 93, 125].contains(bytes[cursor]) { cursor += 1 }
            guard cursor > start else { throw SpecError.invalid("Missing JSON primitive.") }
        }
    }
}
