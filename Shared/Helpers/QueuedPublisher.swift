import Combine

final class QueuedPublisher<T: Equatable> {
    private var elements: CurrentValueSubject<[T], Never>
    private(set) lazy var next = elements.map(\.first).removeDuplicates().eraseToAnyPublisher()
    
    init(elements: [T] = []) {
        self.elements = CurrentValueSubject(elements)
    }
    
    var isEmpty: Bool {
        elements.value.isEmpty
    }
    
    var value: [T] {
        elements.value
    }
    
    var count: Int {
        elements.value.count
    }
    
    func filter(_ includes: @escaping (T) -> Bool) -> AnyPublisher<T?, Never> {
        elements
            .map { items in items.first { includes($0) } }
            .removeDuplicates()
            .eraseToAnyPublisher()
    }
    
    func add(_ value: T) {
        elements.value.append(value)
    }
    
    func consume(_ item: T) {
        elements.value.removeAll { $0 == item }
    }
    
    func consumeFirst() {
        _ = isEmpty ? nil : elements.value.removeFirst()
    }
}
