import SwiftUI

extension Binding where Value == Optional<String> {
    func unwrapped() -> Binding<String> {
        .init(
            get: { wrappedValue ?? "" },
            set: { wrappedValue = $0 }
        )
    }
}

extension Binding where Value == Optional<Array<String>> {
    func unwrapped() -> Binding<Array<String>> {
        .init(
            get: { wrappedValue ?? [] },
            set: { wrappedValue = $0 }
        )
    }
}

extension Binding where Value == Array<String> {
    func indexed(at index: Int) -> Binding<String> {
        .init(
            get: { wrappedValue[safe: index] ?? "" },
            set: {
                // ensure index exists
                while !wrappedValue.indices.contains(index) {
                    wrappedValue.append("")
                }
                wrappedValue[index] = $0
            }
        )
    }
}
