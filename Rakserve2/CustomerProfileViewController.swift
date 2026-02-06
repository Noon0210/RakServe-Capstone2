//
//  CustomerProfileViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 05/02/2026.
//

import UIKit

class CustomerProfileViewController: UIViewController {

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
        // Do any additional setup after loading the view.
    }
    

    @IBOutlet weak var header: UIStackView!
    @IBOutlet weak var PStack: UIStackView!
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
