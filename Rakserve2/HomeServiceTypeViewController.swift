//
//  HomeServiceTypeViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 01/03/2026.
//

import UIKit

class HomeServiceTypeViewController: UIViewController {

    var selectedType: String?

    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    @IBAction func homeCleaningTapped(_ sender: Any) {
        selectedType = "Home Cleaning"
        performSegue(withIdentifier: "toSelectProvider2", sender: self)
    }
    
    @IBAction func laundryTapped(_ sender: Any) {
        selectedType = "Laundry"
        performSegue(withIdentifier: "toSelectProvider2", sender: self)
    }
    
    @IBAction func pestControlTapped(_ sender: Any) {
        selectedType = "Pest Control"
        performSegue(withIdentifier: "toSelectProvider2", sender: self)
    }
    
    @IBAction func furnitureMovingTapped(_ sender: Any) {
        selectedType = "Furniture Moving"
        performSegue(withIdentifier: "toSelectProvider2", sender: self)
    }
    
    // MARK: - PREPARE FUNC
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "toSelectProvider2" {

            let destination = segue.destination as! selectServiceProviderViewController

            destination.selectedType = selectedType
            destination.selectedCategory = "Home Cleaning"   // ✅ ADD THIS

        }
    }
    

    

}
