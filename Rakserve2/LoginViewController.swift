//
//  LoginViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 07/02/2026.
//

import UIKit
import FirebaseAuth
import GoogleSignIn
import FirebaseCore
import FirebaseFirestore


class LoginViewController: UIViewController {
    
//MARK: -outliers
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var loginBtn: UIButton!
    @IBOutlet weak var roleSegmentedControl: UISegmentedControl!
    
    let db = Firestore.firestore()
    
    var selectedRole: String = "customer"
    
    
    //MARK: -viewDidload

    override func viewDidLoad() {
        super.viewDidLoad()
        
        passwordTextField.isSecureTextEntry = true
        roleSegmentedControl.selectedSegmentIndex = 0
        selectedRole = "customer"
        
        // Auto-login using Firestore role
        if Auth.auth().currentUser != nil {
            fetchUserRoleAndNavigate()
        }
        
    }
    //MARK: -login BTN Action

    @IBAction func loginBtn(_ sender: UIButton) {
       guard let email = emailTextField.text, !email.isEmpty,
              let password = passwordTextField.text, !password.isEmpty else {
            showAlert("Please enter email and password")
            return
        }
        
        // Firebase Auth login
        Auth.auth().signIn(withEmail: email, password: password) { _, error in
            if let error = error {
                self.showAlert(error.localizedDescription)
                return
            }
                self.fetchUserRoleAndNavigate()
        }
        //for verifing the email
       /* guard let email = emailTextField.text,
                  let password = passwordTextField.text else { return }

            Auth.auth().signIn(withEmail: email, password: password) { result, error in

                if let error = error {
                    self.showAlert(error.localizedDescription)
                    return
                }

                guard let user = result?.user else { return }

                user.reload { error in

                    if !user.isEmailVerified {

                        try? Auth.auth().signOut()

                        self.showAlert("Please verify your email first.")
                        return
                    }

                    self.fetchUserRoleAndNavigate()
                }
            }*/
          
    }
    
    //MARK: -google Sign in

    @IBAction func googleSignIn(_ sender: Any) {
        
        guard let clientID = FirebaseApp.app()?.options.clientID else { return }
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        
        GIDSignIn.sharedInstance.signIn(withPresenting: self) { result, error in
            if let error = error {
                print(error.localizedDescription)
                return
            }
            
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString else { return }
            
            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: user.accessToken.tokenString
            )
            
            Auth.auth().signIn(with: credential) { authResult, error in
                if let error = error {
                    print(error.localizedDescription)
                    return
                }
                
                guard let uid = authResult?.user.uid else { return }
                
                let role = self.selectedRole
        
                if role == "customer" {
                                   
                                   self.db.collection("customers").document(uid).setData([
                                       "email": authResult?.user.email ?? "",
                                       "role": role,
                                       "createdAt": Timestamp()
                                   ], merge: true)
                                   
                               } else {
                                   
                                   self.db.collection("serviceProviders").document(uid).setData([
                                       "email": authResult?.user.email ?? "",
                                       "role":role,
                                       "profileCompleted": false,
                                       "status": "pending",
                                       "createdAt": Timestamp()
                                   ], merge: true)
                               }
                
                self.navigateToRole(role: role)
            }
        }
    }
    

    // MARK: - Auto-login using Firestore role
   func fetchUserRoleAndNavigate() {
       guard let uid = Auth.auth().currentUser?.uid else { return }

       let storyboard = UIStoryboard(name: "Main", bundle: nil)

       // STEP 1: Get user role
       db.collection("users").document(uid).getDocument { snapshot, error in
           
           if let error = error {
               print("Error:", error.localizedDescription)
               return
           }

           guard let data = snapshot?.data(),
                 let role = data["role"] as? String else {
               print("User not found or missing role")
               return
           }

           // 🔴 Optional: check selectedRole mismatch early
           if self.selectedRole != role {
               self.showAlert("This account is registered as \(role)")
               return
           }

           // =========================
           // 🔹 CUSTOMER FLOW
           // =========================
           if role == "customer" {
               
               let customerTab = storyboard.instantiateViewController(withIdentifier: "CustomerTabBar") as! UITabBarController
               customerTab.modalPresentationStyle = .fullScreen
               self.present(customerTab, animated: true)
               return
           }

           // =========================
           // 🔹 PROVIDER FLOW
           // =========================
           else if role == "provider" {
               
               self.db.collection("serviceProviders").document(uid).getDocument { snapshot, error in
                   
                   if let error = error {
                       print("Provider error:", error.localizedDescription)
                       return
                   }

                   guard let data = snapshot?.data() else {
                       print("Service provider not found")
                       return
                   }

                   let profileCompleted = data["profileCompleted"] as? Bool ?? false
                   let status = data["status"] as? String ?? "pending"

                   if profileCompleted == false {
                       
                       let formVC = storyboard.instantiateViewController(withIdentifier: "ServiceproviderFormViewController") as! ServiceproviderFormViewController
                       formVC.modalPresentationStyle = .fullScreen
                       self.present(formVC, animated: true)
                       return
                   }

                   if status == "pending" {
                       
                       let alert = UIAlertController(
                           title: "Pending Approval",
                           message: "Your account is waiting for admin approval.",
                           preferredStyle: .alert
                       )
                       alert.addAction(UIAlertAction(title: "OK", style: .default))
                       self.present(alert, animated: true)
                       return
                   }

                   let providerTab = storyboard.instantiateViewController(withIdentifier: "ProviderTabBar") as! UITabBarController
                   providerTab.modalPresentationStyle = .fullScreen
                   self.present(providerTab, animated: true)
               }
           }
       }
    }
    
    // MARK: - Navigate by role
    func navigateToRole(role: String) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        
        if role == "customer" {
            let customerTab = storyboard.instantiateViewController(withIdentifier: "CustomerTabBar") as! UITabBarController
            customerTab.modalPresentationStyle = .fullScreen
            present(customerTab, animated: true)
        } else {
            let providerTab = storyboard.instantiateViewController(withIdentifier: "ProviderTabBar") as! UITabBarController
            providerTab.modalPresentationStyle = .fullScreen
            present(providerTab, animated: true)
        }
    }
    
    // MARK: - Helper Alert
    func showAlert(_ message: String) {
        let alert = UIAlertController(title: "Login", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    //MARK: -segment action

    @IBAction func segmentAction(_ sender: UISegmentedControl) {
        _ = UIStoryboard(name: "Main", bundle: nil)
        
        selectedRole = sender.selectedSegmentIndex == 0 ? "customer" : "provider"
     }
}
