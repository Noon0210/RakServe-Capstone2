//
//  RegisterViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 09/02/2026.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore


class RegisterViewController: UIViewController {
    // MARK: - OUTLETS
    @IBOutlet weak var passwordtxt: UITextField!
    @IBOutlet weak var nametxt: UITextField!
    @IBOutlet weak var emailtxt: UITextField!
    @IBOutlet weak var segmentControl: UISegmentedControl!
    // MARK: - VARIABLES
    let db = Firestore.firestore()
    // MARK: - VIEWDIDLOAD
    override func viewDidLoad() {
        super.viewDidLoad()
        segmentControl.selectedSegmentIndex = 0
        passwordtxt.isSecureTextEntry = true
    }
    // MARK: - REGISTER BTN ACTION
    @IBAction func register(_ sender: UIButton) {
        guard let name = nametxt.text, !name.isEmpty,
                  let email = emailtxt.text, !email.isEmpty,
                  let password = passwordtxt.text, !password.isEmpty else {
                showAlert("Please fill all fields")
                return
            }

            let role = segmentControl.selectedSegmentIndex == 0 ? "customer" : "provider"

            Auth.auth().createUser(withEmail: email, password: password) { result, error in

                if let error = error {
                    self.showAlert(error.localizedDescription)
                    return
                }

                guard let user = result?.user else { return }

                user.sendEmailVerification { error in

                    if let error = error {
                        print("❌ Verification Error:", error.localizedDescription)
                        self.showAlert(error.localizedDescription)
                        return
                    }

                    print("✅ Verification Email Sent Successfully")

                    let uid = user.uid

                    // SAVE USER TO FIRESTORE
                    self.db.collection("users").document(uid).setData([
                        "name": name,
                        "email": email,
                        "role": role,
                        "createdAt": Timestamp()
                    ])

                    let collectionName = role == "customer" ? "customers" : "serviceProviders"

                    self.db.collection(collectionName).document(uid).setData([
                        "name": name,
                        "email": email,
                        "role": role
                    ])

                    let alert = UIAlertController(
                        title: "Verify Email",
                        message: "We sent a verification email to \(email). Please verify before login.",
                        preferredStyle: .alert
                    )

                    alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                        try? Auth.auth().signOut()
                        self.dismiss(animated: true)
                    })

                    self.present(alert, animated: true)
                }
            }
    }
    // MARK: - ALERT FUNC
    func showAlert(_ message: String) {
        let alert = UIAlertController(title: "Register", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
