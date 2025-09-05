import Foundation
import FirebaseStorage
import AVFoundation

final class ImageStore {
    
    private let environment: StoreEnvironment
    private lazy var storage = Storage.storage()
    private let fileExtension = "jpeg"
    private var urlCache = ThreadSafeDictionary<String, URL>()

    enum Size: String, CaseIterable {
        case small
        case big
        
        var value: CGSize {
            switch self {
            case .big: return CGSize(width: 180 * 3, height: 180 * 3)
            case .small: return CGSize(width: 50 * 3, height: 50 * 3)
            }
        }
    }
    
    init(environment: StoreEnvironment) {
        self.environment = environment
    }
    
    func checkCache(for id: String?, size: Size) -> URL? {
        guard let id else { return nil }
        return checkCache(fileName: storageFilename(for: size, id: id))
    }
    
    private func checkCache(fileName: String) -> URL? {
        urlCache[fileName]
    }
    
    func url(for id: String, size: Size) async throws -> URL {
        let fileName = storageFilename(for: size, id: id)

        if let cachedUrl = checkCache(fileName: fileName) { return cachedUrl }

        let url = try await storage.reference().child(fileName).downloadURL()
        urlCache[fileName] = url
        return url
    }
    
    func upload(images: [WordsImage], size: Size) async throws -> [String] {
        var results = [String]()
        
        for image in images {
            let id = UUID().uuidString
            try await upload(image, for: size, id: id)
            results.append(id)
        }
        
        return results
    }
    
    func upload(image: WordsImage) async throws -> String {
        let id = UUID().uuidString
        
        for size in Size.allCases {
            try await self.upload(image, for: size, id: id)
        }
        
        return id
    }
    
    func deletePhotosIfNeeded(for id: String?) {
        guard let id else { return }
        
        Task {
            try await deletePhotosIfNeeded(for: id)
        }
    }
    
    func deletePhotosIfNeeded(for id: String) async throws {
        for size in Size.allCases {
            let fileName = storageFilename(for: size, id: id)
            urlCache.removeValue(forKey: fileName)
            try await deleteImage(fileName: fileName)
        }
    }
    
    private func delete(imageIds: [String], size: Size) {
        for imageId in imageIds {
            Task {
                let fileName = storageFilename(for: size, id: imageId)
                urlCache.removeValue(forKey: fileName)
                try await deleteImage(fileName: fileName)
            }
        }
    }
    
    private func deleteImage(fileName: String) async throws {
        urlCache.removeValue(forKey: fileName)
        try await storage.reference().child(fileName).delete()
    }
    
    @discardableResult
    private func upload(_ image: WordsImage, for size: Size, id: String) async throws -> URL {
        guard let data = image.resize(targetSize: size.value).jpegData(compressionQuality: 1) else {
            throw NSError(domain: "", code: 0)
        }
        
        let fileName = storageFilename(for: size, id: id)
        let storageReference = storage.reference().child(fileName)
        
        let metadata = StorageMetadata()
        metadata.contentType = "image/\(fileExtension)"

        _ = try await storageReference.putDataAsync(data, metadata: metadata)
        
        return try await storageReference.downloadURL()
    }
    
    private func storageFilename(for size: Size, id: String) -> String {
        environment.prefix + id + "_\(size.rawValue)" + ".\(fileExtension)"
    }
}
