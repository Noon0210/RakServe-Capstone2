//
//  NewRequestTableViewCell.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 11/04/2026.
//

import UIKit

class NewRequestTableViewCell: UITableViewCell {
    // MARK: - OUTLETS
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var serviceTypeLabel: UILabel!
    @IBOutlet weak var locationLabel: UILabel!
    @IBOutlet weak var declineButton: UIButton!
    @IBOutlet weak var acceptButton: UIButton!
    @IBOutlet weak var customCell: UIView!

    override func awakeFromNib() {
        super.awakeFromNib()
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
