//
//  GardeningServicesType.swift
//  Rakserve2
//
//  Created by Nouf Saeed Saleh Alhamdi Alyammahi on 20/02/2026.
//

import Foundation

struct GardeningServicesType: Codable, CustomStringConvertible {
    var description: String{
        return "  \(serviceType)"
    }
    
    
    var serviceType: String
    
}
