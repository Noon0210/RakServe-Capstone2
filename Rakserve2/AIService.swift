//
//  AIService.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 10/02/2026.
//

import Foundation

class AIService {
    static let shared = AIService()
    private let apiKey = "AIzaSyDCvxHFY3AoWRXl9gQWySo4PlB6rzM54EU"
    private init() {}

    private let endpoint = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent"
    
    private var chatHistory: [[String: Any]] = []

    func sendMessage(_ message: String,
                         completion: @escaping (Result<String, Error>) -> Void) {
            
            guard let url = URL(string: endpoint) else {
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "InvalidURL", code: -1)))
                }
                return
            }
            
            // MARK: - Smart System Prompt
            let systemPrompt = """
            You are a smart assistant for the RAKServe app in Ras Al Khaimah, UAE.

            Available Services:
            - Car Services: Battery Replacement, Tire Change, Oil Change, Car Wash
            - Repair Services: Plumbing, Electrician, Appliance Repair
            - Home Services: Home Cleaning, Pest Control, Laundry, Furniture moving
            - Gardening: Landscaping, Irrigation System, Garden Cleanup

            User Query: "\(message)"

            Protocol:
            1. First check if it is a simple DIY fix.
            2. If YES → suggest safe DIY solution.
            3. If NO → recommend exact service category from list.
            4. Keep response under 3 sentences.
            """
        
        
        
        // ✅ Add user message to memory
        chatHistory.append([
            "role": "user",
            "parts": [
                ["text": message]
            ]
        ])


        // ✅ Combine system prompt + memory

        var contents: [[String: Any]] = [

            [
                "role": "user",
                "parts": [
                    ["text": systemPrompt]
                ]
            ]

        ]

        contents.append(contentsOf: chatHistory)



        let body: [String: Any] = [

            "contents": contents

        ]
            
            guard let jsonData = try? JSONSerialization.data(withJSONObject: body) else {
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "EncodingError", code: -2)))
                }
                return
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.httpBody = jsonData
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
            
            let task = URLSession.shared.dataTask(with: request) { data, response, error in
                
                // Network error
                if let error = error {
                    DispatchQueue.main.async {
                        completion(.failure(error))
                    }
                    return
                }
                
                // Check HTTP status
                if let httpResponse = response as? HTTPURLResponse {
                    print("Gemini Status Code:", httpResponse.statusCode)
                    
                    guard (200...299).contains(httpResponse.statusCode) else {
                        DispatchQueue.main.async {
                            completion(.failure(NSError(domain: "HTTPError",
                                                        code: httpResponse.statusCode)))
                        }
                        return
                    }
                }
                
                guard let data = data else {
                    DispatchQueue.main.async {
                        completion(.failure(NSError(domain: "NoData", code: -3)))
                    }
                    return
                }
                
                // Debug raw response (optional but helpful)
                if let raw = String(data: data, encoding: .utf8) {
                    print("Raw Gemini Response:", raw)
                }
                
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let candidates = json["candidates"] as? [[String: Any]],
                       let first = candidates.first,
                       let content = first["content"] as? [String: Any],
                       let parts = content["parts"] as? [[String: Any]],
                       let textPart = parts.first,
                       let text = textPart["text"] as? String {
                        
                        DispatchQueue.main.async {
                            completion(.success(text.trimmingCharacters(in: .whitespacesAndNewlines)))
                        }
                        
                    } else {
                        DispatchQueue.main.async {
                            completion(.failure(NSError(domain: "ParsingError", code: -4)))
                        }
                    }
                    
                } catch {
                    DispatchQueue.main.async {
                        completion(.failure(error))
                    }
                }
            }
            
            task.resume()
        }
}
