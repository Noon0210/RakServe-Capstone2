//
//  chatTableViewCell.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 10/02/2026.
//

import UIKit

class ChatTableViewCell: UITableViewCell {

    @IBOutlet weak var bubbleView: UIView!
    @IBOutlet weak var messageLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        bubbleView.layer.cornerRadius = 15
        bubbleView.layer.masksToBounds = true
        messageLabel.numberOfLines = 0
      
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
