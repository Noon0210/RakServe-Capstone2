//
//  PaymentViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 30/03/2026.
//

import UIKit
import FirebaseFirestore
import FirebaseFirestoreCombineSwift
import FirebaseAuth

class PaymentViewController: UIViewController {
    // MARK: - OUTLETS
    @IBOutlet weak var serviceLbl: UILabel!
    
    @IBOutlet weak var categoryLbl: UILabel!
    
    @IBOutlet weak var providerLbl: UILabel!
    
    @IBOutlet weak var dateLbl: UILabel!
    
    @IBOutlet weak var timeLbl: UILabel!
    
    @IBOutlet weak var servicePriceLbl: UILabel!
    
    @IBOutlet weak var taxLbl: UILabel!
    
    @IBOutlet weak var totalLbl: UILabel!
    
    @IBOutlet weak var cardNumberTxt: UITextField!
    
    @IBOutlet weak var nameTxt: UITextField!
    
    @IBOutlet weak var expiryDateTxt: UITextField!
    
    @IBOutlet weak var cvvTxt: UITextField!
    @IBOutlet weak var payBtn: UIButton!

    // MARK: - VARIABLES
    let collection = Firestore.firestore().collection("Bookings")

    var bookingId: String!
    var currentBookingData: [String: Any]?
    let db = Firestore.firestore()
    // MARK: - VIEWDIDLOAD
    override func viewDidLoad() {
        super.viewDidLoad()
        fetchBooking()
    }
    // MARK: - FETCH BOOKING DATA
    func fetchBooking() {

        guard let bookingId = bookingId else {
            print("❌ bookingId is nil")
            return
        }

        db.collection("Bookings").document(bookingId).getDocument { snapshot, error in

            if let error = error {
                print("❌ Error fetching booking:", error)
                return
            }

            guard let data = snapshot?.data() else {
                print("❌ No booking found")
                return
            }
            self.currentBookingData = data   // ✅ SAVE DATA

            let service = data["serviceType"] as? String ?? ""
            let category = data["category"] as? String ?? ""
            let time = data["time"] as? String ?? ""
            let providerId = data["providerId"] as? String ?? ""
            let price = data["price"] as? Double ?? 0
            let status = data["status"] as? String ?? ""

            DispatchQueue.main.async {
                           if status == "paid" {
                               self.payBtn.isEnabled = false
                               self.payBtn.setTitle("Already Paid", for: .normal)
                               self.payBtn.backgroundColor = UIColor.systemGreen
                               
                               self.cardNumberTxt.isEnabled = false
                               self.nameTxt.isEnabled = false
                               self.expiryDateTxt.isEnabled = false
                               self.cvvTxt.isEnabled = false

                               // optional (better UX)
                               self.cardNumberTxt.backgroundColor = UIColor.systemGray6
                               self.nameTxt.backgroundColor = UIColor.systemGray6
                               self.expiryDateTxt.backgroundColor = UIColor.systemGray6
                               self.cvvTxt.backgroundColor = UIColor.systemGray6
                               
                               self.payBtn.setTitleColor(.white, for: .disabled)
                           }
                       }

            
            let timestamp = data["date"] as? Timestamp
            let date = timestamp?.dateValue()

            DispatchQueue.main.async {
                self.serviceLbl.text = service
                self.categoryLbl.text = category
                self.timeLbl.text = time
                self.servicePriceLbl.text = "AED \(price)"
                let taxRate = 0.05 // 5% VAT
                let taxAmount = price * taxRate
                let totalWithTax = price + taxAmount

                self.taxLbl.text = String(format: "AED %.2f", taxAmount)
                self.totalLbl.text = String(format: "AED %.2f", totalWithTax)

                if let date = date {
                    let formatter = DateFormatter()
                    formatter.dateStyle = .medium
                    self.dateLbl.text = formatter.string(from: date)
                }
            }

            self.fetchProviderName(providerId: providerId)
        }
    }
    
    // MARK: - Fetch Provider Name
    func fetchProviderName(providerId: String) {

        db.collection("serviceProviders").document(providerId).getDocument { snapshot, error in

            if let error = error {
                print("❌ Error fetching provider:", error.localizedDescription)
                return
            }

            guard let data = snapshot?.data() else {
                print("❌ Provider not found")
                return
            }

            let name = data["name"] as? String ?? "Unknown"

            DispatchQueue.main.async {
                self.providerLbl.text = name
            }
        }
    }
    // MARK: - PAY BTN ACTION
    @IBAction func payButtonTapped(_ sender: Any) {
      guard let holderName = nameTxt.text,
              let rawCardNumber = cardNumberTxt.text,
              let rawExpiryDate = expiryDateTxt.text,
              let rawCVV = cvvTxt.text,
              !holderName.isEmpty,
              !rawCardNumber.isEmpty,
              !rawExpiryDate.isEmpty,
              !rawCVV.isEmpty else {
            
            showErrorAlert(message: "Please fill in all fields.")
            return
        }

        // ✅ Trim inputs (use ONLY these after this point)
        let cardHolderName = holderName.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
        let cardNumber = rawCardNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        let expiryDate = rawExpiryDate.trimmingCharacters(in: .whitespacesAndNewlines)
        let cvv = rawCVV.trimmingCharacters(in: .whitespacesAndNewlines)

        // ✅ Validation
        if !cardHolderName.allSatisfy({ $0.isLetter || $0.isWhitespace }) {
            showErrorAlert(message: "Name must contain only letters.")
            return
        }
        if cardNumber.count != 16 || !cardNumber.allSatisfy({ $0.isNumber }) {
            showErrorAlert(message: "Card number must be 16 digits.")
            return
        }

        if expiryDate.count != 4 || !expiryDate.allSatisfy({ $0.isNumber }) {
            showErrorAlert(message: "Expiry date must be 4 digits (MMYY).")
            return
        }

        if cvv.count != 3 || !cvv.allSatisfy({ $0.isNumber }) {
            showErrorAlert(message: "CVV must be 3 digits.")
            return
        }

        // ✅ Booking data
        guard let booking = currentBookingData else {
            showErrorAlert(message: "Payment data not found.")
            return
        }

        let providerId = booking["providerId"] as? String ?? ""
        let category = booking["category"] as? String ?? ""
        let serviceType = booking["serviceType"] as? String ?? ""
        let price = booking["price"] as? Double ?? 0

        // ✅ User ID
        guard let userId = Auth.auth().currentUser?.uid else {
            showErrorAlert(message: "User not logged in.")
            return
        }

        // ✅ Fetch user name
        db.collection("users").document(userId).getDocument { snapshot, error in
            
            if let error = error {
                print("❌ Error fetching user:", error)
                self.showAlert(message: "Failed to fetch user info.")
                return
            }
            
            let userName = snapshot?.data()?["name"] as? String ?? "Unknown"
            
            // ✅ Payment data
            let paymentData: [String: Any] = [
                "userId": userId,
                "userName": userName,
                "providerId": providerId,
                "category": category,
                "serviceType": serviceType,
                "price": price,
                "status": "Paid",
                "createdAt": Timestamp(date: Date())
            ]
            
            // ✅ Save to Firestore
            self.db.collection("Payments").addDocument(data: paymentData) { error in
                
                if let error = error {
                    print("❌ Error saving payment:", error.localizedDescription)
                    self.showAlert(message: "Failed to Pay: \(error.localizedDescription)")
                } else {
                    print("✅ Payment recorded successfully")
                    
                    // ✅ MARK BOOKING AS PAID
                    self.db.collection("Bookings")
                        .document(self.bookingId)
                        .updateData(["status": "paid"])
                    
                    self.showPaymentSuccessPopup()
                    self.resetPaymentForm()
                }
            }
        }
}
    // MARK: - RESET FORM ACTION
    //  Optional: Reset the form after booking
    func resetPaymentForm() {
        cardNumberTxt.text = ""
        nameTxt.text = ""
        expiryDateTxt.text = ""
        cvvTxt.text = ""
        
        view.endEditing(true)
    }
  
    // MARK: - SHOW MISSING AND ERROR ALERT
  func showAlert(message: String) {
      let alert = UIAlertController(title: "Missing Information",
                                    message: message,
                                    preferredStyle: .alert)
      alert.addAction(UIAlertAction(title: "OK", style: .default))
      present(alert, animated: true)
  }

func showErrorAlert(message: String) {
    let alert = UIAlertController(
        title: "Invalid Input",
        message: message,
        preferredStyle: .alert
    )
    
    alert.addAction(UIAlertAction(title: "OK", style: .default))
    
    present(alert, animated: true)
}
    // MARK: - SUCCESS ALERT FUNC
 func showPaymentSuccessPopup() {
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .alert)
        
        // ✅ Checkmark icon
        let image = UIImage(systemName: "checkmark.circle.fill")
        let imageView = UIImageView(image: image)
        imageView.tintColor = .systemGreen
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        alert.view.addSubview(imageView)
        
        NSLayoutConstraint.activate([
            imageView.centerXAnchor.constraint(equalTo: alert.view.centerXAnchor),
            imageView.topAnchor.constraint(equalTo: alert.view.topAnchor, constant: 20),
            imageView.widthAnchor.constraint(equalToConstant: 50),
            imageView.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        // ✅ Message
        alert.title = "\n\n\nPayment Successful!"
        alert.message = "Your payment was completed successfully."
        
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            self.navigationController?.popViewController(animated: true)
            // ✅ Close screen after OK
            if let nav = self.navigationController {
                nav.popViewController(animated: true)   // if pushed
            } else {
                self.dismiss(animated: true)            // if presented
            }
        })
        
        present(alert, animated: true)
    }
}
