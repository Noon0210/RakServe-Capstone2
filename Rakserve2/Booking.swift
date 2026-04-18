//
//  Request.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 19/02/2026.
//

import Foundation
import FirebaseFirestore

struct Booking {
        var id: String
        var userId: String
        var providerId: String
        var category: String
        var serviceType: String
        var description: String?
        var date: Date
        var time: String
        var address: String?
        var notes: String?
        var status: String
        var price: Double

        
        init?(document: DocumentSnapshot) {
            let data = document.data()
            guard let userId = data?["userId"] as? String,
                  let providerId = data?["providerId"] as? String,
                  let category = data?["category"] as? String,
                  let serviceType = data?["serviceType"] as? String,
                  let date = data?["date"] as? Timestamp,
                  let time = data?["time"] as? String,
                  let status = data?["status"] as? String
            else { return nil }
            let price = data?["price"] as? Double ?? 0
            
            self.id = document.documentID
            self.userId = userId
            self.providerId = providerId
            self.category = category
            self.serviceType = serviceType
            // ✅ Optional values
            self.description = data?["description"] as? String
            self.address = data?["address"] as? String
            self.notes = data?["notes"] as? String

            self.date = date.dateValue()
            self.time = time
            self.status = status
            self.price = price

        }
}

