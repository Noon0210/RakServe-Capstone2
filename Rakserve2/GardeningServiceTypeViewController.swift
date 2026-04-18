//
//  GardeningServiceTypeViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 01/03/2026.
//

import UIKit

class GardeningServiceTypeViewController: UIViewController {
    
    var selectedType: String?

    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    @IBAction func gardenCleanupTapped(_ sender: Any) {
        selectedType = "Garden Cleanup"
        performSegue(withIdentifier: "toSelectProvider4", sender: self)
    }
    
    @IBAction func irrigationSystemTapped(_ sender: Any) {
        selectedType = "Irrigation System"
        performSegue(withIdentifier: "toSelectProvider4", sender: self)
    }
    
    @IBAction func landscapingTapped(_ sender: Any) {
        selectedType = "Landscaping"
        performSegue(withIdentifier: "toSelectProvider4", sender: self)
    }
    
    // MARK: - PREPARE FUNC 
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "toSelectProvider4" {

            let destination = segue.destination as! selectServiceProviderViewController
            

            destination.selectedType = selectedType
            destination.selectedCategory = "Garden Cleanup"   // ✅ ADD THIS

        }
    }
}
