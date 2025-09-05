//
//  ChunkedArray.swift
//  Words
//
//  Created by Ty Schenk on 2/7/25.
//

extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}
