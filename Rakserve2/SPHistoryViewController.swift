//
//  SPHistoryViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 06/02/2026.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth

class SPHistoryViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    //MARK: - OUTLETS
    @IBOutlet weak var cardview: UIStackView!
    @IBOutlet var tableView: UITableView!
    //MARK: - VARIABLES
    var completedJobs: [QueryDocumentSnapshot] = []
       let db = Firestore.firestore()
    //MARK: - VIEWDIDLOAD
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        cardview.layer.cornerRadius = 14
        cardview.layer.maskedCorners = [
            .layerMinXMinYCorner, // top-left
            .layerMaxXMinYCorner  // top-right
        ]
        cardview.layer.masksToBounds = true
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tableView.delegate = self
        tableView.dataSource = self
            
        fetchCompletedSERVICES()
    }
    //MARK: - TABLEVIEW FUNCS
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            return completedJobs.count
        }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "HistoryCell", for: indexPath) as! HistoryCellTableViewCell
       
        let snapshot = completedJobs[indexPath.row]

        if let booking = Booking(document: snapshot) {

            cell.serviceLabel.text = booking.serviceType

            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            cell.dateLabel.text = formatter.string(from: booking.date)

        }

        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let snapshot = completedJobs[indexPath.row]

            guard let booking = Booking(document: snapshot) else {
                print("❌ Failed to parse Booking:", snapshot.documentID)
                return
            }

            guard let vc = storyboard?.instantiateViewController(withIdentifier: "SPHistoryDetailViewController") as? SPHistoryDetailViewController else {
                print("❌ Failed to instantiate SPHistoryDetailViewController")
                return
            }

            vc.booking = booking

            navigationController?.pushViewController(vc, animated: true)
    }
    //MARK: - FETCH COMPLETED SERVICES FUNC
    func fetchCompletedSERVICES() {
            
            guard let providerId = Auth.auth().currentUser?.uid else {
                print("No logged in provider")
                return
            }
            
            print("Looking for completed services for:", providerId)
            
            db.collection("Bookings")
                .whereField("providerId", isEqualTo: providerId)
                .whereField("status", isEqualTo: "completed")
                .getDocuments { snapshot, error in
                    
                    if let error = error {
                        print("Error fetching completed jobs:", error.localizedDescription)
                        return
                    }
                    
                    self.completedJobs = snapshot?.documents ?? []
                    if self.completedJobs.isEmpty {

                        let label = UILabel()
                        label.text = "No completed jobs yet"
                        label.textAlignment = .center
                        label.textColor = .systemGray

                        self.tableView.backgroundView = label

                    } else {
                        self.tableView.backgroundView = nil
                    }
                    print("Completed jobs count:", self.completedJobs.count)
                    
                    DispatchQueue.main.async {
                        self.tableView.reloadData()
                    }
                }
        }
    //MARK: - PREPARE FUNC
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        
        if segue.identifier == "goToHistoryDetails" {
            
            guard let destination = segue.destination as? SPHistoryDetailViewController else { return }
            
            guard let button = sender as? UIButton else { return }
            
            var superview = button.superview
            while superview != nil && !(superview is UITableViewCell) {
                superview = superview?.superview
            }
            
            guard let cell = superview as? UITableViewCell,
                let indexPath = tableView.indexPath(for: cell) else { return }
            
            let snapshot = completedJobs[indexPath.row]
            let booking = Booking(document: snapshot)
            
            destination.booking = booking
        }
    }
    
    @IBAction func profileBtnClick(_ sender: UIButton) {
        // Get the tab bar controller
            var tabBar: UITabBarController?
            if let nav = self.navigationController {
                tabBar = nav.tabBarController
            } else {
                tabBar = self.tabBarController
            }

            guard let ProviderTabBar = tabBar else { return }
            if let vcs = ProviderTabBar.viewControllers, vcs.count > 2 {
                ProviderTabBar.selectedIndex = 2
            }
    }
}
