//
//  AppExperienceViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 16/02/2026.
//

import UIKit
import FirebaseFirestore
import FirebaseFirestoreCombineSwift
import FirebaseAuth

class AppExperienceFeedbackViewController: UIViewController {
    //MARK: - OUTLIERS
        @IBOutlet weak var commentTextView: UITextView!
        @IBOutlet weak var star1: UIButton!
        @IBOutlet weak var star2: UIButton!
        @IBOutlet weak var star3: UIButton!
        @IBOutlet weak var star4: UIButton!
        @IBOutlet weak var star5: UIButton!

    // MARK: -VARIABLES
    var selectedRating = 0
    let collection = Firestore.firestore().collection("Feedback")
    private var stars: [UIButton] = []
    //MARK: - VIEWDIDLOAD
    override func viewDidLoad() {
        super.viewDidLoad()
            setupStars()
        }
    // MARK: -SETUP STARS

    func setupStars() {

        stars = [star1, star2, star3, star4, star5]

        for (index, star) in stars.enumerated() {

            star.tag = index + 1
            star.addTarget(self, action: #selector(starTapped(_:)), for: .touchUpInside)
            star.layer.cornerRadius = 5
            star.layer.borderWidth = 1
            star.layer.borderColor = UIColor.gray.cgColor
        }
    }

    // MARK: -STAR TAPPED

    @objc func starTapped(_ sender: UIButton) {
        if selectedRating == sender.tag {
            // ✅ unselect all stars
            selectedRating = 0

        } else {
            // ✅ select stars
            selectedRating = sender.tag
        }
        updateStars()
    }
    // MARK: -UPDATE STARS UI

    func updateStars() {

        for star in stars {

            if star.tag <= selectedRating {
                star.setImage(UIImage(systemName: "star.fill"), for: .normal)
                star.tintColor = .systemYellow
            } else {
                star.setImage(UIImage(systemName: "star"), for: .normal)
                star.tintColor = .gray
            }
        }
    }

    // MARK: -SUBMIT BUTTON

    @IBAction func submitTapped(_ sender: UIButton) {

        saveFeedback()
    }

    // MARK: -SAVE TO FIREBASE

    func saveFeedback() {

        guard selectedRating > 0 else {

            let alert = UIAlertController(
                   title: "Rating Required",
                   message: "Please select a star rating before submitting.",
                   preferredStyle: .alert
               )

               alert.addAction(UIAlertAction(title: "OK", style: .default))

               present(alert, animated: true)
            return
        }

        // 2️⃣ Make sure user is logged in
            guard let userId = Auth.auth().currentUser?.uid else {
                let alert = UIAlertController(
                    title: "Not Logged In",
                    message: "You must be logged in to submit feedback.",
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                present(alert, animated: true)
                return
            }

        let comment = commentTextView.text ?? ""

        let data: [String: Any] = [
            "userId": userId,
            "type": "App Experience Feedback",
            "rating": selectedRating,
            "comment": comment,
            "date": Timestamp(date: Date())
        ]

        collection.addDocument(data: data) { error in
            if let error = error {
                print("❌ Firebase Error:", error.localizedDescription)
            }
            else {
                print("✅ Feedback successfully added")
                self.showAlert()
            }
        }
    }
    // MARK: -SUCCESS ALERT
    func showAlert() {

        let alert = UIAlertController(

            title: "Success 🎉",
            message: "Feedback added successfully",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            self.resetForm()
        })
        present(alert, animated: true)
    }
    // MARK: -RESET FORM

    func resetForm() {

        commentTextView.text = ""
        selectedRating = 0
        updateStars()
    }
}
