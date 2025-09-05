import SwiftUI

protocol FontResolvable {
    var name: String { get }
    var filename: String { get }
    var fileExtension: String { get }
    static var all: [Self] { get }
}

extension FontResolvable {
    static func register() {
        all.forEach { $0.register() }
    }
    
    #if DEBUG
    static func printFonts() {
        for family in UIFont.familyNames.sorted() {
            print("Family: \(family)")
            
            let names = UIFont.fontNames(forFamilyName: family)
            for fontName in names {
                print("- \(fontName)")
            }
        }
    }
    #endif
}

extension FontResolvable {
    func resolve(with size: CGFloat, relativeTo textStyle: Font.TextStyle) -> Font {
        .custom(name, size: size, relativeTo: textStyle)
    }
    
    func register() {
        guard let fontURL = Bundle.main.url(forResource: filename, withExtension: fileExtension),
              let fontDataProvider = CGDataProvider(url: fontURL as CFURL),
              let font = CGFont(fontDataProvider) else {
            fatalError("Couldn't create font from data. Filename: \(filename).\(fileExtension)")
        }
        
        var error: Unmanaged<CFError>?
        
        CTFontManagerRegisterGraphicsFont(font, &error)
    }
}
