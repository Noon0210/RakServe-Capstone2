//
//  HistoryDetailsViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 02/03/2026.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore

class SPHistoryDetailViewController: UIViewController {
    //MARK: - OUTLETS
    @IBOutlet weak var serviceTypeLabel: UILabel!
        @IBOutlet weak var categoryLabel: UILabel!
        @IBOutlet weak var dateLabel: UILabel!
        @IBOutlet weak var timeLabel: UILabel!
        @IBOutlet weak var statusLabel: UILabel!
        @IBOutlet weak var customerNameLabel: UILabel!
        @IBOutlet weak var customerPhoneLabel: UILabel!
    
        @IBOutlet weak var ratingLabel: UILabel!
        @IBOutlet weak var commentLabel: UILabel!
    
    @IBOutlet weak var header: UIStackView!
    
    @IBOutlet weak var JobStack: UIStackView!
    @IBOutlet weak var CustomerStack: UIStackView!
    @IBOutlet weak var FeedbackStack: UIStackView!
    //MARK: - VARIABLES
    var booking: Booking?      // Use Booking struct
    var customer: Customer?    // Use Customer struct
    var selectedProvider: service_providers?
    //MARK: - VIEWDIDLOAD
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        print("Booking passed:", booking as Any)

        displayHistoryDetails()
        
        header.layer.cornerRadius = 14
        header.layer.maskedCorners = [
            .layerMinXMinYCorner, // top-left
            .layerMaxXMinYCorner  // top-right
        ]
        header.layer.masksToBounds = true
        
        
        JobStack.layer.cornerRadius = 8
        JobStack.clipsToBounds = true
        
        CustomerStack.layer.cornerRadius = 8
        CustomerStack.clipsToBounds = true
        
        FeedbackStack.layer.cornerRadius = 8
        FeedbackStack.clipsToBounds = true

    }
    // MARK: - Display Booking Info
       func displayHistoryDetails() {
           guard let booking = booking else {
               print("❌ booking is nil")
               return
           }

           // Job Info
           serviceTypeLabel.text = booking.serviceType
           categoryLabel.text = booking.category

           let formatter = DateFormatter()
           formatter.dateStyle = .medium
           dateLabel.text = formatter.string(from: booking.date)

           timeLabel.text = booking.time
           statusLabel.text = booking.status.capitalized

           // Fetch feedback from Firestore
           fetchFeedback(bookingId: booking.id)

           // Fetch customer
           fetchCustomerInfo(userId: booking.userId)
       }

  
    //MARK: - FETCH CUSTOMER INFO FUNC
       func fetchCustomerInfo(userId: String) {
           let db = Firestore.firestore()

           db.collection("users").document(userId).getDocument { snapshot, error in

               if let error = error {
                   print("❌ Error fetching customer:", error.localizedDescription)
                   self.setCustomerNA()
                   return
               }

               guard let snapshot = snapshot,
                     snapshot.exists,
                     let customer = Customer(document: snapshot) else {
                   print("❌ Customer not found")
                   self.setCustomerNA()
                   return
               }

               DispatchQueue.main.async {
                   self.customer = customer
                   self.customerNameLabel.text = customer.name
                   self.customerPhoneLabel.text = customer.phone
               }
           }
       }
    //MARK: - CustomerNA IF NOT FOUND
    func setCustomerNA() {
        DispatchQueue.main.async {
            self.customerNameLabel.text = "N/A"
            self.customerPhoneLabel.text = "N/A"
        }
    }


    //MARK: - FETCH FEEDBACK FUNC
    func fetchFeedback(bookingId: String) {
        let db = Firestore.firestore()
        
        db.collection("Feedback")
            .whereField("bookingId", isEqualTo: bookingId)
            .getDocuments { snapshot, error in
                
                if let error = error {
                    print("❌ Error fetching feedback:", error.localizedDescription)
                    DispatchQueue.main.async {
                        self.ratingLabel.text = "No Rating"
                        self.commentLabel.text = "No Comment"
                    }
                    return
                }
                
                guard let document = snapshot?.documents.first else {
                    print("⚠️ No feedback found for booking:", bookingId)
                    DispatchQueue.main.async {
                        self.ratingLabel.text = "No Rating"
                        self.commentLabel.text = "No Comment"
                    }
                    return
                }
                
                let data = document.data()
                let rating = data["rating"] as? Int
                let comment = data["comment"] as? String
                
                DispatchQueue.main.async {
                    // Update labels
                    if let rating = rating {
                        self.ratingLabel.text = "\(rating)/5"
                    } else {
                        self.ratingLabel.text = "No Rating"
                    }
                    
                    if let comment = comment, !comment.isEmpty {
                        self.commentLabel.text = comment
                    } else {
                        self.commentLabel.text = "No Comment"
                    }
                }
            }
    }
    //MARK: - PREPARE FUNC
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "bookNow3" {
            let destination = segue.destination as! BookingViewController
            destination.selectedProviderId = selectedProvider?.id
        }
    }

}
