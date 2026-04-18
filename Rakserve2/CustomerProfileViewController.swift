//
//  CustomerProfileViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 05/02/2026.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore


class CustomerProfileViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    // MARK: - VARIABLES
    private var isEditingProfile = false
    // MARK: - OUTLIERS
    @IBOutlet weak var nameLabel: UILabel!
    
    @IBOutlet weak var roleLabel: UILabel!
    
    @IBOutlet weak var emailTextField: UITextField!
    
    @IBOutlet weak var takePhotoBtn: UIButton!
    
    @IBOutlet weak var CustomerNameLbl: UILabel!
    
    @IBOutlet weak var userRole: UILabel!
    
    @IBOutlet weak var profileImageView: UIImageView!

     @IBOutlet weak var fullNameTxt: UITextField!
    
     @IBOutlet weak var emailTxt: UITextField!
    
     @IBOutlet weak var phoneTxt: UITextField!
    
     @IBOutlet weak var locationTxt: UITextField!

     @IBOutlet weak var editProfileBtn: UIButton!
    
     @IBOutlet weak var cancelBtn: UIButton!

    @IBOutlet weak var header: UIStackView!
    
    @IBOutlet weak var PStack: UIStackView!
    
    // MARK: - viewdidload
    override func viewDidLoad() {
        super.viewDidLoad()

        header.layer.cornerRadius = 14
        header.layer.maskedCorners = [
            .layerMinXMinYCorner, // top-left
            .layerMaxXMinYCorner  // top-right
        ]
        header.layer.masksToBounds = true
        
        
        PStack.layer.cornerRadius = 8
        PStack.clipsToBounds = true
        
        setupUI()
        setEditingEnabled(false)
        cancelBtn.isHidden = true
        takePhotoBtn.isHidden = true
        
        setupProfileImage()
        //checkIfUserLoggedIn()
        //fetchUserData()
        //getUserEmail()
        
        /*if Auth.auth().currentUser == nil {

                clearProfileData()

            } else {

                fetchUserData()

            }*/
        guard let uid = Auth.auth().currentUser?.uid else {
                   clearProfileData()
                   return
               }

               checkUserRoleAndLoad(uid: uid)


        
    }
    // MARK: - ROLE CHECK for security side
        private func checkUserRoleAndLoad(uid: String) {

            Firestore.firestore().collection("users").document(uid).getDocument { snap, error in

                if let data = snap?.data() {

                    let role = data["role"] as? String ?? ""

                    if role != "customer" {
                        print("❌ Wrong VC: Not a customer")
                        self.clearProfileData()
                        return
                    }
                    print("✅ Customer confirmed")
                    self.fetchUserData()
                    self.getUserEmail()
                }
            }
        }
   
    // MARK: - logout Action

    @IBAction func logoutBtn(_ sender: UIButton) {
        
        if let user = Auth.auth().currentUser {
            do {
                
                try Auth.auth().signOut()
                
                print("✅ Logged out")
                
                // ✅ Clear profile data
                clearProfileData()
                
                // ✅ Show alert
                let alert = UIAlertController(
                    title: "Logged Out",
                    message: "Please login again to request a service.",
                    preferredStyle: .alert
                )
                
                alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                    self.tabBarController?.selectedIndex = 0
                    
                })
                
                present(alert, animated: true)
                
            } catch {
                print("Logout error:", error.localizedDescription)
                // Show an alert for logout failure
                let errorAlert = UIAlertController(
                    title: "Error",
                    message: "Failed to log out. Please try again.",
                    preferredStyle: .alert
                )
                errorAlert.addAction(UIAlertAction(title: "OK", style: .default))
                present(errorAlert, animated: true)
            }
        }else {
            // ❌ User is not logged in
            let alert = UIAlertController(
                title: "Not Logged In",
                message: "You are not logged in to log out.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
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

        // Remove profile image
        profileImageView.image = nil
        
        // ✅ Remove initials label
        profileImageView.subviews.forEach { $0.removeFromSuperview() }

    }
    // MARK: - setupUI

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

        // MARK: - Read-only / Editable
        private func setEditingEnabled(_ enabled: Bool) {
            let editableFields = [fullNameTxt, phoneTxt, locationTxt]

            editableFields.forEach {
                $0?.isUserInteractionEnabled = enabled
            }

            // Email stays read-only
            emailTxt.isUserInteractionEnabled = false
            emailTxt.backgroundColor = .systemGray4
}

        // MARK: -  edit profile Actions
    @IBAction func editProfileTapped(_ sender: UIButton) {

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
        }// ✅ User is logged in → allow edit
            if isEditingProfile {
                
                saveUserData()
                
                setEditingEnabled(false)
                sender.setTitle("Edit Profile", for: .normal)
                cancelBtn.isHidden = true
                takePhotoBtn.isHidden = true
                view.endEditing(true)
                
            } else {
                
                setEditingEnabled(true)
                sender.setTitle("Save", for: .normal)
                cancelBtn.isHidden = false
                takePhotoBtn.isHidden = false
                fullNameTxt.becomeFirstResponder()
            }
            
            isEditingProfile.toggle()
        }
    
    // MARK: - cancel Action
        @IBAction func cancelTapped(_ sender: UIButton) {
            isEditingProfile = false
            setEditingEnabled(false)

            editProfileBtn.setTitle("Edit Profile", for: .normal)
            cancelBtn.isHidden = true
            takePhotoBtn.isHidden = true
            view.endEditing(true)
        }
    
    // MARK: - camera action
    @IBAction func takePhotoTapped(_ sender: UIButton) {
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
    // MARK: - image func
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

        db.collection("customers").document(uid).getDocument { snapshot, error in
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

                // Update labels
                self.nameLabel.text = name
                self.roleLabel.text = role

                // Update text fields
                self.fullNameTxt.text = name
                self.phoneTxt.text = phone
                self.locationTxt.text = location

                // show initials if user doesnt upload image
                self.showInitials(name: name)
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
        func setupProfileImage() {
            profileImageView.backgroundColor = .darkGray
        }
    // MARK: - profile intials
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

        let db = Firestore.firestore()

        db.collection("customers").document(uid).setData([

            "name": name,
            "phone": phone,
            "location": location,
            "email": email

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
            print("✅ Customer logged")

            fetchUserData()

            getUserEmail()
        }
    }
}

