//
//  ViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 02/02/2026.
//

import UIKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        /*cardview.layer.cornerRadius = 8
        cardview.clipsToBounds = true*/
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        cardview.layer.cornerRadius = 14
        cardview.layer.maskedCorners = [
            .layerMinXMinYCorner, // top-left
            .layerMaxXMinYCorner  // top-right
        ]
        cardview.layer.masksToBounds = true
    }

    @IBOutlet weak var cardview: UIStackView!
    
}

