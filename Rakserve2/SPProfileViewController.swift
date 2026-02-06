//
//  SPProfileViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 06/02/2026.
//

import UIKit

class SPProfileViewController: UIViewController {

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
        
        /*PStack.layer.cornerRadius = 14
        PStack.layer.maskedCorners = [
            .layerMinXMinYCorner, // top-left
            .layerMaxXMinYCorner  // top-right
        ]
        PStack.layer.masksToBounds = true*/
        PStack.layer.cornerRadius = 8
        PStack.clipsToBounds = true
        
        SPStack.layer.cornerRadius = 8
        SPStack.clipsToBounds = true
    }
    
    @IBOutlet weak var header: UIStackView!
    
    @IBOutlet weak var PStack: UIStackView!
    @IBOutlet weak var SPStack: UIStackView!
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
