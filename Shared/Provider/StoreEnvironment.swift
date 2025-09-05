enum StoreEnvironment: String, CaseIterable, Identifiable, Codable {
    
    var id: Self { self }
    
    case production
    case test
    
    var prefix: String {
        switch self {
        case .production: return ""
        case .test: return "\(rawValue)_"
        }
    }
    
    var postfix: String {
        switch self {
        case .production: return ""
        case .test: return "_\(rawValue)"
        }
    }
    
    var isTest: Bool {
        self == .test
    }
    
    func postfix(_ input: String) -> String {
        input + postfix
    }
}

