import Foundation
import AlgoliaSearchClient

struct UserSearchResult: Decodable, Identifiable {
    let id: String
    let username: String
    let name: String
}

final class SearchProvider {
    
    private let config: ConfigProvider
    private let env: StoreEnvironment
    private let logger = WordsLogger.search
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()
    
    init(config: ConfigProvider, env: StoreEnvironment) {
        self.config = config
        self.env = env
    }
    
    private var client: SearchClient {
        SearchClient(
            appID: .init(rawValue: config.value.algoliaAppId),
            apiKey: .init(rawValue: config.value.algoliaApiKey)
        )
    }
    
    func users(_ term: String, excludedUserIds: Set<String>?) async -> [UserSearchResult] {
        guard !term.isEmpty else {
            return []
        }
        
        let query = Query(term)
        
        let indexes = [IndexedQuery(indexName: .init(rawValue: env.postfix("users")), query: query)]
        
        var results = [UserSearchResult]()
        
        do {
            let response = try client.search(queries: indexes.map { MultiSearchQuery.hitsSearch($0) })
            
            for result in response.results {
                guard let hitsResponse = result.hitsResponse else { continue }
                
                for hit in hitsResponse.hits {
                    let data = try encoder.encode(hit.object)
                    let result = try decoder.decode(UserSearchResult.self, from: data)
                    if excludedUserIds == nil || excludedUserIds!.contains(result.id) == false {
                        results.append(result)
                    }
                }
            }
        } catch {
            logger.error("User search: \(error)")
        }
        
        return results
    }
}
