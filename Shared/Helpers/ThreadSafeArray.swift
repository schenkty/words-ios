import Foundation

class ThreadSafeArray<T> {
    private var values: [T] = []
    private let queue = DispatchQueue(label: "ThreadSafeArray_\(UUID().uuidString)", attributes: .concurrent)

    var count: Int {
        queue.sync { values.count }
    }
    
    subscript(index: Int) -> T {
        get {
            queue.sync { values[index] }
        }
        set {
            queue.async(flags: .barrier) {
                self.values[index] = newValue
            }
        }
    }

    func append(_ item: T) {
        queue.async(flags: .barrier) {
            self.values.append(item)
        }
    }
}
