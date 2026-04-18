//
//  ServiceProviderFeedbackViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 16/02/2026.
//

import UIKit
import FirebaseFirestore
import FirebaseFirestoreCombineSwift
import FirebaseAuth

class ServiceProviderFeedbackViewController: UIViewController, UIPickerViewDelegate, UIPickerViewDataSource {
    // MARK: - OUTLETS
    @IBOutlet weak var pickerView: UIPickerView!
    @IBOutlet weak var commentTextView: UITextView!
    @IBOutlet weak var star1: UIButton!
    @IBOutlet weak var star2: UIButton!
    @IBOutlet weak var star3: UIButton!
    @IBOutlet weak var star4: UIButton!
    @IBOutlet weak var star5: UIButton!
    @IBOutlet weak var submitFeedback: UIButton!
    // MARK: - VARIABLES

    var completedServices: [Service] = []
    var selectedServiceId: String?
    let db = Firestore.firestore()
    var selectedRating = 0
    //var providerName = "Provider"
    let collection = Firestore.firestore().collection("Feedback")
    private var stars: [UIButton] = [UIButton]()
    // MARK: - VIEWDIDLOAD
        override func viewDidLoad() {

            super.viewDidLoad()

            //providerLabel.text = providerName

            setupStars()
            pickerView.delegate = self
            pickerView.dataSource = self
               
            fetchCompletedServices()

        }
    // MARK: - PICKER FUNCS
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1

    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return completedServices.count + 1

    }
    func pickerView(_ pickerView: UIPickerView,
                    titleForRow row: Int,
                    forComponent component: Int) -> String? {
        if row == 0 {
               return "Select service provider to rate"
           } else {
               let service = completedServices[row - 1]
               return "\(service.title)- \(service.status)- \(service.createdAt)"
           }
    }
 
    func pickerView(_ pickerView: UIPickerView,
                    didSelectRow row: Int,
                    inComponent component: Int) {
        if row == 0 {
            selectedServiceId = nil   // no service selected yet
        } else {
            selectedServiceId = completedServices[row - 1].id
        }
    }
    func pickerView(_ pickerView: UIPickerView,
                    viewForRow row: Int,
                    forComponent component: Int,
                    reusing view: UIView?) -> UIView {

        let label = UILabel()
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 16)

        if row == 0 {
            // ✅ Placeholder
            label.text = "Select service provider to rate"
            label.textColor = .gray
        } else if row <= completedServices.count {
            // Dynamic data
            let service = completedServices[row - 1]
            label.text = "\(service.title) - \(service.status) "
            label.textColor = .black
        }

        return label
    }

    // MARK: - FETCH COMPLETED SERVICES FUNC
    func fetchCompletedServices() {
        
        guard let userId = Auth.auth().currentUser?.uid else {
            print("❌ No logged in user")
            return
        }
        
        print("Looking for bookings for:", userId)
       
        db.collection("Feedback")
            .whereField("userId", isEqualTo: userId)
            .getDocuments { feedbackSnapshot, error in
                
                let ratedBookingIds = feedbackSnapshot?.documents.compactMap {
                    $0.data()["bookingId"] as? String
                } ?? []
                
                print("Rated bookings:", ratedBookingIds)
                
                // 2️⃣ Now fetch completed bookings
                self.db.collection("Bookings")
                    .whereField("status", isEqualTo: "completed")
                    .whereField("userId", isEqualTo: userId)
                    .getDocuments { snapshot, error in
                        
                        let allServices = snapshot?.documents.compactMap {
                            Service(document: $0)
                        } ?? []
                        
                        // 3️⃣ Filter out already rated ones
                        self.completedServices = allServices.filter {
                            !ratedBookingIds.contains($0.id)
                        }
                        
                        let remainingCount = self.completedServices.count
                        
                        self.pickerView.reloadAllComponents()
                
                        if remainingCount == 0 {
                            self.showInfoAlert(
                                title: "No Services",
                                message: "You already submitted feedback for all completed services."
                            )
                            self.selectedServiceId = nil
                        } else {
                            self.showInfoAlert(
                                title: "Services Info",
                                message: "Remaining services to rate: \(remainingCount)"
                            )
                            
                            self.selectedServiceId = self.completedServices[0].id
                        }
                    }
            }
    }
    // MARK: - SUBMIT BTN ACTION
    @IBAction func submitTapped(_ sender: UIButton) {
    
        // 1️⃣ Check rating
        guard selectedRating > 0 else {
            let alert = UIAlertController(
                title: "Rating Required",
                message: "Please select a star rating before submitting.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        // 2️⃣ Make sure user is logged in
            guard let userId = Auth.auth().currentUser?.uid else {
                let alert = UIAlertController(
                    title: "Not Logged In",
                    message: "You must be logged in to submit feedback.",
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                present(alert, animated: true)
                return
            }

        let comment = commentTextView.text ?? ""

           // 2️⃣ Make sure a service is selected
           guard let selectedServiceId = selectedServiceId,
                 let selectedService = completedServices.first(where: { $0.id == selectedServiceId }),
        let providerId = selectedService.providerId
        else {
               print("❌ No service selected")
               return
           }

           // 3️⃣ Prepare data
           let data: [String: Any] = [
               "userId": selectedService.userId,
               "serviceType": selectedService.title,
               "bookingId": selectedService.id,
               "type": "Service Provider Feedback",
               "providerId": providerId,
               "name": selectedService.providerName ?? "Unknown",
               "rating": selectedRating,
               "comment":comment,
               "date": Timestamp(date: Date())
           ]

        collection.addDocument(data: data) { error in
            if let error = error {
                let alert = UIAlertController(
                    title: "Error ❌",
                    message: "Failed to submit feedback: \(error.localizedDescription)",
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                self.present(alert, animated: true)
                print("❌ Firebase Error:", error.localizedDescription)
            } else {
                print("✅ Feedback saved successfully")
                
                // 1️⃣ Remove the submitted service from the array
                if let index = self.completedServices.firstIndex(where: { $0.id == selectedServiceId }) {
                    self.completedServices.remove(at: index)
                }

                // 2️⃣ Reload picker immediately
                self.pickerView.reloadAllComponents()

                // 3️⃣ Reset selectedServiceId
                self.selectedServiceId = self.completedServices.first?.id

                // 4️⃣ Show success alert
                self.showSuccessAlert()
            }
        }
        //saveFeedback()
    }
    // MARK: -SETUP STARS
      func setupStars() {
          stars = [star1, star2, star3, star4, star5]

          for (index, star) in stars.enumerated() {
        star.tag = index + 1
        star.addTarget(self, action: #selector(starTapped(_:)), for: .touchUpInside)
        star.layer.cornerRadius = 5
        star.layer.borderWidth = 1
        star.layer.borderColor = UIColor.gray.cgColor
    }
}
        // MARK: -STAR TAPPED
        @objc func starTapped(_ sender: UIButton) {
         
            if selectedRating == sender.tag {

                // ✅ unselect all stars
                selectedRating = 0

            } else {

                // ✅ select stars
                selectedRating = sender.tag
            }

            updateStars()

        }
        // MARK: -UPDATE STAR UI
        func updateStars() {
            for star in stars {
                if star.tag <= selectedRating {
                    star.setImage(UIImage(systemName: "star.fill"), for: .normal)
                    star.tintColor = .systemYellow
                } else {
                    star.setImage(UIImage(systemName: "star"), for: .normal)
                    star.tintColor = .gray
                }
            }
        }


       /* // MARK: -SAVE TO FIREBASE
        func saveFeedback() {

            // 1️⃣ Check rating
            guard selectedRating > 0 else {
                let alert = UIAlertController(
                    title: "Rating Required",
                    message: "Please select a star rating before submitting.",
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                present(alert, animated: true)
                return
            }
            // 2️⃣ Make sure user is logged in
                guard let userId = Auth.auth().currentUser?.uid else {
                    let alert = UIAlertController(
                        title: "Not Logged In",
                        message: "You must be logged in to submit feedback.",
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: "OK", style: .default))
                    present(alert, animated: true)
                    return
                }

            let comment = commentTextView.text ?? ""

               // 2️⃣ Make sure a service is selected
               guard let selectedServiceId = selectedServiceId,
                     let selectedService = completedServices.first(where: { $0.id == selectedServiceId }),
            let providerId = selectedService.providerId
            else {
                   print("❌ No service selected")
                   return
               }

               // 3️⃣ Prepare data
               let data: [String: Any] = [
                   "userId": selectedService.userId,
                   "serviceType": selectedService.title,
                   "bookingId": selectedService.id,
                   "type": "Service Provider Feedback",
                   "providerId": providerId,
                   "name": selectedService.providerName ?? "Unknown",
                   "rating": selectedRating,
                   "comment":comment,
                   "date": Timestamp(date: Date())
               ]

            collection.addDocument(data: data) { error in
                if let error = error {
                    let alert = UIAlertController(
                        title: "Error ❌",
                        message: "Failed to submit feedback: \(error.localizedDescription)",
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(alert, animated: true)
                    print("❌ Firebase Error:", error.localizedDescription)
                } else {
                    print("✅ Feedback saved successfully")
                    
                    // 1️⃣ Remove the submitted service from the array
                    if let index = self.completedServices.firstIndex(where: { $0.id == selectedServiceId }) {
                        self.completedServices.remove(at: index)
                    }

                    // 2️⃣ Reload picker immediately
                    self.pickerView.reloadAllComponents()

                    // 3️⃣ Reset selectedServiceId
                    self.selectedServiceId = self.completedServices.first?.id

                    // 4️⃣ Show success alert
                    self.showSuccessAlert()
                }
            }
        }*/

        // MARK: -SUCCESS ALERT
        func showSuccessAlert() {
            let alert = UIAlertController(
                title: "Success 🎉",
                message: "Feedback submitted successfully!",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                self.resetForm()
            })
            present(alert, animated: true)
        }

        // MARK: RESET FORM
        func resetForm() {
            commentTextView.text = ""
            selectedRating = 0
            updateStars()
            
            // Reset picker view to first row
                pickerView.selectRow(0, inComponent: 0, animated: true)
        }



    // MARK: -SUCCESS ALERT
    func showAlert() {
        let alert = UIAlertController(
            title: "Success 🎉",
            message: "Feedback submitted successfully!",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    // MARK: - INFO ALERT
    func showInfoAlert(title: String, message: String) {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        
        present(alert, animated: true)
    }
    
}
