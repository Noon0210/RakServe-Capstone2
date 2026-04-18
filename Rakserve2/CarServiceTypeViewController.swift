//
//  CarServiceTypeViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 28/02/2026.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore

class CarServiceTypeViewController: UIViewController {

    var selectedType: String?

    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    
    @IBAction func carWashTapped(_ sender: Any) {
        selectedType = "Car Wash"
        performSegue(withIdentifier: "toSelectProvider", sender: self)
    }
    
    @IBAction func tireChangeTapped(_ sender: Any) {
        selectedType = "Tire Change"
        performSegue(withIdentifier: "toSelectProvider", sender: self)
    }
    
    @IBAction func oilChangeTapped(_ sender: Any) {
        selectedType = "Oil Change"
        performSegue(withIdentifier: "toSelectProvider", sender: self)
    }
    
    @IBAction func batteryTapped(_ sender: Any) {
        selectedType = "Battery Replacement"
        performSegue(withIdentifier: "toSelectProvider", sender: self)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "toSelectProvider" {

            let destination = segue.destination as! selectServiceProviderViewController

            destination.selectedType = selectedType
            destination.selectedCategory = "Car Wash"  

        }
    }
   

}
