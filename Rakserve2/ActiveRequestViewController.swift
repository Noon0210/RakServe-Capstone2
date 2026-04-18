//
//  ActiveRequestViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 09/02/2026.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth

class ActiveRequestViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    
    //MARK: - OUTLIERS
    @IBOutlet weak var activeTableView: UITableView!
    
    //MARK: -status btn
    // Closure for button action
    var buttonAction: (() -> Void)?
    
    //MARK: -firestore

    var activeRequests: [Booking] = []
    let db = Firestore.firestore()
    
    //MARK: -viewDidload
    override func viewDidLoad() {
        super.viewDidLoad()
        
        activeTableView.delegate = self
        activeTableView.dataSource = self
        
        fetchActiveRequests()
    }
    //MARK: -function active request
    
    func fetchActiveRequests() {
        guard let currentProviderId = Auth.auth().currentUser?.uid else {
            print("❌ No logged in provider")
            return
        }
        
        // Fetch requests with status "accepted" or "in-progress"
        db.collection("Bookings")
            .whereField("providerId", isEqualTo: currentProviderId)
            .whereField("status", in: ["accepted","in-progress"])
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                if let error = error {
                    print("Error fetching active requests: \(error)")
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    print("⚠️ No documents found")
                    return
                }
                
                self.activeRequests.removeAll()
                
                snapshot?.documents.forEach { doc in
                    if let request = Booking(document: doc) {
                        self.activeRequests.append(request)
                    }
                }
                //count active request show in console
                print("✅ Active bookings count: \(self.activeRequests.count)")
                self.activeTableView.reloadData()
            }
        
    }
    
    // MARK: - UITableView functions
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return activeRequests.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "activeRequest", for: indexPath) as? ActiveRequestTableViewCell else {
            return UITableViewCell()
        }
        
        let booking = activeRequests[indexPath.row]

        cell.categoryLabel.text = booking.category
        cell.serviceTypeLabel.text = booking.serviceType
        cell.locationLabel.text = booking.address

        // ✅ Date
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        cell.dateLabel.text = formatter.string(from: booking.date)

        // ✅ Status label
        cell.statusLabel.text = booking.status.uppercased()
        
        switch booking.status {
        case "accepted":
            cell.statusButton.setTitle("Start Job", for: .normal)
            cell.statusButton.isHidden = false
            cell.statusLabel.textColor = .systemGreen
        case "in-progress":
            cell.statusButton.setTitle("Complete Job", for: .normal)
            cell.statusButton.isHidden = false
            cell.statusLabel.textColor = .systemOrange
        case "completed":
            cell.statusLabel.textColor = .systemBlue

        default:
            cell.statusButton.isHidden = true
        }
        
        // Handle status button tap
        cell.buttonTapped = { [weak self] in
            self?.updateBookingStatus(at: indexPath.row)
        }
        
        return cell
        
    }
    
   
    // MARK: - Update Booking Status
    
    func updateBookingStatus(at index: Int) {
        guard index < activeRequests.count else { return }
        let booking = activeRequests[index]
        var newStatus = ""
        
        switch booking.status {
        case "accepted": newStatus = "in-progress"
        case "in-progress": newStatus = "completed"
        default: return
        }
        
        
        // Get current provider ID
        guard let providerId = Auth.auth().currentUser?.uid else { return }
        
        var updateData: [String: Any] = ["status": newStatus]
        
        // Save providerId only if completing the job
        if newStatus == "completed" {
            updateData["providerId"] = providerId
            updateData["completedAt"] = Timestamp()
        }
        
        db.collection("Bookings").document(booking.id).updateData([
            "status": newStatus
        ]) { [weak self] error in
            if let error = error {
                print("❌ Error updating booking: \(error)")
                return
            }
            print("✅ Booking updated to \(newStatus)")
            
            if let self = self, index < self.activeRequests.count {
                if newStatus == "completed" {
                    self.activeRequests.remove(at: index)
                } else {
                    self.activeRequests[index].status = newStatus
                }
                
                self.activeTableView.reloadData()
            }
        }
        
    }
}
