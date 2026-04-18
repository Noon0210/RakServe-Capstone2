//
//  testViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 10/02/2026.
//

import UIKit

class testViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
    }
  
    @IBAction func openAIButtonTapped(_ sender: UIButton) {
           let storyboard = UIStoryboard(name: "Main", bundle: nil)
           if let aiVC = storyboard.instantiateViewController(withIdentifier: "AITestViewController") as? AITestViewController {
               aiVC.modalPresentationStyle = .pageSheet // or .formSheet
               present(aiVC, animated: true)
           }
       }
}
