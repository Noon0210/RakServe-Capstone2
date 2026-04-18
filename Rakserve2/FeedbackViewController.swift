//
//  FeedbackViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 05/02/2026.
//

import UIKit
import FirebaseFirestore
import FirebaseFirestoreCombineSwift
import FirebaseAuth

class FeedbackViewController: UIViewController {

    // MARK: - Firestore
    let collection = Firestore.firestore().collection("Feedback")
    // MARK: - OUTLIERS
    @IBOutlet weak var segmentControl: UISegmentedControl!
    @IBOutlet weak var loginBtn: UIButton!
    @IBOutlet weak var profileBtn: UIButton!
    // MARK: - VIEWDIDLOAD
    override func viewDidLoad() {
        super.viewDidLoad()
        header.layer.cornerRadius = 14
        header.layer.maskedCorners = [
            .layerMinXMinYCorner, // top-left
            .layerMaxXMinYCorner  // top-right
        ]
        header.layer.masksToBounds = true
        
        segmentControl.selectedSegmentIndex = 0
             showProviderFeedback()
                
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateAuthUI()
    }
    // MARK: - PROFILE BTN ACTION
    @IBAction func profileBtnClick(_ sender: UIButton) {
        // Get the tab bar controller
            var tabBar: UITabBarController?

            // Check if self is embedded in a navigation controller
            if let nav = self.navigationController {
                tabBar = nav.tabBarController
            } else {
                tabBar = self.tabBarController
            }

            guard let CustomerTabBar = tabBar else { return }

            // Make sure the tab index exists
            if let vcs = CustomerTabBar.viewControllers, vcs.count > 5 {
                CustomerTabBar.selectedIndex = 5
            }
    }
    @IBOutlet weak var header: UIStackView!

    @IBOutlet weak var serviceProviderFeedback: UIView!

    @IBOutlet weak var AppExcperinceFeedback: UIView!
    // MARK: - feedback options
    private func showProviderFeedback() {
          serviceProviderFeedback.isHidden = false
        AppExcperinceFeedback.isHidden = true
      }
      private func showAppFeedback() {
          serviceProviderFeedback.isHidden = true
          AppExcperinceFeedback.isHidden = false
      }
    // MARK: - segment ACTION
    @IBAction func segmentAction(_ sender: UISegmentedControl) {
        
        if sender.selectedSegmentIndex == 0 {
                   showProviderFeedback()
               } else {
                   showAppFeedback()
               }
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
    // MARK: - LOGIN BTN ACTION
    @IBAction func loginBtnClick(_ sender: UIButton) {
        guard let loginVC = storyboard?.instantiateViewController(withIdentifier: "LoginViewController") else {
            print("❌ LoginViewController not found")
            return
        }
        
        if let nav = navigationController {
            nav.pushViewController(loginVC, animated: true)
        } else {
            // ✅ fallback
            present(loginVC, animated: true)
        }
    }
}
