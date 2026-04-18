//
//  ActiveRequestTableViewCell.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 01/03/2026.
//

import UIKit

class ActiveRequestTableViewCell: UITableViewCell {

    @IBOutlet weak var categoryLabel: UILabel!
     @IBOutlet weak var serviceTypeLabel: UILabel!
     @IBOutlet weak var locationLabel: UILabel!
     
     @IBOutlet weak var dateLabel: UILabel!
     @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var customCell: UIView!
    @IBOutlet weak var statusButton: UIButton!
    
    var buttonTapped: (() -> Void)? // Closure to notify VC
    
    @IBAction func statusButtonPressed(_ sender: UIButton) {
        buttonTapped?()
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        //cell style
        customCell.layer.cornerRadius = 12
        customCell.layer.masksToBounds = false

        customCell.layer.shadowColor = UIColor.black.cgColor
        customCell.layer.shadowOpacity = 0.1
        customCell.layer.shadowOffset = CGSize(width: 0, height: 3)
        customCell.layer.shadowRadius = 6
        customCell.backgroundColor = .white
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }

}
