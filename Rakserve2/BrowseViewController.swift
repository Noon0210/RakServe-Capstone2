//
//  BrowseViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 28/02/2026.
//

import UIKit
import FirebaseCore
import FirebaseDatabase
import FirebaseFirestore
import FirebaseAuth

class BrowseViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate {
    //MARK: - OUTLIERS
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var loginBtn: UIButton!
    @IBOutlet weak var profileBtn: UIButton!
    @IBOutlet weak var tableView: UITableView!
    //MARK: - VARIABLES
    var services: [service_providers] = []
    let db = Firestore.firestore()
    
    var filteredServices = [service_providers]()
    var searching = false
    
    var categories: [String] = ["ALL"]
    var selectedCategory: String = "ALL"
    
    var minRating: Int = 0

    //MARK: - PROFILE BTN ACTION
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
    //MARK: - CHECK AUTH 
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

    @IBOutlet weak var categoryBtn: UIButton!
    @IBOutlet weak var ratingBtn: UIButton!
    
    // MARK: - Fetch Categories
   func fetchCategories() {
        db.collection("Category").getDocuments { snapshot, error in
            if let error = error {
                print("❌ Error fetching categories: \(error)")
                return
            }
            
           guard let documents = snapshot?.documents else { return }
            let fetchedCategories = documents.compactMap { $0.data()["serviceCategory"] as? String }
            self.categories = ["ALL"] + fetchedCategories
            self.categoryBtn.setTitle("All Categories", for: .normal)
            
        }
    }
    // MARK: - RATING BTN ACTION
    @IBAction func ratingBtnTapped(_ sender: UIButton) {
        let alert = UIAlertController(title: "Select Minimum Rating", message: nil, preferredStyle: .actionSheet)
        let ratings: [(String, Int)] = [("Any Rating", 0), ("4+ Stars", 4), ("5+ Stars", 5)]
        
        for (title, rating) in ratings {
            alert.addAction(UIAlertAction(title: title, style: .default, handler: { _ in
                self.minRating = rating
                self.ratingBtn.setTitle(title, for: .normal)
                self.applyFilters()
            }))
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
    // MARK: - APPLY ALL FILTERS ACTION
    func applyFilters() {
        filteredServices = services.filter { service in
            let matchesSearch = searchBar.text?.isEmpty ?? true ||
            service.name.lowercased().contains(searchBar.text!.lowercased())
            
            let matchesCategory = selectedCategory == "ALL" || service.serviceCategory.contains(selectedCategory)
            let matchesStatus = service.status.lowercased() == "approved"
            let matchesRating = (service.rating ?? 0) >= minRating
            
            print("Rating:", service.name, service.rating ?? -1)
            print("Min Rating:", minRating)
            print("Provider:", service.name, "Rating:", service.rating ?? 0, "Min:", minRating)
            
            return matchesSearch && matchesCategory && matchesRating && matchesStatus
            
        }
        
        searching = !(searchBar.text?.isEmpty ?? true) || selectedCategory != "ALL" || minRating > 0
        
        
        tableView.reloadData()
    }
    // MARK: - CategorY BTN ACTION
    @IBAction func categoryBtnTapped(_ sender: UIButton) {
        let alert = UIAlertController(title: "Select Category", message: nil, preferredStyle: .actionSheet)
        
        // Add category actions
        for category in categories {
            alert.addAction(UIAlertAction(title: category, style: .default, handler: { _ in
                self.selectedCategory = category
                self.categoryBtn.setTitle(category, for: .normal)
                self.applyFilters()
            }))
        }
        
        // Cancel button
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
            
        if let popoverController = alert.popoverPresentationController {
            popoverController.sourceView = sender
            popoverController.sourceRect = sender.bounds
        }
        
        present(alert, animated: true)
    }
    //MARK: - VIEWDIDLOAD AND DIDAPPEAR
    override func viewDidLoad() {
        super.viewDidLoad()
        
        header.layer.cornerRadius = 14
        header.layer.maskedCorners = [
            .layerMinXMinYCorner, // top-left
            .layerMaxXMinYCorner  // top-right
        ]
        header.layer.masksToBounds = true
        
        tableView.delegate = self
        tableView.dataSource = self
        searchBar.delegate = self
        
        listAllServices()
        fetchCategories()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        //listAllServices()
        updateAuthUI()
        
    }
    //MARK: - LIST SERVICES FUNCTION
    func listAllServices() {

        db.collection("serviceProviders").getDocuments { snapshot, error in

            if let error = error {
                print(error)
                return
            }
            guard let docs = snapshot?.documents else { return }

            self.services.removeAll()

            let group = DispatchGroup()

            for doc in docs {

                let data = doc.data()

                let status = data["status"] as? String ?? ""
                if status.lowercased() != "approved" { continue }

                group.enter()

                self.fetchRating(providerId: doc.documentID) { rating in

                    let service = service_providers(
                        name: data["name"] as? String ?? "",
                        email: data["email"] as? String ?? "",
                        phone: data["phone"] as? String ?? "",
                        location: data["location"] as? String ?? "",
                        serviceCategory: data["serviceCategory"] as? [String] ?? [],
                        serviceType: data["serviceType"] as? [String] ?? [],
                        rating: rating,
                        experienceYears: data["experienceYears"] as? Int ?? 0,
                        profileCompleted: data["profileCompleted"] as? Bool ?? false,
                        role: data["role"] as? String ?? "",
                        status: status
                    )

                    self.services.append(service)
                    group.leave()
                }
            }

            group.notify(queue: .main) {
                self.applyFilters()
            }
        }
    }
    
    // MARK: - FETCH RATING FROM FEEDBACK
    func fetchRating(providerId: String, completion: @escaping (Int) -> Void) {

        db.collection("Feedback")
            .whereField("providerId", isEqualTo: providerId)
            .getDocuments { snapshot, error in

                if let error = error {
                    print("Feedback error:", error)
                    completion(0)
                    return
                }

                let docs = snapshot?.documents ?? []

                guard !docs.isEmpty else {
                    completion(0)
                    return
                }

                var total = 0

                for doc in docs {
                    total += doc.data()["rating"] as? Int ?? 0
                }

                let avg = total / docs.count
                completion(avg)
            }
    }
    // MARK: - Table view FUNCTIONS
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if searching {
            return filteredServices.count
        } else {
            return services.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "searchCell", for: indexPath)
    
        let service: service_providers
        
        if searching {
            service = filteredServices[indexPath.row]
        } else {
            service = services[indexPath.row]
        }
        
        cell.textLabel?.text = service.name
        
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

        let selectedService: service_providers
        
        if searching {
            selectedService = filteredServices[indexPath.row]
        } else {
            selectedService = services[indexPath.row]
        }
        
        performSegue(withIdentifier: "toDetail", sender: selectedService)
    }
    
    //MARK: - PREPARE FUNCTION TO GO TO DETAIL SCREEN
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toDetail",
           let destination = segue.destination as? ServiceProviderDetailsViewController,
           let selectedService = sender as? service_providers {
            
            destination.service = selectedService
        }
    }
    //MARK: - SEARCH BAR FUNC
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        
        if searchText.isEmpty {
            searching = false
        } else {
            filteredServices = services.filter {
                $0.name.lowercased().contains(searchText.lowercased())
            }
            searching = true
        }
        
        tableView.reloadData()
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searching = false
        searchBar.text = ""
        tableView.reloadData()
    }
}
