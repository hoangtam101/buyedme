//
//  ProductServices.swift
//  BuyedMe
//
//  Created by NguyenYen on 19/12/25.
//

import Foundation

enum ProductServiceError: Error, LocalizedError {
    case fileNotFound
    case dataReadingFailed
    case decodingFailed
    
    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "products.json file not found in bundle"
        case .dataReadingFailed:
            return "Failed to read data from file"
        case .decodingFailed:
            return "Failed to decode JSON data"
        }
    }
}

final class ProductServices {
    func fetchProducts() async throws -> [Product] {
        guard let url = Bundle.main.url(forResource: "products", withExtension: "json") else {
            throw ProductServiceError.fileNotFound
        }
        
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        return try decoder.decode([Product].self, from: data)
    }
}
