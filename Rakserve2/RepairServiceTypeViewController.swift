//
//  RepairServiceTypeViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 01/03/2026.
//

import UIKit

class RepairServiceTypeViewController: UIViewController {

    var selectedType: String?

    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    @IBAction func electricianTapped(_ sender: Any) {
        selectedType = "Electrician"
        performSegue(withIdentifier: "toSelectProvider3", sender: self)
    }
    
    @IBAction func applianceRepairTapped(_ sender: Any) {
        selectedType = "Appliance Repair"
        performSegue(withIdentifier: "toSelectProvider3", sender: self)
    }
    
    @IBAction func plumbingTapped(_ sender: Any) {
        selectedType = "Plumbing"
        performSegue(withIdentifier: "toSelectProvider3", sender: self)
    }
    
    
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "toSelectProvider3" {

            let destination = segue.destination as! selectServiceProviderViewController

            destination.selectedType = selectedType
            destination.selectedCategory = "Electrician"   // ✅ ADD THIS

        }
    }
}
