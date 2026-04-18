//
//  ServiceproviderFormViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 12/03/2026.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore


class ServiceproviderFormViewController: UIViewController, UIPickerViewDelegate, UIPickerViewDataSource {
    
    // MARK: - Firestore Data
        let db = Firestore.firestore()
        var categories: [String] = []
        var services: [String] = []
        
        var selectedCategory: String?
        var selectedService: String?

    //MARK: -outlets
    @IBOutlet weak var cardview: UIStackView!
    @IBOutlet weak var formView: UIStackView!
    @IBOutlet weak var bioTxt: UITextView!
    @IBOutlet weak var experienceYearLbl: UILabel!
    @IBOutlet weak var experienceStepper: UIStepper!
    @IBOutlet weak var serviceTypePicker: UIPickerView!
    @IBOutlet weak var serviceCategoryPicker: UIPickerView!
    @IBOutlet weak var submitBtn: UIButton!
    
    //MARK: -viewdidload

    override func viewDidLoad() {
        super.viewDidLoad()
        serviceCategoryPicker.delegate = self
        serviceCategoryPicker.dataSource = self
        serviceTypePicker.delegate = self
        serviceTypePicker.dataSource = self
               
        bioTxt.layer.borderWidth = 1
        bioTxt.layer.borderColor = UIColor.gray.cgColor
        bioTxt.layer.cornerRadius = 5
        
        checkApprovalStatus()

        experienceStepper.minimumValue = 0
        experienceStepper.maximumValue = 40
        experienceStepper.stepValue = 1
        experienceStepper.value = 0

        experienceYearLbl.text = "0 Years"
    }
    //MARK: -layoutsubview

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        cardview.layer.cornerRadius = 14
        cardview.layer.maskedCorners = [
            .layerMinXMinYCorner, // top-left
            .layerMaxXMinYCorner  // top-right
        ]
        cardview.layer.masksToBounds = true
        
        formView.layer.cornerRadius = 8
        formView.clipsToBounds = true
    }
    
    //MARK: - STEPPER ACTION
    @IBAction func experienceYearClick(_ sender: UIStepper) {
        let years = Int(sender.value)
            experienceYearLbl.text = "\(years) Years"
    }
    //MARK: - SUBMIT BTN ACTION
    @IBAction func submitClick(_ sender: Any) {
       guard let userID = Auth.auth().currentUser?.uid else { return }

                let descriptionText = bioTxt.text ?? ""
                let experience = Int(experienceStepper.value)

                let data: [String: Any] = [
                    "category": selectedCategory ?? "",
                    "serviceType": selectedService ?? "",
                    "description": descriptionText,
                    "experienceYears": experience,
                    "profileCompleted": true,
                    "status": "pending"
                ]

                db.collection("serviceProviders").document(userID).setData(data, merge: true) { error in
                    
                    if let error = error {
                        print("Error saving: \(error.localizedDescription)")
                        return
                    }

                    let alert = UIAlertController(
                        title: "Success",
                        message: "Your service details are saved!",
                        preferredStyle: .alert
                    )

                    alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                        self.disableForm()
                        self.showPendingMessage()
                        

                    })

                    self.present(alert, animated: true)
                }
            }
    //MARK: - RESET FUNC
    func resetForm() {
        bioTxt.text = ""
        experienceStepper.value = 0
        experienceYearLbl.text = "0 Years"
        
        if !categories.isEmpty {
            selectedCategory = categories.first
            serviceCategoryPicker.selectRow(0, inComponent: 0, animated: true)
            if let category = selectedCategory {
                loadServices(for: category)
            }
        }
    }
    
    // MARK: - Check Admin Approval
    func checkApprovalStatus() {
        guard let userID = Auth.auth().currentUser?.uid else { return }

           db.collection("serviceProviders").document(userID).getDocument { snapshot, error in
               if let data = snapshot?.data() {

                   let profileCompleted = data["profileCompleted"] as? Bool ?? false

                   if profileCompleted == true {
                       self.showPendingMessage()
                       self.disableForm()
                   } else {
                       self.loadCategories()
                   }
               }
           }
    }
       
    //MARK: - func showPendingMessage
     func showPendingMessage() {
        let pendingAlert = UIAlertController(
            title: "Pending Approval",
            message: "Your account is waiting for admin approval. You cannot fill your service details yet.",
            preferredStyle: .alert
        )

        pendingAlert.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
            // Navigate to LoginViewController after tapping OK
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let loginVC = storyboard.instantiateViewController(withIdentifier: "LoginViewController") as? UIViewController {
                loginVC.modalPresentationStyle = .fullScreen
                self.present(loginVC, animated: true)
            }
        }))

        self.present(pendingAlert, animated: true)
    }
    //MARK: - DISABLE FORM AFTER SUBMIT FUNC
    func disableForm() {
        serviceCategoryPicker.isUserInteractionEnabled = false
        serviceTypePicker.isUserInteractionEnabled = false
        bioTxt.isEditable = false
        experienceStepper.isEnabled = false
        experienceYearLbl.isEnabled = false
        submitBtn.isEnabled = false
    }
    
    // MARK: - Load Categories & Services
    func loadCategories() {
        db.collection("Category").getDocuments { snapshot, error in
            
            if let snapshot = snapshot {
                
                self.categories = snapshot.documents.map { document in
                    return document["serviceCategory"] as? String ?? ""
                }
                
                self.selectedCategory = self.categories.first
                
                self.serviceCategoryPicker.reloadAllComponents()
                
                if let firstCategory = self.selectedCategory {
                    self.loadServices(for: firstCategory)
                }
            }
        }
    }
    func loadServices(for category: String) {

        var collectionName = ""

        if category == "Car Services" {
            collectionName = "CarServicesType"
        }
        else if category == "Home Services" {
            collectionName = "HomeServicesType"
        }
        else if category == "Gardening Services" {
            collectionName = "GardeningServicesType"
        }
        else if category == "Repair Services" {
            collectionName = "RepairServicesType"
        }

        // 🔴 Prevent crash
           guard !collectionName.isEmpty else {
               print("No collection for category:", category)
               return
           }
        db.collection(collectionName).getDocuments { snapshot, error in
            
            if let snapshot = snapshot {
                
                self.services = snapshot.documents.map { $0["serviceType"] as? String ?? "" }
                
                self.selectedService = self.services.first
                
                self.serviceTypePicker.reloadAllComponents()
            }
        }
    }
    
    // MARK: - Picker DataSource & Delegate
    func numberOfComponents(in pickerView: UIPickerView) -> Int { return 1 }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return pickerView == serviceCategoryPicker ? categories.count : services.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return pickerView == serviceCategoryPicker ? categories[row] : services[row]
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == serviceCategoryPicker {
                selectedCategory = categories[row]
                
                if let category = selectedCategory {
                    loadServices(for: category)
                }
                
            } else if pickerView == serviceTypePicker {
                selectedService = services[row]
        }
    }
}
