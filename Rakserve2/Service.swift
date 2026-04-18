//
//  Service.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 19/02/2026.
//

import Foundation
import FirebaseFirestore

struct Service {
    
    let id: String
    let title: String
    let status: String
    let userId: String
    let providerId: String?
    let providerName: String?
    let createdAt: Timestamp?
    
    
    init?(document: QueryDocumentSnapshot) {
        let data = document.data()
        
        guard let title = data["serviceType"] as? String,   // <- FIXED
              let status = data["status"] as? String,
              let userId = data["userId"] as? String else {
            print("❌ Failed to parse Service from document:", document.data())
            return nil
        }
        
        self.id = document.documentID
        self.title = title
        self.status = status
        self.userId = userId
        self.providerId = data["providerId"] as? String
        self.providerName = data["providerName"] as? String
        self.createdAt = data["createdAt"] as? Timestamp
    }
}
