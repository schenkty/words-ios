//
//  HttpEngine.swift
//  Words
//
//  Created by Ty Schenk on 1/23/25.
//

import Foundation

final class HttpEngine {
    
    private let decoder = JSONDecoder()
    
    private let baseUrl: String
    
    init(baseUrl: String) {
        self.baseUrl = baseUrl
    }
    
    func performRequest<T: Decodable>(
        path: String,
        contentType: String = "application/json",
        httpMethod: String = "GET",
        auth: String? = nil,
        idempotencyKey: String? = nil,
        body: Encodable? = nil,
        bodyData: Data? = nil,
        timeoutInterval: TimeInterval = 30,
        errorMessage: String? = nil
    ) async throws -> T {
        var request = buildRequest(path: path, httpMethod: httpMethod, contentType: contentType, authToken: auth, timeoutInterval: timeoutInterval)
        
        if let idempotencyKey {
            request.addValue(idempotencyKey, forHTTPHeaderField: "Idempotency-Key")
        }
        
        if let body {
            request.httpBody = try JSONEncoder().encode(body)
        }
        if let bodyData {
            request.httpBody = bodyData
        }
        if body != nil && bodyData != nil {
            WordsLogger.api.warning("Request with duplicated body")
        }
        
        let (data, response) = try await execute(request)
        
        do {
            return try decode(data, errorMessage: errorMessage)
        } catch let error {
            WordsLogger.api.error("RESPONSE: \(response)\nERROR: \(error)\nBODY: \(String(data: data, encoding: .utf8) ?? "-")")
            throw error
        }
    }

    // MARK: Helper
    
    private func buildRequest(path: String, httpMethod: String, contentType: String, authToken: String?, timeoutInterval: TimeInterval) -> URLRequest {
        let url = URL(string: baseUrl + "/\(path)")!
        var request = URLRequest(url: url, timeoutInterval: timeoutInterval)
        request.httpMethod = httpMethod
        if let authToken {
            request.addValue("Bearer \(authToken)", forHTTPHeaderField: "Authorization")
        }
        request.addValue(contentType, forHTTPHeaderField: "Content-Type")
        return request
    }
    
    private func execute(_ request: URLRequest) async throws -> (data: Data, response: URLResponse) {
        let start = DispatchTime.now()
        let (data, response) = try await URLSession.shared.data(for: request)
        let end = DispatchTime.now()
        
        #if DEBUG
        let nanoTime = end.uptimeNanoseconds - start.uptimeNanoseconds
        let timeInterval = Double(nanoTime) / 1_000_000_000
        print("REQUEST: \(request.url!)")
        print("API response time: \(timeInterval) seconds")
        #endif
        
        return (data, response)
    }
    
    private func decode<T: Decodable>(_ data: Data, errorMessage: String?) throws -> T {
        guard !data.isEmpty else {
            throw NSError(domain: "Empty response body", code: 0)
        }
        
        do {
            return try decoder.decode(T.self, from: data)
        } catch let error {
            #if DEBUG
            print("\(errorMessage ?? "Request Error"):\n\(error)")
            print("JSON:\n\(String(data: data, encoding: .utf8) ?? "-")\n")
            #endif
            throw error
        }
    }
}
