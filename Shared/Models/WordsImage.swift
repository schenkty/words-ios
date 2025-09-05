import CoreTransferable

#if os(iOS)
import UIKit

typealias WordsImage = UIImage

extension WordsImage: @retroactive Transferable {
    
    enum TransferError: Error {
        case importFailed
    }
    
    public static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(importedContentType: .image) { data in
            #if canImport(UIKit)
                guard let uiImage = UIImage(data: data) else {
                    throw TransferError.importFailed
                }
                return uiImage
            #else
                throw TransferError.importFailed
            #endif
        }
    }
}

#elseif os(macOS)
import AppKit
typealias WordsImage = NSImage

extension NSImage: @unchecked @retroactive Sendable {
    func jpegData(compressionQuality: CGFloat) -> Data? {
        guard let tiffRepresentation = self.tiffRepresentation,
              let bitmapImage = NSBitmapImageRep(data: tiffRepresentation) else {
            return nil
        }
        
        let jpegData = bitmapImage.representation(using: .jpeg, properties: [.compressionFactor: compressionQuality])
        return jpegData
    }
}
#endif

extension WordsImage {
    
    func resize(targetSize: CGSize) -> WordsImage {
        let widthRatio  = targetSize.width  / size.width
        let heightRatio = targetSize.height / size.height
        
        var newSize: CGSize
        if(widthRatio > heightRatio) {
            newSize = CGSize(width: size.width * heightRatio, height: size.height * heightRatio)
        } else {
            newSize = CGSize(width: size.width * widthRatio,  height: size.height * widthRatio)
        }
        
        let rect = CGRect(x: 0, y: 0, width: newSize.width, height: newSize.height)
        
        #if os(iOS)
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        draw(in: rect)
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return newImage!
        #elseif os(macOS)
        let newImage = NSImage(size: newSize)
        newImage.lockFocus()
        draw(
            in: rect,
            from: NSRect(origin: .zero, size: size),
            operation: .copy,
            fraction: 1.0
        )
        newImage.unlockFocus()
        return newImage
        #endif
    }
}
