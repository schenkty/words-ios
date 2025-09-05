extension Array {
    func randomElement(
        excluding shouldExclude: ((Element) -> Bool)
    ) -> Element {
        filter { !shouldExclude($0) }.randomElement()!
    }
}
