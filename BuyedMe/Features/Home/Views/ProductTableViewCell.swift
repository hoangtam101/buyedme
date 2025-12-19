//
//  ProductTableViewCell.swift
//  BuyedMe
//
//  Created by NguyenYen on 19/12/25.
//

import UIKit

protocol ProductTableViewCellDelegate: AnyObject {
    func productTableViewCell(_ cell: ProductTableViewCell, didIncreaseQuantityForProductId productId: Int)
    func productTableViewCell(_ cell: ProductTableViewCell, didDecreaseQuantityForProductId productId: Int)
}

final class ProductTableViewCell: UITableViewCell {
    static let identifier = "ProductTableViewCell"
    
    private let containerView = UIView()
    private let nameLabel = UILabel()
    private let prescriptionBadge = UILabel()
    private let categoryLabel = UILabel()
    private let priceLabel = UILabel()
    private let decreaseButton = UIButton(type: .system)
    private let quantityLabel = UILabel()
    private let increaseButton = UIButton(type: .system)
    
    private var product: Product?
    weak var delegate: ProductTableViewCellDelegate?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        product = nil
        delegate = nil
    }
    
    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        
        containerView.backgroundColor = .secondarySystemBackground
        containerView.layer.cornerRadius = 8
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor.separator.cgColor
        containerView.layer.shadowColor = UIColor.opaqueSeparator.cgColor
        containerView.layer.shadowOpacity = 0.05
        containerView.layer.shadowOffset = CGSize(width: 0, height: 1)
        containerView.layer.shadowRadius = 2
        
        contentView.addSubview(containerView)
        containerView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6)
        ])
        
        let nameStack = UIStackView()
        nameStack.axis = .horizontal
        nameStack.spacing = 8
        nameStack.alignment = .leading
        
        nameLabel.font = .systemFont(ofSize: 16, weight: .medium)
        nameLabel.textColor = UIColor.label
        
        prescriptionBadge.text = "Rx"
        prescriptionBadge.font = .systemFont(ofSize: 10, weight: .semibold)
        prescriptionBadge.textColor = .systemRed
        prescriptionBadge.backgroundColor = UIColor.systemRed.withAlphaComponent(0.1)
        prescriptionBadge.layer.cornerRadius = 4
        prescriptionBadge.textAlignment = .center
        prescriptionBadge.clipsToBounds = true
        prescriptionBadge.isHidden = true
        prescriptionBadge.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            prescriptionBadge.widthAnchor.constraint(equalToConstant: 24),
            prescriptionBadge.heightAnchor.constraint(equalToConstant: 18)
        ])
        
        nameStack.addArrangedSubview(prescriptionBadge)
        nameStack.addArrangedSubview(nameLabel)
        
        categoryLabel.font = .systemFont(ofSize: 14)
        categoryLabel.textColor = .secondaryLabel
        
        let infoStack = UIStackView()
        infoStack.axis = .vertical
        infoStack.spacing = 4
        infoStack.addArrangedSubview(nameStack)
        infoStack.addArrangedSubview(categoryLabel)
        
        containerView.addSubview(infoStack)
        infoStack.translatesAutoresizingMaskIntoConstraints = false
        
        let bottomStack = UIStackView()
        bottomStack.axis = .horizontal
        bottomStack.distribution = .equalSpacing
        bottomStack.alignment = .center
        
        priceLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        priceLabel.textColor = .systemGreen
        
        let quantityStack = UIStackView()
        quantityStack.axis = .horizontal
        quantityStack.spacing = 12
        quantityStack.alignment = .center
        
        decreaseButton.setImage(UIImage(systemName: "minus"), for: .normal)
        decreaseButton.tintColor = .label
        decreaseButton.backgroundColor = .systemGray5
        decreaseButton.layer.cornerRadius = 16
        decreaseButton.addTarget(self, action: #selector(decreaseTapped), for: .touchUpInside)
        decreaseButton.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            decreaseButton.widthAnchor.constraint(equalToConstant: 32),
            decreaseButton.heightAnchor.constraint(equalToConstant: 32)
        ])
        
        quantityLabel.text = "\(Constants.minQuantity)"
        quantityLabel.font = .systemFont(ofSize: 16, weight: .medium)
        quantityLabel.textColor = .label
        quantityLabel.textAlignment = .center
        quantityLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            quantityLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 32)
        ])
        
        increaseButton.setImage(UIImage(systemName: "plus"), for: .normal)
        increaseButton.tintColor = .white
        increaseButton.backgroundColor = .systemGreen
        increaseButton.layer.cornerRadius = 16
        increaseButton.addTarget(self, action: #selector(increaseTapped), for: .touchUpInside)
        increaseButton.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            increaseButton.widthAnchor.constraint(equalToConstant: 32),
            increaseButton.heightAnchor.constraint(equalToConstant: 32)
        ])
        
        quantityStack.addArrangedSubview(decreaseButton)
        quantityStack.addArrangedSubview(quantityLabel)
        quantityStack.addArrangedSubview(increaseButton)
        
        bottomStack.addArrangedSubview(priceLabel)
        bottomStack.addArrangedSubview(quantityStack)
        
        containerView.addSubview(bottomStack)
        bottomStack.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            infoStack.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            infoStack.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            infoStack.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            bottomStack.topAnchor.constraint(equalTo: infoStack.bottomAnchor, constant: 12),
            bottomStack.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            bottomStack.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            bottomStack.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16)
        ])
    }
    
    func configure(with product: Product, quantity: Int, delegate: ProductTableViewCellDelegate?) {
        self.product = product
        self.delegate = delegate
        
        nameLabel.text = product.name
        categoryLabel.text = product.category
        priceLabel.text = product.price.formattedAsIDR()
        prescriptionBadge.isHidden = !product.isPrescription
        
        updateQuantityDisplay(quantity)
    }
    
    func updateQuantity(_ quantity: Int) {
        updateQuantityDisplay(quantity)
    }
    
    private func updateQuantityDisplay(_ quantity: Int) {
        quantityLabel.text = "\(quantity)"
        decreaseButton.isEnabled = quantity > Constants.minQuantity
        decreaseButton.backgroundColor = quantity > Constants.minQuantity ? .systemGray5 : .systemGray6
        decreaseButton.tintColor = quantity > Constants.minQuantity ? .label : .systemGray3
        increaseButton.isEnabled = quantity < Constants.maxQuantity
        increaseButton.backgroundColor = quantity < Constants.maxQuantity ? .systemGreen : .systemGray5
        increaseButton.tintColor = quantity < Constants.maxQuantity ? .white : .systemGray3
    }
    
    @objc private func increaseTapped() {
        guard let product = product else { return }
        delegate?.productTableViewCell(self, didIncreaseQuantityForProductId: product.id)
    }
    
    @objc private func decreaseTapped() {
        guard let product = product else { return }
        delegate?.productTableViewCell(self, didDecreaseQuantityForProductId: product.id)
    }
}

