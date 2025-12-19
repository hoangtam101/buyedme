//
//  HomeViewController.swift
//  BuyedMe
//
//  Created by NguyenYen on 19/12/25.
//

import UIKit
import Combine

final class HomeViewController: UIViewController {
    private let viewModel = HomeViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    // UI Components
    private let tableView = UITableView()
    private let headerView = HomeHeaderView()
    private let quickOrderSummaryView = QuickOrderSummaryView()
    private let emptyStateView = EmptyStateView()
    
    private var tableViewBottomConstraint: NSLayoutConstraint?
    
    convenience init() {
        self.init(nibName: nil, bundle: nil)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
        viewModel.loadProducts()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor.systemBackground
        
        // Header
        headerView.delegate = self
        headerView.setupCategories(viewModel.categories)
        view.addSubview(headerView)
        headerView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        
        // Table View
        tableView.separatorStyle = .none
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ProductTableViewCell.self, forCellReuseIdentifier: ProductTableViewCell.identifier)
        tableView.contentInset = UIEdgeInsets(top: 16, left: 0, bottom: 16, right: 0)
        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        // Empty State
        tableView.backgroundView = emptyStateView
        emptyStateView.isHidden = true
        
        quickOrderSummaryView.isHidden = true
        quickOrderSummaryView.onProcessOrder = { [weak self] in
            self?.viewModel.processOrder()
        }
        view.addSubview(quickOrderSummaryView)
        quickOrderSummaryView.translatesAutoresizingMaskIntoConstraints = false
        
        let bottomConstraint = tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        tableViewBottomConstraint = bottomConstraint
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomConstraint,
            
            quickOrderSummaryView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            quickOrderSummaryView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            quickOrderSummaryView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    private func bindViewModel() {
        viewModel.$filteredProducts
            .receive(on: DispatchQueue.main)
            .sink { [weak self] filteredProducts in
                self?.updateProducts(filteredProducts)
            }
            .store(in: &cancellables)
        
        viewModel.$selectedCategory
            .receive(on: DispatchQueue.main)
            .sink { [weak self] category in
                self?.headerView.updateSelectedCategory(category)
            }
            .store(in: &cancellables)
        
        viewModel.$cart
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateProductQuantities()
                self?.updateQuickOrderSummary()
            }
            .store(in: &cancellables)
        
        viewModel.$isOrderFlowOpen
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isOpen in
                if isOpen {
                    self?.presentOrderFlowModal()
                }
            }
            .store(in: &cancellables)
    }
    
    private func updateProducts(_ filteredProducts: [Product]) {
        emptyStateView.isHidden = !filteredProducts.isEmpty
        tableView.reloadData()
    }
    
    private func updateProductQuantities() {
        guard let visibleCells = tableView.visibleCells as? [ProductTableViewCell] else { return }
        
        let filteredProducts = viewModel.filteredProducts
        for cell in visibleCells {
            if let indexPath = tableView.indexPath(for: cell),
               indexPath.row < filteredProducts.count {
                let product = filteredProducts[indexPath.row]
                let quantity = viewModel.getQuantity(for: product.id)
                cell.updateQuantity(quantity)
            }
        }
    }
    
    private func updateQuickOrderSummary() {
        let totals = viewModel.cartTotals
        let hasItems = totals.totalSKUs > 0
        quickOrderSummaryView.isHidden = !hasItems
        
        if hasItems {
            quickOrderSummaryView.update(totals: totals)
            tableView.contentInset.bottom = 180
        } else {
            tableView.contentInset.bottom = 16
        }
        
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }
    
    private func presentOrderFlowModal() {
    }
}

// MARK: - UITableViewDataSource
extension HomeViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.filteredProducts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier, for: indexPath) as! ProductTableViewCell
        
        let product = viewModel.filteredProducts[indexPath.row]
        let quantity = viewModel.getQuantity(for: product.id)
        
        cell.configure(
            with: product,
            quantity: quantity,
            delegate: self
        )
        
        return cell
    }
}

// MARK: - UITableViewDelegate
extension HomeViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 120
    }
}

// MARK: - HomeHeaderViewDelegate
extension HomeViewController: HomeHeaderViewDelegate {
    func homeHeaderView(_ headerView: HomeHeaderView, didChangeSearchQuery query: String) {
        viewModel.searchQuery = query
    }
    
    func homeHeaderView(_ headerView: HomeHeaderView, didSelectCategory category: String) {
        viewModel.selectedCategory = category
    }
}

// MARK: - ProductTableViewCellDelegate
extension HomeViewController: ProductTableViewCellDelegate {
    func productTableViewCell(_ cell: ProductTableViewCell, didIncreaseQuantityForProductId productId: Int) {
        viewModel.updateQuantity(for: productId, delta: 1)
    }
    
    func productTableViewCell(_ cell: ProductTableViewCell, didDecreaseQuantityForProductId productId: Int) {
        viewModel.updateQuantity(for: productId, delta: -1)
    }
}
