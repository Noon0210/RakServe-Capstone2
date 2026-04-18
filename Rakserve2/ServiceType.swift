//
//  ServiceType.swift
//  Rakserve2
//
//  Created by Nouf Saeed Saleh Alhamdi Alyammahi on 25/02/2026.
//

import Foundation

struct ServiceType: Codable, CustomStringConvertible {
    var description: String{
        return "  \(serviceType)"
    }
    var serviceType: String
    var providerId: String?   
    var price: Double


}
