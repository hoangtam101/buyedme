//
//  HomeHeaderView.swift
//  BuyedMe
//
//  Created by NguyenYen on 19/12/25.
//

import UIKit

protocol HomeHeaderViewDelegate: AnyObject {
    func homeHeaderView(_ headerView: HomeHeaderView, didChangeSearchQuery query: String)
    func homeHeaderView(_ headerView: HomeHeaderView, didSelectCategory category: String)
}

final class HomeHeaderView: UIView {
    weak var delegate: HomeHeaderViewDelegate?
    
    private let titleStack = UIStackView()
    private let searchBar = UISearchBar()
    private let categoryScrollView = UIScrollView()
    private let categoryStackView = UIStackView()
    
    private var categoryButtons: [UIButton] = []
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .systemBackground
        
        // Title
        titleStack.axis = .horizontal
        titleStack.spacing = 8
        titleStack.alignment = .center
        
        let cartIcon = UIImageView(image: UIImage(systemName: "cart.fill"))
        cartIcon.tintColor = UIColor.systemGreen
        cartIcon.contentMode = .scaleAspectFit
        
        let titleLabel = UILabel()
        titleLabel.text = "Quick Order"
        titleLabel.textColor = UIColor.systemGreen
        titleLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        
        titleStack.addArrangedSubview(cartIcon)
        titleStack.addArrangedSubview(titleLabel)
        
        addSubview(titleStack)
        titleStack.translatesAutoresizingMaskIntoConstraints = false
        
        // Search Bar
        searchBar.placeholder = "Search products..."
        searchBar.searchBarStyle = .minimal
        searchBar.delegate = self
        addSubview(searchBar)
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        
        // Category Scroll View
        categoryScrollView.showsHorizontalScrollIndicator = false
        categoryStackView.axis = .horizontal
        categoryStackView.spacing = 8
        categoryStackView.alignment = .center
        categoryScrollView.addSubview(categoryStackView)
        categoryStackView.translatesAutoresizingMaskIntoConstraints = false
        
        addSubview(categoryScrollView)
        categoryScrollView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            titleStack.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            titleStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            
            searchBar.topAnchor.constraint(equalTo: titleStack.bottomAnchor, constant: 16),
            searchBar.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            searchBar.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            
            categoryScrollView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 12),
            categoryScrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            categoryScrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            categoryScrollView.heightAnchor.constraint(equalToConstant: 44),
            categoryScrollView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),
            
            categoryStackView.topAnchor.constraint(equalTo: categoryScrollView.topAnchor),
            categoryStackView.leadingAnchor.constraint(equalTo: categoryScrollView.leadingAnchor, constant: 16),
            categoryStackView.trailingAnchor.constraint(equalTo: categoryScrollView.trailingAnchor, constant: -16),
            categoryStackView.bottomAnchor.constraint(equalTo: categoryScrollView.bottomAnchor),
            categoryStackView.heightAnchor.constraint(equalTo: categoryScrollView.heightAnchor)
        ])
    }
    
    func setupCategories(_ categories: [String]) {
        categoryButtons.removeAll()
        categoryStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        for category in categories {
            let button = UIButton(type: .system)
            button.setTitle(category, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 14)
            button.layer.cornerRadius = 16
            button.contentEdgeInsets = UIEdgeInsets(top: 6, left: 16, bottom: 6, right: 16)
            button.addTarget(self, action: #selector(categoryTapped(_:)), for: .touchUpInside)
            categoryButtons.append(button)
            categoryStackView.addArrangedSubview(button)
        }
    }
    
    func updateSelectedCategory(_ category: String) {
        for button in categoryButtons {
            if button.title(for: .normal) == category {
                button.backgroundColor = UIColor.primary
                button.setTitleColor(.white, for: .normal)
            } else {
                button.backgroundColor = UIColor.systemGray5
                button.setTitleColor(.label, for: .normal)
            }
        }
    }
    
    @objc private func categoryTapped(_ sender: UIButton) {
        guard let category = sender.title(for: .normal) else { return }
        delegate?.homeHeaderView(self, didSelectCategory: category)
    }
}

// MARK: - UISearchBarDelegate
extension HomeHeaderView: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        delegate?.homeHeaderView(self, didChangeSearchQuery: searchText)
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

