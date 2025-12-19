//
//  QuickOrderSummaryView.swift
//  BuyedMe
//
//  Created by NguyenYen on 19/12/25.
//

import UIKit

final class QuickOrderSummaryView: UIView {
    private let containerView = UIView()
    private let titleStack = UIStackView()
    private let statsStack = UIStackView()
    private let processButton = UIButton(type: .system)
    
    var onProcessOrder: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .secondarySystemBackground
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.1
        layer.shadowOffset = CGSize(width: 0, height: -2)
        layer.shadowRadius = 4
        
        addSubview(containerView)
        containerView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16)
        ])
        
        // Title
        let cartIcon = UIImageView(image: UIImage(systemName: "cart.fill"))
        cartIcon.tintColor = .systemGreen
        cartIcon.contentMode = .scaleAspectFit
        
        let titleLabel = UILabel()
        titleLabel.text = "Quick Order Summary"
        titleLabel.textColor = .secondaryLabel
        titleLabel.font = .systemFont(ofSize: 14)
        
        titleStack.axis = .horizontal
        titleStack.spacing = 8
        titleStack.alignment = .leading
        titleStack.addArrangedSubview(cartIcon)
        titleStack.addArrangedSubview(titleLabel)
        
        containerView.addSubview(titleStack)
        titleStack.translatesAutoresizingMaskIntoConstraints = false
        
        // Stats
        statsStack.axis = .horizontal
        statsStack.distribution = .fillEqually
        statsStack.spacing = 0
        
        let skuStatView = createStatView(icon: "cube.box.fill", label: "SKUs", value: "0")
        let itemsStatView = createStatView(icon: "number", label: "Items", value: "0")
        let totalStatView = createStatView(icon: "", label: "Total", value: "Rp 0")
        
        totalStatView.valueLabel.textColor = .systemGreen
        totalStatView.valueLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        
        statViews = [skuStatView, itemsStatView, totalStatView]
        
        statsStack.addArrangedSubview(skuStatView.container)
        statsStack.addArrangedSubview(itemsStatView.container)
        statsStack.addArrangedSubview(totalStatView.container)
        
        containerView.addSubview(statsStack)
        statsStack.translatesAutoresizingMaskIntoConstraints = false
        
        // Process Button
        processButton.setTitle("Process Order", for: .normal)
        processButton.setTitleColor(.white, for: .normal)
        processButton.backgroundColor = .primary
        processButton.layer.cornerRadius = 8
        processButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        processButton.addTarget(self, action: #selector(processTapped), for: .touchUpInside)
        
        containerView.addSubview(processButton)
        processButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            titleStack.topAnchor.constraint(equalTo: containerView.topAnchor),
            titleStack.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            
            statsStack.topAnchor.constraint(equalTo: titleStack.bottomAnchor, constant: 12),
            statsStack.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            statsStack.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            statsStack.heightAnchor.constraint(equalToConstant: 60),
            
            processButton.topAnchor.constraint(equalTo: statsStack.bottomAnchor, constant: 16),
            processButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            processButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            processButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            processButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    private struct StatView {
        let container: UIView
        let valueLabel: UILabel
    }
    
    private var statViews: [StatView] = []
    
    private func createStatView(icon: String?, label: String, value: String) -> StatView {
        let container = UIView()
        
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 4
        stack.alignment = .center
        
        if let icon = icon {
            let iconView = UIImageView(image: UIImage(systemName: icon))
            iconView.tintColor = .secondaryLabel
            iconView.contentMode = .scaleAspectFit
            iconView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                iconView.widthAnchor.constraint(equalToConstant: 16),
                iconView.heightAnchor.constraint(equalToConstant: 16)
            ])
            stack.addArrangedSubview(iconView)
        }
        
        let labelView = UILabel()
        labelView.text = label
        labelView.font = .systemFont(ofSize: 12)
        labelView.textColor = .secondaryLabel
        
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 14, weight: .medium)
        valueLabel.textColor = .label
        
        stack.addArrangedSubview(labelView)
        stack.addArrangedSubview(valueLabel)
        
        container.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        
        return StatView(container: container, valueLabel: valueLabel)
    }
    
    func update(totals: CartTotals) {
        guard statViews.count >= 3 else { return }
        
        statViews[0].valueLabel.text = "\(totals.totalSKUs)"
        statViews[1].valueLabel.text = "\(totals.totalQuantity)"
        statViews[2].valueLabel.text = totals.totalAmount.formattedAsIDR()
    }
    
    @objc private func processTapped() {
        onProcessOrder?()
    }
}
