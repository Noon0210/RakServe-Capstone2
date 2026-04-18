//
//  Customer.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 02/03/2026.
//

import Foundation
import FirebaseFirestore

struct Customer {
    var id: String
    var name: String
    var phone: String
    var email: String?
    var location: String?
    
    init?(document: DocumentSnapshot) {
        guard let data = document.data(),
              let name = data["name"] as? String,
              let phone = data["phone"] as? String else {
            return nil
        }
        
        self.id = document.documentID
        self.name = name
        self.phone = phone
        self.email = data["email"] as? String
        self.location = data["location"] as? String
    }
}
