struct Fonts {
    static let types: [FontResolvable.Type] = [Metropolis.self]
    
    static func register() {
        types.forEach { $0.register() }
    }
}

struct Metropolis: FontResolvable {
    static let medium = Metropolis(typeFace: "Medium")
    static let semibold = Metropolis(typeFace: "SemiBold")
    static let bold = Metropolis(typeFace: "Bold")
    
    private let typeFace: String
    
    let fileExtension = "otf"
    
    var name: String {
        "Metropolis-" + typeFace
    }
    
    var filename: String {
        "Metropolis-" + typeFace
    }
    
    static var all: [Self] {
        [.semibold, .bold, .medium]
    }
}
