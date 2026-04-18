//
//  ServiceProviderDetailsViewController.swift
//  Rakserve2
//
//  Created by Nouf Saeed Saleh Alhamdi Alyammahi on 18/02/2026.
//

import UIKit
import FirebaseFirestore
import FirebaseFirestoreCombineSwift
import FirebaseAuth

class ServiceProviderDetailsViewController: UIViewController {
    
    // MARK: - OUTLETS
    @IBOutlet var nameLabel: UILabel!
    
    @IBOutlet var categoryLabel: UILabel!
    
    @IBOutlet var phoneLabel: UILabel!
    
    @IBOutlet var locationLabel: UILabel!
    // MARK: - VARIABLES
    let collection = Firestore.firestore().collection("service_providers")
    var service : service_providers?
    var serviceName: String?
    // MARK: - VIEWDIDLOAD
    override func viewDidLoad() {
        super.viewDidLoad()
        if let ser = service {
            nameLabel.text = ser.name
            categoryLabel.text = ser.serviceCategory.joined(separator: ", ")
            phoneLabel.text = ser.phone
            locationLabel.text = ser.location
        }
    }
    // MARK: - BOOK NOW BTN ACTION
    @IBAction func bookNow1Tapped(_ sender: Any) {
        if Auth.auth().currentUser != nil {
                // User is logged in → go to booking page
                performSegue(withIdentifier: "bookNow3", sender: self)
                
            } else {
                // Not logged in → open login screen manually
                       let storyboard = UIStoryboard(name: "Main", bundle: nil)
                       let loginVC = storyboard.instantiateViewController(withIdentifier: "LoginViewController")
                       
                       present(loginVC, animated: true, completion: nil)
            }
    }
    // MARK: - PREPARE FUNC GO TO BOOKING SCREEN
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "bookNow3" {
            let destination = segue.destination as! BookingViewController
            
            destination.selectedProviderId = service?.id   // ❗ THIS is the missing link
        }
    }
}
