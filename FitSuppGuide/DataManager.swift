import Foundation
import Combine

class DataManager: ObservableObject {
    @Published var supplements: [Supplement] = []
    @Published var isPro: Bool = false
    @Published var isLoading: Bool = false
    
    private let remoteURL = "https://raw.githubusercontent.com/hoangsxnz/supplements-info/refs/heads/main/supplements.json"
    
    init() {
        // Load Pro status
        self.isPro = UserDefaults.standard.bool(forKey: "isProUser")
        
        // Load Cached Data first
        if let data = UserDefaults.standard.data(forKey: "cached_supplements"),
           let cached = try? JSONDecoder().decode([Supplement].self, from: data) {
            self.supplements = cached
        }
        
        // Fetch fresh data
        fetchData()
    }
    
    func fetchData() {
        guard let url = URL(string: remoteURL) else {
            print("❌ Invalid URL: \(remoteURL)")
            return
        }
        
        isLoading = true
        print("🔄 Fetching data from: \(remoteURL)")
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    print("❌ Network error: \(error.localizedDescription)")
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    print("❌ Invalid response")
                    return
                }
                
                guard (200...299).contains(httpResponse.statusCode) else {
                    print("❌ HTTP error: \(httpResponse.statusCode)")
                    return
                }
                
                guard let data = data else {
                    print("❌ No data received")
                    return
                }
                
                do {
                    let decoded = try JSONDecoder().decode([Supplement].self, from: data)
                    print("✅ Successfully decoded \(decoded.count) supplements")
                    self?.supplements = decoded
                    // Cache data
                    if let encoded = try? JSONEncoder().encode(decoded) {
                        UserDefaults.standard.set(encoded, forKey: "cached_supplements")
                        print("✅ Data cached successfully")
                    }
                } catch {
                    print("❌ Error decoding JSON: \(error)")
                    if let jsonString = String(data: data, encoding: .utf8) {
                        print("📄 JSON preview (first 500 chars): \(String(jsonString.prefix(500)))")
                    }
                }
            }
        }.resume()
    }
    
    func upgradeToPro() {
        // Simulate Network Request
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.isPro = true
            UserDefaults.standard.set(true, forKey: "isProUser")
        }
    }
    
    func restorePurchases() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.isPro = true
            UserDefaults.standard.set(true, forKey: "isProUser")
        }
    }
}
