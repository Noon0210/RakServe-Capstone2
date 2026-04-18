//
//  HomePageViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 05/02/2026.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore
import FirebaseFirestoreCombineSwift


class HomePageViewController: UIViewController, UITableViewDelegate, UITableViewDataSource  {

    // MARK: - MODEL
    struct TopProvider {
        let providerId: String
        let name: String
        let rating: Double
        let description: String
        let serviceCategory: String
    }
    // MARK: - VARIABLES
    
    var topProviders: [TopProvider] = []
    let db = Firestore.firestore()
    // MARK: - VIEWDIDLOAD
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.delegate = self
        tableView.dataSource = self
        tableView.rowHeight = 120
        tableView.separatorStyle = .none
        
        fetchTopProviders()

        setupUI()
        startNotificationListener()
        }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateAuthUI()
    }

    // MARK: - NOTIFY FUNC

        func startNotificationListener() {
            guard let currentUserId = Auth.auth().currentUser?.uid else { return }
            let db = Firestore.firestore()

            db.collection("Notifications")
                .whereField("userId", isEqualTo: currentUserId)
                .whereField("isRead", isEqualTo: false)
                .addSnapshotListener { [weak self] snapshot, error in
                    guard let self = self else { return }
                    guard let snapshot = snapshot else { return }

                    let count = snapshot.documents.count

                    // Update badge on MyBooking tab
                    if let tabBarController = self.tabBarController {
                        let tabIndex = 3 // MyBooking tab index
                        tabBarController.tabBar.items?[tabIndex].badgeValue = count > 0 ? "\(count)" : nil
                    }
                }
        }
    // MARK: - SETUP FUNC FOR STYLE AND CHECK AUTH
    func setupUI() {
        //header style
        header.layer.cornerRadius = 14
        header.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        header.layer.masksToBounds = true
        
        // profile button appear
        profileBtnOutlet.isHidden = false
        profileBtnOutlet.isEnabled = true
        profileBtnOutlet.alpha = 1.0
    }
    
    func updateAuthUI() {
        DispatchQueue.main.async {
            if Auth.auth().currentUser != nil {
                self.loginBtnOutlet.isHidden = true
            } else {
                self.loginBtnOutlet.isHidden = false
                self.loginBtnOutlet.isEnabled = true
                self.loginBtnOutlet.alpha = 1.0
            }
        }
    }
    // MARK: - OUTLETS
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var header: UIStackView!
    
    @IBOutlet weak var loginBtnOutlet: UIButton!
    
    @IBOutlet weak var profileBtnOutlet: UIButton!
    // MARK: - PROFILE BTN ACTION
    @IBAction func profileBtn(_ sender: UIButton) {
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
    // MARK: - LOGIN BTN ACTION
    @IBAction func loginBtn(_ sender: Any) {
        if let loginVC = storyboard?.instantiateViewController(withIdentifier: "LoginViewController") {
            navigationController?.pushViewController(loginVC, animated: true)
        }
    }
    // MARK: - NAVIGATE TO REQUEST SCREEN
    @IBAction func RequestService(_ sender: UIButton) {
        tabBarController?.selectedIndex = 1
    }
    // MARK: - FETCH TOP PROVIDERS
    func fetchTopProviders() {

        db.collection("Feedback").getDocuments { snapshot, error in

            guard let documents = snapshot?.documents else { return }

            var ratingsDict: [String: [Double]] = [:]

            for doc in documents {
                let data = doc.data()

                guard let providerId = data["providerId"] as? String else { continue }

                let ratingValue = data["rating"]

                let rating: Double
                if let r = ratingValue as? Double {
                    rating = r
                } else if let r = ratingValue as? Int {
                    rating = Double(r)
                } else {
                    rating = 0.0
                }

                ratingsDict[providerId, default: []].append(rating)
            }

            // ✅ calculate average
            let sorted = ratingsDict.map { (providerId, ratings) -> (String, Double) in
                let avg = ratings.reduce(0, +) / Double(ratings.count)
                return (providerId, avg)
            }
            .sorted { $0.1 > $1.1 }

            let top = Array(sorted.prefix(5))

            self.fetchProviderDetails(topProviders: top)
        }
    }

    // MARK: - FETCH PROVIDER DETAILS
    func fetchProviderDetails(topProviders: [(String, Double)]) {

        self.topProviders.removeAll()

        let group = DispatchGroup()

        for item in topProviders {

            let providerId = item.0
            let rating = item.1

            group.enter()

            db.collection("serviceProviders").document(providerId).getDocument { snapshot, error in

                defer { group.leave() }

                guard let data = snapshot?.data() else { return }

                let name = data["name"] as? String ?? "Unknown"
                let description = data["description"] as? String ?? "No description"

                // ✅ FIX: serviceCategory is ARRAY
                let categories = data["serviceCategory"] as? [String] ?? []
                let serviceCategory = categories.joined(separator: ", ")

                let provider = TopProvider(
                    providerId: providerId,
                    name: name,
                    rating: rating,
                    description: description,
                    serviceCategory: serviceCategory
                )

                self.topProviders.append(provider)
            }
        }

        group.notify(queue: .main) {
            self.tableView.reloadData()
        }
    }
    // MARK: - TABLE VIEW FUNC
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return topProviders.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "TopProviderCell",
            for: indexPath
        ) as! TopProviderTableViewCell

        let provider = topProviders[indexPath.row]

        cell.nameLabel.text = provider.name
        cell.ratingLabel.text = "⭐ \(String(format: "%.1f", provider.rating))"
        cell.descriptionLabel.text = provider.description
        cell.categoryLabel.text = provider.serviceCategory

        cell.providerImage.image = UIImage(systemName: "person.circle")

        return cell
    }
  
}
