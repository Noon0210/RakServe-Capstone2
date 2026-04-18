//
//  TopProviderTableViewCell.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 14/04/2026.
//

import UIKit

class TopProviderTableViewCell: UITableViewCell {
    

    @IBOutlet weak var containerView: UIView!
    
    
    @IBOutlet weak var providerImage: UIImageView!
    
    @IBOutlet weak var ratingLabel: UILabel!
    
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var categoryLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupDesign()
    }

    func setupDesign() {

        //Adaptive background (Light + Dark Mode)
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        containerView.backgroundColor = UIColor { traitCollection in
            return traitCollection.userInterfaceStyle == .dark
                ? UIColor.systemGray5
                : UIColor.systemGray6
        }

        containerView.layer.cornerRadius = 18
        containerView.layer.masksToBounds = false

        //Adaptive shadow (slightly softer in dark mode)
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.08
        containerView.layer.shadowOffset = CGSize(width: 0, height: 5)
        containerView.layer.shadowRadius = 10

        //Image
        providerImage.layer.cornerRadius = providerImage.frame.height / 2
        providerImage.clipsToBounds = true
        providerImage.contentMode = .scaleAspectFill

        //Name (adaptive black/white)
        nameLabel.textColor = UIColor.label
        nameLabel.font = UIFont.boldSystemFont(ofSize: 16)

        //Description (adaptive grey)
        descriptionLabel.textColor = UIColor.secondaryLabel
        descriptionLabel.font = UIFont.systemFont(ofSize: 13)
        descriptionLabel.numberOfLines = 2

        //Rating (yellow always visible)
        ratingLabel.textColor = UIColor.systemYellow
        ratingLabel.font = UIFont.boldSystemFont(ofSize: 14)

        //Category pill (adaptive blue)
        categoryLabel.textColor = UIColor.systemBlue
        categoryLabel.font = UIFont.systemFont(ofSize: 12, weight: .semibold)

        categoryLabel.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.12)
        categoryLabel.layer.cornerRadius = 10
        categoryLabel.clipsToBounds = true
        categoryLabel.textAlignment = .center
    }
    //Tap animation
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)

        UIView.animate(withDuration: 0.2) {
            self.containerView.transform = highlighted ?
                CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
        }
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
