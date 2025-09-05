import FirebaseFirestore

extension CollectionReference {
    func deleteAll(keepOne: Bool = false) async throws {
        let docs = try await getDocuments()
        
        var keptOne = false
        
        for doc in docs.documents {
            // keep one document to maintain index if desired
            if keepOne && !keptOne && doc.exists {
                keptOne = true
                continue
            }
            
            try await doc.reference.delete()
        }
    }
}
