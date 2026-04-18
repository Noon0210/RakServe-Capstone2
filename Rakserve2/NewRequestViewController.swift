//
//  NewRequestViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 09/02/2026.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth
import FirebaseCore

class NewRequestViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    // MARK: - OUTLETS
    @IBOutlet weak var newTableView: UITableView!
    // MARK: - VARIABLES
    var requests: [Booking] = []
        let db = Firestore.firestore()
    
    // MARK: - TableView FUNCS

        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            return requests.count
        }

        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            let cell = tableView.dequeueReusableCell(withIdentifier: "newRequest", for: indexPath) as! NewRequestTableViewCell

            let booking = requests[indexPath.row]

            cell.categoryLabel.text = booking.category
            cell.serviceTypeLabel.text = booking.serviceType
            cell.locationLabel.text = booking.address

            return cell
        }

    
    // MARK: - VIEWDIDLOAD
    override func viewDidLoad() {
        super.viewDidLoad()

        newTableView.delegate = self
        newTableView.dataSource = self

        fetchRequests()
    }
    // MARK: - DETCH REQUESTS FUNC
    func fetchRequests() {
        guard let currentProviderId = Auth.auth().currentUser?.uid else { return }
        print("Current Provider ID:", currentProviderId) // 👈 PUT IT HERE
        db.collection("Bookings")
            .whereField("providerId", isEqualTo: currentProviderId)
            .whereField("status", isEqualTo: "pending")
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                if let error = error {
                    print("❌ Error fetching bookings: \(error)")
                    return
                }
                
                self.requests.removeAll()
                
                snapshot?.documents.forEach { doc in
                    print("ProviderId:", doc["providerId"] ?? "")
                    print("Status:", doc["status"] ?? "")
                    
                    if let booking = Booking(document: doc) {
                        self.requests.append(booking)
                    }
                }
                
                print("✅ Found bookings:", self.requests.count)
                self.newTableView.reloadData()
                
            }
    }
    // MARK: - accept btn action

    @IBAction func acceptTapped(_ sender: UIButton) {
        let point = sender.convert(CGPoint.zero, to: newTableView)
            guard let indexPath = newTableView.indexPathForRow(at: point) else { return }

            let booking = requests[indexPath.row]

            updateBookingStatus(bookingId: booking.id, accepted: true)
            sendNotificationToCustomer(booking: booking, accepted: true)
    }
    // MARK: - REJECT BTN ACTION
    @IBAction func rejectTapped(_ sender: UIButton) {
        let point = sender.convert(CGPoint.zero, to: newTableView)
            guard let indexPath = newTableView.indexPathForRow(at: point) else { return }

            let booking = requests[indexPath.row]

            updateBookingStatus(bookingId: booking.id, accepted: false)
            sendNotificationToCustomer(booking: booking, accepted: false)
    }
    // MARK: - UPDATE STATUS FUNC
    func updateBookingStatus(bookingId: String, accepted: Bool) {
        let newStatus = accepted ? "accepted" : "rejected"

           db.collection("Bookings").document(bookingId).updateData([
               "status": newStatus
           ]) { error in

               if let error = error {
                   print("❌ Error updating booking:", error.localizedDescription)
               } else {
                   print("✅ Booking updated to \(newStatus)")
               }
           }
    }
    // MARK: - ACCTEPANCE OR REJECT MASSEAGE FOR CUSTOMER

    func sendNotificationToCustomer(booking: Booking, accepted: Bool) {
        let db = Firestore.firestore()
        
        let message = accepted ? "Your booking \(booking.serviceType) has been accepted! , wait until completed to pay." : "Your booking \(booking.serviceType) has been rejected by the provider find another provider."
        
        db.collection("Notifications").addDocument(data: [
            "userId": booking.userId,
            "bookingId": booking.id,
            "message": message,
            "isRead": false, 
            "timestamp": Timestamp(date: Date())
        ]) { error in
            if let error = error {
                print("❌ Error sending notification: \(error.localizedDescription)")
            } else {
                print("✅ Notification sent to customer | customerId: \(booking.userId) | bookingId: \(booking.id)")
            }
        }
    }
}
