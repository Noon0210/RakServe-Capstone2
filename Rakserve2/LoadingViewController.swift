//
//  LoadingViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 10/04/2026.
//

import UIKit

class LoadingViewController: UIViewController {

    @IBOutlet weak var spinner: UIActivityIndicatorView!

    override func viewDidLoad() {
        super.viewDidLoad()

        spinner.startAnimating()
    }
}
