//
//  SPProfileViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 06/02/2026.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore

class SPProfileViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, UITableViewDelegate, UITableViewDataSource  {
    //MARK: - VARIABLES
    private var isEditingProfile = false
    
    var servicesByCategory: [String: [String]] = [:]
    var categoryKeys: [String] = []
    var selectedServiceTypes: [String] = []
    // Array to store selected services (e.g., ["Car", "Home"])
    var selectedCategories: [String] = []
    
    let categoriesList = ["Car", "Home", "Repair", "Gardening"]
    
    var originalButtonColors: [UIButton: UIColor] = [:]
    
    //MARK: - OUTLETS
    @IBOutlet weak var cancelBtn: UIButton!
    
    @IBOutlet weak var takePhotoBtn: UIButton!
    
    @IBOutlet weak var profileImageView: UIImageView!
    
    @IBOutlet weak var fullNameTxt: UITextField!
    
    @IBOutlet weak var phoneTxt: UITextField!
    
    @IBOutlet weak var emailTxt: UITextField!
    
    @IBOutlet weak var editProfileBtn: UIButton!
    
    @IBOutlet weak var locationTxt: UITextField!
    
    @IBOutlet weak var nameLabel: UILabel!
    
    @IBOutlet weak var roleLabel: UILabel!
    
    @IBOutlet weak var header: UIStackView!
    
    @IBOutlet weak var PStack: UIStackView!
    @IBOutlet weak var SPStack: UIStackView!
    
    @IBOutlet weak var proBioTxt: UITextView!
    
    @IBOutlet weak var carBtn: UIButton!
    
    @IBOutlet weak var homeBtn: UIButton!
    
    @IBOutlet weak var repairBtn: UIButton!
    
    @IBOutlet weak var gardeningBtn: UIButton!
    @IBOutlet weak var experienceYearLbl: UILabel!
    @IBOutlet weak var experienceStepper: UIStepper!
    @IBOutlet weak var tableView: UITableView!
    //MARK: - viewdidload
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupUI()
        setEditingEnabled(false)
        cancelBtn.isHidden = true
        //loadUserData()
        takePhotoBtn.isHidden = true
        
        setupProfileImage()
        
        let categoryButtons = [carBtn, homeBtn, repairBtn, gardeningBtn]
        categoryButtons.forEach { btn in
            if let btn = btn {
                originalButtonColors[btn] = btn.backgroundColor
            }
        }
      
        guard let uid = Auth.auth().currentUser?.uid else {
                   clearProfileData()
                   return
               }

               checkUserRoleAndLoad(uid: uid)

        experienceStepper.minimumValue = 0
        experienceStepper.maximumValue = 40
        experienceStepper.stepValue = 1
        experienceStepper.value = 0

        experienceYearLbl.text = "0 Years"
      
        tableView.delegate = self
        tableView.dataSource = self
        
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        setupStackViewCorners()
        
    }
    
    // MARK: - ROLE CHECK
        private func checkUserRoleAndLoad(uid: String) {

            Firestore.firestore().collection("users").document(uid).getDocument { snap, error in

                if let data = snap?.data() {

                    let role = data["role"] as? String ?? ""

                    if role != "provider" {
                        print("❌ Wrong VC: Not a provider")
                        self.clearProfileData()
                        return
                    }

                    print("✅ Provider confirmed")

                    self.fetchUserData()
                    self.getUserEmail()
                }
            }
        }
    // MARK: - STEPPER ACTION
    @IBAction func experienceYearClick(_ sender: UIStepper) {
        let years = Int(sender.value)
            experienceYearLbl.text = "\(years) Years"
    }
    // MARK: - UI Setup
    private func setupUI() {
        profileImageView.layer.cornerRadius = profileImageView.frame.width / 2
        profileImageView.clipsToBounds = true
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.layer.shadowColor = UIColor.black.cgColor
        profileImageView.layer.shadowOpacity = 0.3
        profileImageView.layer.shadowRadius = 4
        profileImageView.layer.shadowOffset = CGSize(width: 0, height: 2)
        profileImageView.clipsToBounds = false
        
        let fields = [fullNameTxt, emailTxt, phoneTxt, locationTxt]
        fields.forEach {
            $0?.borderStyle = .roundedRect
        }
        editProfileBtn.setTitle("Edit Profile", for: .normal)
    }
    private func setupStackViewCorners() {
        header.layer.cornerRadius = 14
        header.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        header.layer.masksToBounds = true
        
        PStack.layer.cornerRadius = 8
        PStack.clipsToBounds = true
        
        SPStack.layer.cornerRadius = 8
        SPStack.clipsToBounds = true
    }
    // MARK: - Enable / Disable Editing
    private func setEditingEnabled(_ enabled: Bool) {
        let editableFields = [fullNameTxt, phoneTxt, locationTxt, proBioTxt ]
        editableFields.forEach {
            $0?.isUserInteractionEnabled = enabled
        }
        emailTxt.isUserInteractionEnabled = false
               let categoryButtons = [carBtn, homeBtn, repairBtn, gardeningBtn]
               categoryButtons.forEach { btn in
                   btn?.isUserInteractionEnabled = enabled
               }
        // Enable / disable experience stepper
        experienceStepper.isEnabled = enabled
        tableView.allowsSelection = enabled
        
               updateCategoryButtons()
    }
    //MARK: - logout action
    @IBAction func logoutBtn(_ sender: UIButton) {
        do {
            
            try Auth.auth().signOut()
            
            print("✅ Logged out")
            
            // ✅ Clear profile data
            clearProfileData()
            
            // ✅ Show alert
            let alert = UIAlertController(
                title: "Logged Out",
                message: "Please login again to view your requests and job history.",
                preferredStyle: .alert
            )
            
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                
                if let customerTabBar = storyboard.instantiateViewController(withIdentifier: "CustomerTabBar") as? UITabBarController {
                    
                    customerTabBar.selectedIndex = 0
                    
                    customerTabBar.modalPresentationStyle = .fullScreen
                    self.present(customerTabBar, animated: true)
                }
            })
            present(alert, animated: true)
            
        }
        catch {
            
            print("Logout error:", error)
            
        }
    }
    // MARK: - clearProfileData
    func clearProfileData() {
        
        nameLabel.text = ""
        roleLabel.text = ""
        
        fullNameTxt.text = ""
        emailTxt.text = ""
        phoneTxt.text = ""
        locationTxt.text = ""
        proBioTxt.text = ""

        // Reset selected categories
        selectedCategories.removeAll()
        // Reset button appearance
        let categoryButtons = [carBtn, homeBtn, repairBtn, gardeningBtn]
               categoryButtons.forEach { button in
                   button?.isSelected = false
                   if let originalColor = originalButtonColors[button!] {
                       button?.backgroundColor = originalColor
                   }
               }
        // Remove profile image
        profileImageView.image = nil
        
        // ✅ Remove initials label
        profileImageView.subviews.forEach { $0.removeFromSuperview() }
        
        // ✅ Reset experience stepper and label
          experienceStepper.value = 0
          experienceYearLbl.text = "0 Years"
          
          // ✅ hide stepper if you only show it in edit mode
          experienceStepper.isHidden = true
        
    }
    // MARK: -  edit profile Actions
    @IBAction func editProfileClick(_ sender: UIButton) {
        guard Auth.auth().currentUser != nil else {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let loginVC = storyboard.instantiateViewController(withIdentifier: "LoginViewController")
            loginVC.modalPresentationStyle = .formSheet
            
            let alert = UIAlertController(
                title: "Login Required",
                message: "Please login to edit your profile",
                preferredStyle: .alert
            )
        
            // ✅ Add a handler to navigate after clicking OK
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
                self.present(loginVC, animated: true)
            }))
            
            present(alert, animated: true)
            return
        }
        if isEditingProfile {
            
            // SAVE DATA when user taps Save
            saveUserData()
            
            setEditingEnabled(false)
            sender.setTitle("Edit Profile", for: .normal)
            cancelBtn.isHidden = true
            takePhotoBtn.isHidden = true
            experienceStepper.isHidden = true
            view.endEditing(true)
            
        } else {
            
            // Enable editing
            setEditingEnabled(true)
            sender.setTitle("Save", for: .normal)
            cancelBtn.isHidden = false
            takePhotoBtn.isHidden = false
            experienceStepper.isHidden = false
            fullNameTxt.becomeFirstResponder()
        }
        
        isEditingProfile.toggle()
        updateCategoryButtons()

    }
    
    // MARK: - cancel Action
    @IBAction func cancelClick(_ sender: UIButton) {
        isEditingProfile = false
        setEditingEnabled(false)
        editProfileBtn.setTitle("Edit Profile", for: .normal)
        cancelBtn.isHidden = true
        takePhotoBtn.isHidden = true
        experienceStepper.isHidden = true
        
        view.endEditing(true)
        fetchUserData()
    }
    // MARK: - take photo Action
    @IBAction func takePhotoClick(_ sender: UIButton) {
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            let picker = UIImagePickerController()
            picker.delegate = self
            picker.sourceType = .camera
            picker.allowsEditing = true
            present(picker, animated: true)
        } else {
            print("Camera not available")
        }
    }
    // MARK: - image picker func
    // Called when the user takes a photo or selects from gallery
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let image = info[.editedImage] as? UIImage {
            profileImageView.image = image
        } else if let image = info[.originalImage] as? UIImage {
            profileImageView.image = image
        }
        picker.dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
    // MARK: - fetch user data func
    func fetchUserData() {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("No user logged in")
            clearProfileData()
            
            return
        }
        
        let db = Firestore.firestore()
        
        db.collection("serviceProviders").document(uid).getDocument { snapshot, error in
            if let error = error {
                print("Error fetching user:", error)
                return
            }
            
            if let data = snapshot?.data() {
                // Extract values safely
                let name = data["name"] as? String ?? ""
                let role = data["role"] as? String ?? ""
                let phone = data["phone"] as? String ?? ""
                let location = data["location"] as? String ?? ""
                let description = data["description"] as? String ?? ""
                if let services = data["serviceType"] as? [String] {
                    self.selectedServiceTypes = services
                }
                // ✅ Handle category from Firestore (serviceCategory → buttons)
                if let categoriesFromFirestore = data["serviceCategory"] as? [String] {
                    self.selectedCategories = categoriesFromFirestore.map { service in
                        switch service {
                        case "Gardening Services": return "Gardening"
                        case "Repair Services": return "Repair"
                        case "Home Services": return "Home"
                        case "Car Services": return "Car"
                        default: return service
                        }
                    }
                } else {
                    self.selectedCategories = []
                }
                // Update the button colors based on fetched data
                self.updateCategoryButtons()
                self.fetchServicesForSelectedCategories()

                // Load experience
                if let experience = data["experienceYears"] as? Int {
                    self.experienceStepper.value = Double(experience)
                    self.experienceYearLbl.text = "\(experience) Years"
                } else {
                    self.experienceStepper.value = 0
                    self.experienceYearLbl.text = "0 Years"
                }
                
                // Update labels
                self.nameLabel.text = name
                self.roleLabel.text = role
                
                // Update text fields
                self.fullNameTxt.text = name
                self.phoneTxt.text = phone
                self.locationTxt.text = location
                self.proBioTxt.text = description
                
                
                // Show initials
                self.showInitials(name: name)
                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
                
            }
        }
    }
    
    // MARK: - get email func
        func getUserEmail() {
        
        guard let user = Auth.auth().currentUser else {
                // ❌ No logged-in user → clear field
                emailTxt.text = ""
                return
            }
            // ✅ Logged-in user → fetch email
            emailTxt.text = user.email
    }
    // MARK: - profile image
    // Setup default look
    func setupProfileImage() {
        
        profileImageView.backgroundColor = .darkGray
    }
    // MARK: - profile data
    // Show initials
    func showInitials(name: String) {
        
        // Remove old label if exists
        profileImageView.subviews.forEach { $0.removeFromSuperview() }
        
        let initials = getInitials(from: name)
        
        let label = UILabel(frame: profileImageView.bounds)
        
        label.text = initials
        label.textAlignment = .center
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 40, weight: .bold)
        
        profileImageView.image = nil
        profileImageView.addSubview(label)
    }
    // MARK: - GET INITAILS FUNC
    // Get initials from name
    func getInitials(from name: String) -> String {
        
        let words = name.split(separator: " ")
        
        var result = ""
        
        for word in words {
            
            if let first = word.first {
                
                result.append(first)
            }
        }
        
        return result.uppercased()
    }
    // MARK: - save user data
    
    func saveUserData() {
        
        guard let uid = Auth.auth().currentUser?.uid else {
            print("No UID")
            return
        }
        
        let name = fullNameTxt.text ?? ""
        let phone = phoneTxt.text ?? ""
        let location = locationTxt.text ?? ""
        let email = emailTxt.text ?? ""
        let description = proBioTxt.text ?? ""
        let experienceYears = Int(experienceStepper.value) // new
        let serviceTypeToSave = selectedServiceTypes

        let db = Firestore.firestore()
    
        // Map selectedCategories back to Firestore format
            let firestoreCategories = selectedCategories.map { category in
                switch category {
                case "Gardening": return "Gardening Services"
                case "Repair": return "Repair Services"
                case "Home": return "Home Services"
                case "Car": return "Car Services"
                default: return category
                }
            }
            
        db.collection("serviceProviders").document(uid).setData([
            
            "name": name,
            "phone": phone,
            "location": location,
            "email": email,
            "description": description,
            "serviceCategory": firestoreCategories,
            "experienceYears": experienceYears,
            "serviceType": serviceTypeToSave

        ], merge: true) { error in
            
            if let error = error {
                
                print("❌ Error saving:", error)
                
            } else {
                
                print("✅ Profile saved successfully")
                
                self.nameLabel.text = name
                
                // update initials
                self.showInitials(name: name)
                
                self.showSuccessAlert()
            }
        }
    }
    // MARK: - profile updata alert
    
    func showSuccessAlert() {
        
        let alert = UIAlertController(
            title: "Success",
            message: "Profile updated successfully",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        
        present(alert, animated: true)
    }
    // MARK: - check user log in
    
    func checkIfUserLoggedIn() {
        
        if Auth.auth().currentUser == nil {
            
            print("❌ No user logged in")
            
        } else {
            
            print("✅ User logged in service provider")
            
            fetchUserData()
            
            getUserEmail()
        }
    }
    //MARK: - updateCategoryButtons
    func updateCategoryButtons() {
        
        let buttons = [carBtn, homeBtn, repairBtn, gardeningBtn]
        
        buttons.forEach { btn in
            guard let btn = btn, let title = btn.titleLabel?.text else { return }
            
            // Always use the original Storyboard color
            let originalColor = originalButtonColors[btn] ?? .systemGray6
            
            if selectedCategories.contains(title) {
                // Selected → keep original color + maybe add border
                btn.backgroundColor = originalColor
                btn.layer.borderWidth = 5
                btn.layer.borderColor = UIColor.systemYellow.cgColor
                btn.setTitleColor(.label, for: .normal)
            } else {
                // Not selected → original color, no border
                btn.backgroundColor = originalColor
                btn.layer.borderWidth = 0
                btn.setTitleColor(.label, for: .normal)
            }
        }
    }
    //MARK: - cateogary btn Action
    @IBAction func categoryButtonTapped(_ sender: UIButton) {
      // Only allow changes in edit mode
            guard isEditingProfile else { return }
            guard let title = sender.titleLabel?.text else { return }

            if selectedCategories.contains(title) {
                // Deselect: remove from array and reset color
                selectedCategories.removeAll { $0 == title }
            
            } else {
                // Select: add to array and color it
                selectedCategories.append(title)
        
            }
     
        updateCategoryButtons()
        fetchServicesForSelectedCategories()
        print("Current Categories: \(selectedCategories)")
    }
    //MARK: -fetch services
    func fetchServicesForSelectedCategories() {
        
        
        let db = Firestore.firestore()
        var tempData: [String: [String]] = [:]
        
        let group = DispatchGroup()
        
        for category in selectedCategories {
            
            let collectionName = getCollectionName(for: category)
            if collectionName.isEmpty { continue }
            
            group.enter()
            
            db.collection(collectionName).getDocuments { snapshot, error in
                
                var services: [String] = []
                
                if let documents = snapshot?.documents {
                    for doc in documents {
                        if let name = doc["serviceType"] as? String {
                            services.append(name)
                        }
                    }
                }
                
                print("Selected categories: \(self.selectedCategories)")
                print("Fetched data: \(tempData)")
                tempData[category] = services
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            self.servicesByCategory = tempData
            self.categoryKeys = Array(tempData.keys).sorted()
            self.tableView.reloadData()
        }
    }
    // MARK: - COOLECTIONS NAME FUNC
    func getCollectionName(for category: String) -> String {
        switch category {
        case "Car": return "CarServicesType"
        case "Home": return "HomeServicesType"
        case "Repair": return "RepairServicesType"
        case "Gardening": return "GardeningServicesType"
        default: return ""
        }
    }
    // MARK: - TABLE VIEW FUNCS
    func numberOfSections(in tableView: UITableView) -> Int {
        return categoryKeys.count
    }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return categoryKeys[section]
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let category = categoryKeys[section]
        return servicesByCategory[category]?.count ?? 0
    }
    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "ServiceCell", for: indexPath)

        let category = categoryKeys[indexPath.section]
        let services = servicesByCategory[category] ?? []

        let serviceName = services[indexPath.row]

        cell.textLabel?.text = serviceName

        // ✅ SHOW selection
        if selectedServiceTypes.contains(serviceName) {
            cell.accessoryType = .checkmark
        } else {
            cell.accessoryType = .none
        }

        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

        guard isEditingProfile else {
               tableView.deselectRow(at: indexPath, animated: true)
               return
           }
        let category = categoryKeys[indexPath.section]
        let service = servicesByCategory[category]?[indexPath.row] ?? ""

        if selectedServiceTypes.contains(service) {
            selectedServiceTypes.removeAll { $0 == service }
        } else {
            selectedServiceTypes.append(service)
        }
        print("Selected services: \(selectedServiceTypes)")
        
        tableView.reloadRows(at: [indexPath], with: .automatic)

        
    }
}
