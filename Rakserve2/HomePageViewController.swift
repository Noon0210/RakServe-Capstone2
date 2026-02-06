//
//  HomePageViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 05/02/2026.
//

import UIKit

class HomePageViewController: UIViewController {

    @IBOutlet weak var header: UIStackView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        header.layer.cornerRadius = 14
        header.layer.maskedCorners = [
            .layerMinXMinYCorner, // top-left
            .layerMaxXMinYCorner  // top-right
        ]
        header.layer.masksToBounds = true
    }
    
    
    @IBAction func RequestService(_ sender: UIButton) {
        tabBarController?.selectedIndex = 1
    }
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
