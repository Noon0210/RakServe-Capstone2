//
//  service_providers.swift
//  Rakserve2
//
//  Created by Nouf Saeed Saleh Alhamdi Alyammahi on 18/02/2026.
//
import Foundation


struct service_providers: Codable ,CustomStringConvertible {
        var description: String {
            return """
            Name: \(name)
            Email: \(email)
            Phone: \(phone)
            Location: \(location)
            Categories: \(serviceCategory.joined(separator: ", "))
            Service Type: \(serviceType)
            Rating: \(rating ?? 0)
            Experience: \(experienceYears) years
            Status: \(status)
            """
        }
        var id: String?
        var name: String
        var email: String
        var phone: String
        var location: String
        var serviceCategory: [String]
        var serviceType: [String]
        var rating: Int?
        var experienceYears: Int
        var profileCompleted: Bool
        var role: String
        var status: String

    
    
}


