//
//  Product.swift
//  BuyedMe
//
//  Created by NguyenYen on 19/12/25.
//


struct Product: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let price: Double
    let category: String
    let isPrescription: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, name, price, category, isPrescription
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        price = try container.decode(Double.self, forKey: .price)
        category = try container.decode(String.self, forKey: .category)
        isPrescription = try container.decodeIfPresent(Bool.self, forKey: .isPrescription) ?? false
    }
}