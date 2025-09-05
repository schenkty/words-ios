//  Version.swift

struct Version: Comparable {
    let parts: [Int]

    init(_ version: String) {
        self.parts = version.split(separator: ".").map { Int($0) ?? 0 }
    }

    static func < (lhs: Version, rhs: Version) -> Bool {
        let maxCount = max(lhs.parts.count, rhs.parts.count)
        for i in 0..<maxCount {
            let l = i < lhs.parts.count ? lhs.parts[i] : 0
            let r = i < rhs.parts.count ? rhs.parts[i] : 0
            if l != r { return l < r }
        }
        return false
    }

    static func == (lhs: Version, rhs: Version) -> Bool {
        lhs.parts == rhs.parts
    }
}
