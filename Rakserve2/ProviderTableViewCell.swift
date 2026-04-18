//
//  ProviderTableViewCell.swift
//  Rakserve2
//
//  Created by Nouf Saeed Saleh Alhamdi Alyammahi on 20/02/2026.
//

import UIKit

class ProviderTableViewCell: UITableViewCell {
    
    @IBOutlet weak var providerImage: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var locationLabel: UILabel!
    @IBOutlet weak var bookButton: UIButton!
    

    override func awakeFromNib() {
        super.awakeFromNib()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }

}
