//
//  HomeViewModel.swift
//  BuyedMe
//
//  Created by NguyenYen on 19/12/25.
//

import Foundation
import Combine

struct CartItem: Identifiable, Hashable {
    let productId: Int
    var quantity: Int
    
    var id: Int { productId }
}

struct CartTotals {
    let totalSKUs: Int
    let totalQuantity: Int
    let totalAmount: Double
}

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var products: [Product] = []
    @Published var searchQuery: String = ""
    @Published var selectedCategory: String = "All"
    @Published var cart: [CartItem] = []
    @Published var isOrderFlowOpen: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var filteredProducts: [Product] = []
    
    private let productService = ProductServices()
    private var cancellables = Set<AnyCancellable>()
    
    let categories = ["All", "Pain Relief", "Antibiotic", "Supplement", "Allergy"]
    
    var cartTotals: CartTotals {
        let totalSKUs = cart.count
        let totalQuantity = cart.reduce(0) { $0 + $1.quantity }
        let totalAmount = cart.reduce(0.0) { sum, item in
            if let product = products.first(where: { $0.id == item.productId }) {
                return sum + (product.price * Double(item.quantity))
            }
            return sum
        }
        return CartTotals(totalSKUs: totalSKUs, totalQuantity: totalQuantity, totalAmount: totalAmount)
    }
    
    var cartItemsWithDetails: [(cartItem: CartItem, product: Product)] {
        cart.compactMap { cartItem in
            guard let product = products.first(where: { $0.id == cartItem.productId }) else {
                return nil
            }
            return (cartItem: cartItem, product: product)
        }
    }
    
    init() {
        setupFiltering()
        loadProducts()
    }
    
    private func setupFiltering() {
        Publishers.CombineLatest3($products, $searchQuery, $selectedCategory)
            .map { products, searchQuery, selectedCategory -> [Product] in
                return products.filter { product in
                    let matchesSearch = searchQuery.isEmpty || product.name.localizedCaseInsensitiveContains(searchQuery)
                    let matchesCategory = selectedCategory == "All" || product.category == selectedCategory
                    return matchesSearch && matchesCategory
                }
            }
            .sink { [weak self] filteredProducts in
                self?.filteredProducts = filteredProducts
            }
            .store(in: &cancellables)
    }
    
    func loadProducts() {
        isLoading = true
        errorMessage = nil
        
        Task.detached { [weak self] in
            do {
                let fetchedProducts = try await self?.productService.fetchProducts()
                await MainActor.run { [weak self] in
                    guard let self, let fetchedProducts else { return }
                    self.products = fetchedProducts
                    self.isLoading = false
                }
            } catch {
                await MainActor.run { [weak self] in
                    guard let self else { return }
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    func getQuantity(for productId: Int) -> Int {
        cart.first(where: { $0.productId == productId })?.quantity ?? Constants.minQuantity
    }
    
    func updateQuantity(for productId: Int, delta: Int) {
        if let index = cart.firstIndex(where: { $0.productId == productId }) {
            let currentQuantity = cart[index].quantity
            let newQuantity = max(Constants.minQuantity, min(Constants.maxQuantity, currentQuantity + delta))
            
            if newQuantity == Constants.minQuantity {
                cart.remove(at: index)
            } else {
                cart[index].quantity = newQuantity
            }
        } else if delta > 0 {
            cart.append(CartItem(productId: productId, quantity: min(Constants.maxQuantity, delta)))
        }
    }
    
    func processOrder() {
        isOrderFlowOpen = true
    }
    
    func completeOrder() {
        cart.removeAll()
        isOrderFlowOpen = false
    }
}
