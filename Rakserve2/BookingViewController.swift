//
//  BookingViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 28/02/2026.
//

import UIKit
import FirebaseFirestore
import FirebaseFirestoreCombineSwift
import FirebaseAuth

class BookingViewController: UIViewController, UIPickerViewDelegate, UIPickerViewDataSource  {
    //MARK: - OUTLIERS
    @IBOutlet weak var header: UIStackView!
    @IBOutlet var dateLbl: UILabel!
    @IBOutlet var selectDateBtn: UIDatePicker!
    @IBOutlet var timeLbl: UILabel!
    @IBOutlet var serviceCategoryLbl: UILabel!
    @IBOutlet weak var categoryPicker: UIPickerView!
    @IBOutlet var serviceTypeLbl: UILabel!
    @IBOutlet weak var typePicker: UIPickerView!
    @IBOutlet var descriptionLbl: UILabel!
    @IBOutlet var descriptionTxt: UITextField!
    @IBOutlet var photoLbl: UILabel!
    @IBOutlet var addressLbl: UILabel!
    @IBOutlet var addressTxt: UITextField!
    @IBOutlet var notesLbl: UILabel!
    @IBOutlet var notesTxt: UITextField!
    @IBOutlet weak var timepicker: UIDatePicker!
    //MARK: - VARIABLES
    let transparentView = UIView()
    var categories: [Category] = []
    var serviceTypes: [ServiceType] = []
    var selectedCategory: Category?
    var selectedServiceType: ServiceType?
    var selectedProvider: service_providers?
    
    let collection = Firestore.firestore().collection("serviceProviders")
    let db = Firestore.firestore()
    
    var carServiceTypes: [CarServiceType] = []
    var homeServiceTypes: [HomeServiceType] = []
    var repairServicesTypes: [RepairServicesType] = []
    var gardeningServicesTypes: [GardeningServicesType] = []
    
    var selectedDate: Date?
    var selectedTime: String?
    var hasOpenedPayment = false
    var selectedProviderId: String?
    
    //MARK: - DATE PICKER
    func setupDatePicker() {
        selectDateBtn.datePickerMode = .date
        selectDateBtn.preferredDatePickerStyle = .wheels
        selectDateBtn.minimumDate = Date()
        
    }
    //MARK: - TIME PICKER
    func setupTimePicker() {
        timepicker.datePickerMode = .time
        timepicker.preferredDatePickerStyle = .wheels
        timepicker.minimumDate = nil
        
    }
    //MARK: - UPDATE DATE LABEL
    func updateDateLabel(with date: Date) {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        dateLbl.text = formatter.string(from: date)
    }
    //MARK: - VIEWDIDLOAD
    override func viewDidLoad() {
        super.viewDidLoad()
        //HEADER STYLE
        header.layer.cornerRadius = 14
        header.layer.maskedCorners = [
            .layerMinXMinYCorner, // top-left
            .layerMaxXMinYCorner  // top-right
        ]
        header.layer.masksToBounds = true
        
        categoryPicker.delegate = self
        categoryPicker.dataSource = self
        
        typePicker.delegate = self
        typePicker.dataSource = self
        
        setupDatePicker()
        setupTimePicker()
        fetchCategories()
        // Add target for date picker
        selectDateBtn.addTarget(self, action: #selector(dateChanged(_:)), for: .valueChanged)
        timepicker.addTarget(self, action: #selector(timeChanged(_:)), for: .valueChanged)
    }
    //MARK: - DATE CHANGE FUNC
    @objc func dateChanged(_ sender: UIDatePicker) {
        selectedDate = sender.date
        
        // ✅ Smart restriction
        if Calendar.current.isDateInToday(sender.date) {
            timepicker.minimumDate = Date()
        } else {
            timepicker.minimumDate = nil
        }
        
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
    }
    //MARK: - TIME CHANGE FUNC
    @objc func timeChanged(_ sender: UIDatePicker) {
        let formatter = DateFormatter()
        formatter.dateFormat = "hh:mm a"
        selectedTime = formatter.string(from: sender.date)
    }
    //MARK: - Fetch categorys
    func fetchCategories() {
        db.collection("Category").getDocuments { snapshot, error in
            if let error = error {
                print("Error fetching categories: \(error)")
                return
            }
            self.categories = snapshot?.documents.compactMap { try? $0.data(as: Category.self) } ?? []
            self.categoryPicker.reloadAllComponents()
        }
    }
    //MARK: - FETCH SERVICE TYPE
    func fetchServiceTypes(for category: Category) {
        var collectionName = ""
        
        switch category.serviceCategory {
        case "Car Services":
            collectionName = "CarServicesType"
        case "Home Services":
            collectionName = "HomeServicesType"
        case "Repair Services":
            collectionName = "RepairServicesType"
        case "Gardening Services":
            collectionName = "GardeningServicesType"
        default:
            return
        }
        
        db.collection(collectionName).getDocuments { snapshot, error in
            if let error = error {
                print("Error fetching service types: \(error)")
                return
            }
            self.serviceTypes = snapshot?.documents.compactMap { try? $0.data(as: ServiceType.self) } ?? []
            self.typePicker.reloadAllComponents()
        }
    }
    //MARK: - PICKER VIEW FUNCTIONS
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView == categoryPicker {
            return categories.count + 1
        } else {
            return serviceTypes.count + 1
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView == categoryPicker {
            if row == 0 { return "Select Category" }
            return categories[row - 1].serviceCategory
        } else {
            if row == 0 { return "Select Service Type" }
            //return serviceTypes[row - 1].serviceType
            let service = serviceTypes[row - 1]
            return "\(service.serviceType) - \(service.price) AED"
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == categoryPicker {
            if row == 0 {
                selectedCategory = nil
                serviceTypes = []
                typePicker.reloadAllComponents()
            } else {
                selectedCategory = categories[row - 1]
                fetchServiceTypes(for: selectedCategory!)
            }
        } else {
            if row == 0 {
                selectedServiceType = nil
            } else {
                selectedServiceType = serviceTypes[row - 1]
            }
        }
    }
    //MARK: - FIND COMPLETED BOOKINGS
    func listenForCompletedBookings() {
        
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        db.collection("Bookings")
            .whereField("userId", isEqualTo: userId)
            .addSnapshotListener { snapshot, error in
                
                guard let documents = snapshot?.documents else { return }
                
                for document in documents {
                    
                    if let booking = Booking(document: document),
                       booking.status == "completed",
                       !self.hasOpenedPayment {
                        
                        self.hasOpenedPayment = true
                        
                        self.sendNotification(for: booking)
                    }
                }
            }
    }
    //MARK: - SEND NOTIFICATION TO THE USER
    func sendNotification(for booking: Booking) {
        
        let content = UNMutableNotificationContent()
        content.title = "Payment Required 💳"
        content.body = "Your service is completed. Tap to pay."
        content.sound = .default
        
        content.userInfo = ["bookingId": booking.id]
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    //MARK: - CONFLICT TIME AND DATE
    func checkBookingConflict(date: Date, time: String, providerId: String, completion: @escaping (Bool) -> Void) {
        
        db.collection("Bookings")
            .whereField("providerId", isEqualTo: providerId)
            .whereField("time", isEqualTo: time)
            .getDocuments { snapshot, error in
                
                if let error = error {
                    print("Error checking conflict: \(error)")
                    completion(false)
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion(false)
                    return
                }
                
                let calendar = Calendar.current
                
                for doc in documents {
                    if let timestamp = doc.data()["date"] as? Timestamp {
                        let bookedDate = timestamp.dateValue()
                        
                        // ✅ Compare ONLY date (ignore time inside Date object)
                        if calendar.isDate(bookedDate, inSameDayAs: date) {
                            completion(true) // ❌ conflict found
                            return
                        }
                    }
                }
                completion(false) // ✅ no conflict
            }
    }
    //MARK: - BOOK BTN ACTION
    @IBAction func BookTapped(_ sender: Any) {
        // 1️⃣ Validate inputs
        guard let date = selectedDate else {
            showAlert(message: "Please select a date for the service")
            return
        }
        
        guard let time = selectedTime else {
            showAlert(message: "Please select a time for the service")
            return
        }
        
        guard let category = selectedCategory else {
            showAlert(message: "Please select a service category")
            return
        }
        
        guard let serviceType = selectedServiceType else {
            showAlert(message: "Please select a service type")
            return
        }
        
        guard let address = addressTxt.text, !address.isEmpty else {
            showAlert(message: "Please enter the service address")
            return
        }
        
        let notes = notesTxt.text ?? ""
        
        guard let userId = Auth.auth().currentUser?.uid else {
            showAlert(message: "You must be logged in to book a service")
            return
        }
        
        guard let providerId = selectedProviderId else {
            showAlert(message: "Provider not selected.")
            return
        }
        // ✅ 2️⃣ CHECK CONFLICT FIRST
        checkBookingConflict(date: date, time: time, providerId: providerId) { isConflict in
            
            if isConflict {
                // ❌ Show alert if conflict
                DispatchQueue.main.async {
                    self.showConflictAlert(message: "This time slot is already booked. Please choose another time or date.")
                }
                return
            }
        }
            // 3 Prepare data
            let bookingData: [String: Any] = [
                "userId": userId,
                "providerId": providerId,
                "category": category.serviceCategory,
                "serviceType": serviceType.serviceType,
                "price": serviceType.price,
                "description": descriptionTxt.text ?? "",
                "date": Timestamp(date: date),
                "time": time,
                "address": address,
                "notes": notes,
                "status": "pending",   // pending until provider accepts
                "createdAt": Timestamp(date: Date())
            ]
            
            // 4 Save to Firestore
            db.collection("Bookings").addDocument(data: bookingData) { error in
                if let error = error {
                    print("❌ Error saving booking: \(error.localizedDescription)")
                    self.showAlert(message: "Failed: \(error.localizedDescription)")
                } else {
                    print("✅ Booking created successfully")
                    self.resetBookingForm()
                    self.showBookingPendingPopup()
     
                    // ✅ Dismiss screen after short delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        self.dismiss(animated: true)
                    }
                }
            }
        }
    //MARK: - RESET BOOKING FORM FUNCTION
        //  Reset the form after booking
        func resetBookingForm() {
            selectedDate = nil
            selectedTime = nil
            selectedCategory = nil
            selectedServiceType = nil
            addressTxt.text = ""
            notesTxt.text = ""
            
            dateLbl.text = "Select Date"
            timeLbl.text = "Select Time"
            
            categoryPicker.selectRow(0, inComponent: 0, animated: true)
            typePicker.selectRow(0, inComponent: 0, animated: true)
            
            serviceTypes = []
            typePicker.reloadAllComponents()
        }
    //MARK: - MISSING AND ERROR ALERTS
        func showAlert(message: String) {
            let alert = UIAlertController(title: "Missing Information",
                                          message: message,
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    //MARK: - CONFILICTS ALERT
        func showConflictAlert(message: String) {
            let alert = UIAlertController(title: "Time Not Available",
                                          message: message,
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Change Time", style: .default))
            present(alert, animated: true)
        }
    //MARK: - BOOKING SUCSSES ALERT
        func showBookingPendingPopup() {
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
            alert.title = "\n\n\nBooking Sent"
            alert.message = "Your booking is currently pending.\nYou will be notified once the provider accepts it."
            
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                self.navigationController?.popViewController(animated: true)
            })
            
            present(alert, animated: true)
        }
}
