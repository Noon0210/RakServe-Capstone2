//
//  RequestViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 05/02/2026.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore

class RequestViewController: UIViewController {
    // MARK: - OUTLETS
    @IBOutlet weak var loginBtn: UIButton!
    @IBOutlet weak var AIBtn: UIButton!
    // MARK: - VIEWDIDLOAD
    override func viewDidLoad() {
        super.viewDidLoad()
        header.layer.cornerRadius = 14
        header.layer.maskedCorners = [
            .layerMinXMinYCorner, // top-left
            .layerMaxXMinYCorner  // top-right
        ]
        header.layer.masksToBounds = true
        
        // Create button programmatically or reference IBOutlet
        let button = UIButton(type: .system)

        // Set image
        button.setImage(UIImage(named: "Image"), for: .normal)

        // set title too
        button.setTitle("AIBtn", for: .normal)
        button.tintColor = .white

        // Adjust image position
        button.imageView?.contentMode = .scaleAspectFit
        button.imageEdgeInsets = UIEdgeInsets(top: 5, left: 10, bottom: 5, right: 10)

        // Add button to view
        view.addSubview(button)
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateAuthUI()
    }
    // MARK: - CHECK AUTH
    func updateAuthUI() {
        DispatchQueue.main.async {
            if Auth.auth().currentUser != nil {
                self.loginBtn.isHidden = true
            } else {
                self.loginBtn.isHidden = false
                self.loginBtn.isEnabled = true
                self.loginBtn.alpha = 1.0
            }
        }
    }
    // MARK: - AI BTN ACTION
    @IBAction func AIBtn(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let aiVC = storyboard.instantiateViewController(withIdentifier: "AITestViewController") as? AITestViewController {
            aiVC.modalPresentationStyle = .pageSheet // or .formSheet
            present(aiVC, animated: true)
        }
       }
    // MARK: - HEADER OUTLET
    @IBOutlet weak var header: UIStackView!
    // MARK: - PROFILE BTN ACTION
    @IBAction func profileBtn(_ sender: UIButton) {
        // Get the tab bar controller
            var tabBar: UITabBarController?
            if let nav = self.navigationController {
                tabBar = nav.tabBarController
            } else {
                tabBar = self.tabBarController
            }

            guard let CustomerTabBar = tabBar else { return }
            if let vcs = CustomerTabBar.viewControllers, vcs.count > 5 {
                CustomerTabBar.selectedIndex = 5
            }
    }
    // MARK: - LOGIN BTN ACTION
    @IBAction func loginBtnClick(_ sender: Any) {
        if let loginVC = storyboard?.instantiateViewController(withIdentifier: "LoginViewController") {
            loginVC.modalPresentationStyle = .automatic   
            self.present(loginVC, animated: true)
        }
    }
    
}
