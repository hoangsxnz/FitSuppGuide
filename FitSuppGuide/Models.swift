import Foundation

// MARK: - Data Models
struct Supplement: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let brand: String
    let origin: String
    let category: String
    let shortDescription: String
    let fullDescription: String
    let suitedFor: [String]
    let pros: [String]
    let cons: [String]
    let cautions: String
    let attributes: Attributes
    let price: Price
    let nutrition: Nutrition
    let details: Details
    
    struct Attributes: Codable, Hashable {
        let speed: Double
        let cost: Double
        let evidence: Double
        let muscleBuilding: Double
        let fatLoss: Double
    }
    
    struct Price: Codable, Hashable {
        let perServing: Double
        let averageContainerPrice: Double
    }
    
    struct Nutrition: Codable, Hashable {
        let servingSize: String
        let calories: Int
        let protein: Int
        let carbs: Int
        let fats: Int
        let bcaa: String?
        
        enum CodingKeys: String, CodingKey {
            case servingSize, calories, protein, carbs, fats, bcaa
        }
        
        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            servingSize = try container.decode(String.self, forKey: .servingSize)
            
            // Handle both Int and Double for numeric values
            if let caloriesInt = try? container.decode(Int.self, forKey: .calories) {
                calories = caloriesInt
            } else if let caloriesDouble = try? container.decode(Double.self, forKey: .calories) {
                calories = Int(caloriesDouble.rounded())
            } else {
                throw DecodingError.typeMismatch(Int.self, DecodingError.Context(codingPath: [CodingKeys.calories], debugDescription: "Expected Int or Double for calories"))
            }
            
            if let proteinInt = try? container.decode(Int.self, forKey: .protein) {
                protein = proteinInt
            } else if let proteinDouble = try? container.decode(Double.self, forKey: .protein) {
                protein = Int(proteinDouble.rounded())
            } else {
                throw DecodingError.typeMismatch(Int.self, DecodingError.Context(codingPath: [CodingKeys.protein], debugDescription: "Expected Int or Double for protein"))
            }
            
            if let carbsInt = try? container.decode(Int.self, forKey: .carbs) {
                carbs = carbsInt
            } else if let carbsDouble = try? container.decode(Double.self, forKey: .carbs) {
                carbs = Int(carbsDouble.rounded())
            } else {
                throw DecodingError.typeMismatch(Int.self, DecodingError.Context(codingPath: [CodingKeys.carbs], debugDescription: "Expected Int or Double for carbs"))
            }
            
            if let fatsInt = try? container.decode(Int.self, forKey: .fats) {
                fats = fatsInt
            } else if let fatsDouble = try? container.decode(Double.self, forKey: .fats) {
                fats = Int(fatsDouble.rounded())
            } else {
                throw DecodingError.typeMismatch(Int.self, DecodingError.Context(codingPath: [CodingKeys.fats], debugDescription: "Expected Int or Double for fats"))
            }
            
            bcaa = try container.decodeIfPresent(String.self, forKey: .bcaa)
        }
        
        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(servingSize, forKey: .servingSize)
            try container.encode(calories, forKey: .calories)
            try container.encode(protein, forKey: .protein)
            try container.encode(carbs, forKey: .carbs)
            try container.encode(fats, forKey: .fats)
            try container.encodeIfPresent(bcaa, forKey: .bcaa)
        }
    }
    
    struct Details: Codable, Hashable {
        let mainIngredients: [String]
        let flavorProfile: String
        let flavors: [String]?
        let usageTiming: String
        let totalServings: Int
    }
}

struct FAQ: Identifiable, Codable {
    let id: String
    let question: String
    let answer: String
    let isMyth: Bool
}

struct RecommendationRule: Codable {
    let goal: String
    let level: String
    let primaryRecs: [String]
    let explanation: String
}

// MARK: - App Theme Colors
import SwiftUI

extension Color {
    static let appBackground = Color(hex: "0f1014")
    static let appSurface = Color(hex: "1c1e24")
    static let appSurfaceHighlight = Color(hex: "2a2d36")
    static let appPrimary = Color(hex: "f97316")
    static let appPrimaryDark = Color(hex: "c2410c")
    static let appText = Color(hex: "f3f4f6")
    static let appTextMuted = Color(hex: "9ca3af")
    
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
