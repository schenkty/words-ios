import Foundation

extension Array {
    
    func rearrange(whereFrom fromIndex: (Element) -> Bool, toIndex: Int) throws -> Self {
        guard let from = firstIndex(where: fromIndex) else {
            throw NSError(domain: "Index not found", code: 0)
        }
        return try rearrange(fromIndex: from, toIndex: toIndex)
    }
    
    func rearrange(fromIndex: Int, toIndex: Int) throws -> Self {
        guard indices.contains(fromIndex), indices.contains(toIndex) else {
            throw NSError(domain: "Index out of range", code: 0)
        }
        var copy = self
        let element = copy.remove(at: fromIndex)
        copy.insert(element, at: toIndex)
        return copy
    }
}
