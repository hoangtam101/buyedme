//
//  StartViewController.swift
//  BuyedMe
//
//  Created by NguyenYen on 19/12/25.
//

import UIKit
import IQKeyboardManagerSwift

final class StartViewController: UIViewController {
    private let viewModel = StartViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        viewModel.startConfig()
        openHome()
    }
    
    private func openHome() {
        let window: UIWindow?
        if let windowScene = self.view.window?.windowScene {
            window = windowScene.windows.first
        } else if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            window = windowScene.windows.first
        } else {
            return
        }
        
        guard let window = window else { return }
        
        let homeViewController = HomeViewController()
        window.rootViewController = homeViewController
        window.makeKeyAndVisible()
    }
}

private final class StartViewModel {
    func startConfig() {
        enableKeyboardManager()
    }
    
    private func enableKeyboardManager() {
        IQKeyboardManager.shared.isEnabled = true
    }
}
