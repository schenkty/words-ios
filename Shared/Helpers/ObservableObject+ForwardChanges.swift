import Combine

extension ObservableObject where Self.ObjectWillChangePublisher == ObservableObjectPublisher {
    func forwardUpdates<Receiver: ObservableObject>(to receiver: Receiver, store: inout Set<AnyCancellable>)
    where Receiver.ObjectWillChangePublisher == ObservableObjectPublisher {
        objectWillChange
            .sink { [weak receiver] in receiver?.objectWillChange.send() }
            .store(in: &store)
    }
}
