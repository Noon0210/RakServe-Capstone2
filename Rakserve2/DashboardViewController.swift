//
//  ViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 02/02/2026.
//

import UIKit
import FirebaseFirestore
import FirebaseFirestoreCombineSwift
import FirebaseAuth

class DashboardViewController: UIViewController {
    // MARK: - OUTLIERS
    @IBOutlet weak var newRequestView: UIView!
    @IBOutlet weak var activeRequestView: UIView!
    @IBOutlet weak var cardview: UIStackView!
    // MARK: - viewdidload
    override func viewDidLoad() {
        super.viewDidLoad()
       
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        cardview.layer.cornerRadius = 14
        cardview.layer.maskedCorners = [
            .layerMinXMinYCorner, // top-left
            .layerMaxXMinYCorner  // top-right
        ]
        cardview.layer.masksToBounds = true
    }
    // MARK: - SEGMENT ACTION
    @IBAction func segmentAction(_ sender: UISegmentedControl) {
        if sender.selectedSegmentIndex == 0 {
            newRequestView.alpha = 1
            activeRequestView.alpha = 0
        }else{
            newRequestView.alpha = 0
            activeRequestView.alpha = 1
        }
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

            guard let ProviderTabBar = tabBar else { return }

            // Make sure the tab index exists
            if let vcs = ProviderTabBar.viewControllers, vcs.count > 2 {
                ProviderTabBar.selectedIndex = 2
        }
    }
}

