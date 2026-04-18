//
//  MyBookingViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 01/03/2026.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore

class MyBookingViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    // MARK: - OUTLETS
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var loginBtn: UIButton!
    // MARK: - VARIABLES
    var bookings: [Booking] = []
    let db = Firestore.firestore()
    // MARK: - VIEWDIDLOAD
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.delegate = self
        tableView.dataSource = self
        listAllBooking()
        listenForBookingNotifications()
        updateAuthUI()

    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        listAllBooking()
    }
    
    // MARK: - LIST ALL COMPLETED BOOKINGS
    func listAllBooking() {
        guard let userId = Auth.auth().currentUser?.uid else {
             print("❌ No logged in user")
             return
         }

         db.collection("Bookings")
             .whereField("userId", isEqualTo: userId)
             .whereField("status", isEqualTo: "completed")
             .getDocuments { [weak self] (querySnapshot, error) in
        
            guard let self = self else { return }
            
            if let error = error {
                print("❌ Error getting documents: \(error.localizedDescription)")
                return
            }
            
            guard let documents = querySnapshot?.documents else { return }
            
            var loadedBooking: [Booking] = []
            
            for document in documents {
                do {
                    if let booking = Booking(document: document) {
                        loadedBooking.append(booking)
                    }
                } catch {
                    print("⚠️ Error decoding document \(document.documentID): \(error)")
                }
            }
            let filteredBookings = loadedBooking.filter {
                $0.status == "completed" || $0.status == "paid"
            }

            
            DispatchQueue.main.async {
                self.bookings = loadedBooking
                self.tableView.reloadData()
                // ✅ SHOW ALERT IF EMPTY
                   if loadedBooking.isEmpty {
                       let alert = UIAlertController(
                           title: "No Bookings",
                           message: "No completed bookings yet",
                           preferredStyle: .alert
                       )
                       alert.addAction(UIAlertAction(title: "OK", style: .default))
                       self.present(alert, animated: true)
                   }
            }
        }
    }

    // MARK: - Table view funcs

     func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 1
    }

     func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        return bookings.count
    }

    
     func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "bookingCell", for: indexPath)
        let booking = bookings[indexPath.row]
        
        // ✅ Display basic info
        cell.textLabel?.text = booking.serviceType

        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        let dateString = formatter.string(from: booking.date)

        cell.detailTextLabel?.text = "\(booking.category) | \(dateString) | \(booking.time)"
        
        
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

            let booking = bookings[indexPath.row]

            if booking.status == "paid" {

                let alert = UIAlertController(
                    title: "Booking Already Paid",
                    message: "This booking has already been paid. You can view details only.",
                    preferredStyle: .alert
                )

                alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                    // still navigate to payment page but it will be locked
                    self.performSegue(withIdentifier: "toPayment", sender: self)
                })

                present(alert, animated: true)

            } else {
                performSegue(withIdentifier: "toPayment", sender: self)
            }
        }

    // MARK: - prepare func go to payment screen
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toPayment" {
            if let destination = segue.destination as? PaymentViewController,
               let indexPath = tableView.indexPathForSelectedRow {
                destination.bookingId = bookings[indexPath.row].id
            }
        }
    }
    // MARK: - NOTIFY CUSTOMER
    func listenForBookingNotifications() {
        guard let currentUserId = Auth.auth().currentUser?.uid else { return }
        
        let db = Firestore.firestore()
        
        db.collection("Notifications")
            .whereField("userId", isEqualTo: currentUserId)
            .whereField("isRead", isEqualTo: false)
            .addSnapshotListener { [weak self] snapshot, error in
                
                guard let self = self else { return }
                guard let snapshot = snapshot else { return }
                
                // ✅ 1. COUNT notifications
                let count = snapshot.documents.count
                
                // ✅ 2. UPDATE BADGE
                self.updateNotificationBadge(count: count)
                
                for change in snapshot.documentChanges {
                    if change.type == .added {
                        let data = change.document.data()
                        let message = data["message"] as? String ?? "You have a new update!"
                        
                        let docId = change.document.documentID
                        
                        // ✅ Show alert
                        self.showAlert(message: message, documentId: docId)
                        
                    }
                }
            }
    }
    // MARK: - ALERT FUNC
    func showAlert(message: String, documentId: String) {
        let alert = UIAlertController(title: "Booking Update", message: message, preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
            
            // ✅ Mark as read when user presses OK
            self.db.collection("Notifications")
                .document(documentId)
                .updateData(["isRead": true])
            
        }))
        
        present(alert, animated: true)
    }
    
    // MARK: - PROFILE BTN ACTION
    @IBAction func profileBtnClick(_ sender: UIButton) {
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
    // MARK: - update BADGE FOR ACCEPTED BOOKING
    func updateNotificationBadge(count: Int) {
        guard let tabBarController = self.tabBarController else { return }
        
        let tabIndex = 3
        
        if count > 0 {
            tabBarController.tabBar.items?[tabIndex].badgeValue = "\(count)"
        } else {
            tabBarController.tabBar.items?[tabIndex].badgeValue = nil
        }
    }
}
