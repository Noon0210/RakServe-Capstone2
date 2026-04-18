//
//  selectProviderTableViewCell.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 12/04/2026.
//

import UIKit

class selectProviderTableViewCell: UITableViewCell {

    @IBOutlet weak var customCell: UIView!
    @IBOutlet weak var serviceLabel: UILabel!
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var locationLabel: UILabel!
    var onBookTapped: (() -> Void)?
    
    @IBAction func bookNowTapped(_ sender: Any) {
        onBookTapped?()
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        // Card design
        customCell.layer.cornerRadius = 12
        customCell.layer.masksToBounds = false
        customCell.backgroundColor = .white

        // Shadow (this creates the "card" look)
        customCell.layer.shadowColor = UIColor.black.cgColor
        customCell.layer.shadowOpacity = 0.1
        customCell.layer.shadowOffset = CGSize(width: 0, height: 3)
        customCell.layer.shadowRadius = 6
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
