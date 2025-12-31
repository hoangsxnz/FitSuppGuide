import SwiftUI

// MARK: - HOME VIEW
struct HomeView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var searchText = ""
    
    var filteredSupplements: [Supplement] {
        if searchText.isEmpty { 
            return Array(dataManager.supplements.prefix(5))
        }
        return dataManager.supplements.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.category.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    let categories = [
        (name: "Protein", icon: "scalemass.fill", color: Color.blue),
        (name: "Performance", icon: "bolt.fill", color: Color.yellow),
        (name: "Recovery", icon: "shield.fill", color: Color.green),
        (name: "Health", icon: "heart.fill", color: Color.red)
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                if dataManager.isLoading && dataManager.supplements.isEmpty {
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Loading supplements...")
                            .foregroundColor(.appTextMuted)
                    }
                } else if dataManager.supplements.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundColor(.appTextMuted)
                        Text("No supplements found")
                            .font(.headline)
                            .foregroundColor(.white)
                        Text("Pull to refresh or check your connection")
                            .font(.caption)
                            .foregroundColor(.appTextMuted)
                        Button("Retry") {
                            dataManager.fetchData()
                        }
                        .padding()
                        .background(Color.appPrimary)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            
                            if searchText.isEmpty {
                                // Category Grid
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                    ForEach(categories, id: \.name) { cat in
                                        Button(action: { searchText = cat.name }) {
                                            VStack(alignment: .leading, spacing: 12) {
                                                Image(systemName: cat.icon)
                                                    .foregroundColor(cat.color)
                                                    .font(.title2)
                                                Text(cat.name)
                                                    .font(.headline)
                                                    .foregroundColor(.white)
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding()
                                            .background(cat.color.opacity(0.1))
                                            .cornerRadius(16)
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                            
                            Text(searchText.isEmpty ? "Popular Supplements" : "Results")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal)
                            
                            LazyVStack(spacing: 12) {
                                ForEach(filteredSupplements) { supp in
                                    NavigationLink(value: supp) {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 4) {
                                                HStack {
                                                    Text(supp.name)
                                                        .font(.headline)
                                                        .foregroundColor(.white)
                                                    Text(supp.category)
                                                        .font(.caption2)
                                                        .padding(.horizontal, 6)
                                                        .padding(.vertical, 2)
                                                        .background(Color.white.opacity(0.1))
                                                        .foregroundColor(.appTextMuted)
                                                        .cornerRadius(4)
                                                }
                                                Text(supp.shortDescription)
                                                    .font(.caption)
                                                    .foregroundColor(.appTextMuted)
                                                    .lineLimit(1)
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .foregroundColor(.appTextMuted)
                                        }
                                        .padding()
                                        .background(Color.appSurface)
                                        .cornerRadius(16)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(Color.white.opacity(0.05), lineWidth: 1)
                                        )
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        .padding(.top)
                    }
                    .refreshable {
                        dataManager.fetchData()
                    }
                }
            }
            .navigationTitle("Discover")
            .searchable(text: $searchText, prompt: "Search supplements...")
            .navigationDestination(for: Supplement.self) { supp in
                SupplementDetailView(supplement: supp)
            }
        }
    }
}

// MARK: - DETAIL VIEW
struct SupplementDetailView: View {
    let supplement: Supplement
    @Environment(\.dismiss) var dismiss
    
    var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "vi_VN")
        return formatter.string(from: NSNumber(value: supplement.price.perServing)) ?? ""
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Header
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(colors: [.appPrimaryDark, .appBackground], startPoint: .topLeading, endPoint: .bottom)
                        .frame(height: 250)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text(supplement.brand.uppercased())
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text(supplement.name)
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        HStack {
                            Text(formattedPrice)
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.green)
                            Text("/ serving")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            Spacer()
                            
                            HStack(spacing: 4) {
                                Image(systemName: "mappin.and.ellipse")
                                Text(supplement.origin)
                            }
                            .font(.caption)
                            .padding(6)
                            .background(.ultraThinMaterial)
                            .cornerRadius(8)
                        }
                    }
                    .padding()
                }
                
                // Content
                VStack(spacing: 24) {
                    // Nutrition Grid
                    HStack(spacing: 12) {
                        NutriItem(val: "\(supplement.nutrition.calories)", label: "Cals", color: .white)
                        NutriItem(val: "\(supplement.nutrition.protein)g", label: "Pro", color: .blue)
                        NutriItem(val: "\(supplement.nutrition.carbs)g", label: "Carb", color: .yellow)
                        NutriItem(val: "\(supplement.nutrition.fats)g", label: "Fat", color: .red)
                    }
                    .padding()
                    .background(Color.appSurface)
                    .cornerRadius(16)
                    
                    Text(supplement.fullDescription)
                        .font(.body)
                        .foregroundColor(.appTextMuted)
                        .lineSpacing(4)
                    
                    // Pros & Cons
                    HStack(alignment: .top, spacing: 16) {
                        VStack(alignment: .leading) {
                            Label("Pros", systemImage: "hand.thumbsup.fill")
                                .foregroundColor(.green)
                                .font(.caption).bold()
                            ForEach(supplement.pros, id: \.self) { pro in
                                Text("• \(pro)").font(.caption).foregroundColor(.appTextMuted)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color.appSurface)
                        .cornerRadius(12)
                        
                        VStack(alignment: .leading) {
                            Label("Cons", systemImage: "hand.thumbsdown.fill")
                                .foregroundColor(.red)
                                .font(.caption).bold()
                            ForEach(supplement.cons, id: \.self) { con in
                                Text("• \(con)").font(.caption).foregroundColor(.appTextMuted)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color.appSurface)
                        .cornerRadius(12)
                    }
                    
                    // Usage
                    HStack {
                        Image(systemName: "clock.fill")
                            .foregroundColor(.appPrimary)
                        VStack(alignment: .leading) {
                            Text("BEST TIMING").font(.caption).bold().foregroundColor(.gray)
                            Text(supplement.details.usageTiming).font(.subheadline).foregroundColor(.white)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(Color.appSurface)
                    .cornerRadius(12)
                    
                }
                .padding()
                .background(Color.appBackground)
                .cornerRadius(24)
                .offset(y: -20)
            }
        }
        .background(Color.appBackground)
        .ignoresSafeArea(edges: .top)
    }
}

struct NutriItem: View {
    let val: String, label: String, color: Color
    var body: some View {
        VStack {
            Text(val).font(.headline).foregroundColor(color)
            Text(label).font(.caption).foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color.appBackground)
        .cornerRadius(8)
    }
}

// MARK: - COMPARE VIEW
struct CompareView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedIDs: Set<String> = []
    @State private var showSelector = false
    @State private var showPaywall = false
    
    var selectedSupplements: [Supplement] {
        dataManager.supplements.filter { selectedIDs.contains($0.id) }
    }
    
    private func formatPrice(_ price: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "vi_VN")
        return formatter.string(from: NSNumber(value: price)) ?? "\(Int(price))"
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Empty State
                        if selectedSupplements.count == 0 {
                            VStack(spacing: 24) {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.appPrimary.opacity(0.2), Color.blue.opacity(0.1)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 120, height: 120)
                                    
                                    Image(systemName: "chart.bar.xaxis")
                                        .font(.system(size: 50))
                                        .foregroundColor(.appPrimary)
                                }
                                
                                VStack(spacing: 8) {
                                    Text("Compare Supplements")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                    
                                    Text("Select up to 2 products to see detailed comparison")
                                        .font(.subheadline)
                                        .foregroundColor(.appTextMuted)
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal, 40)
                                }
                                
                                Button(action: { showSelector = true }) {
                                    HStack {
                                        Image(systemName: "plus.circle.fill")
                                        Text("Add Product")
                                            .fontWeight(.semibold)
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 12)
                                    .background(
                                        LinearGradient(
                                            colors: [Color.appPrimary, Color.appPrimaryDark],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(12)
                                    .shadow(color: Color.appPrimary.opacity(0.3), radius: 8, x: 0, y: 4)
                                }
                            }
                            .padding(.vertical, 40)
                        }
                        
                        // Slots - only show when products are selected
                        if selectedSupplements.count > 0 {
                            HStack(spacing: 12) {
                                ForEach(0..<2) { index in
                                    let supp = index < selectedSupplements.count ? selectedSupplements[index] : nil
                                    Button(action: {
                                        if let s = supp { selectedIDs.remove(s.id) }
                                        else { showSelector = true }
                                    }) {
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(style: StrokeStyle(lineWidth: 2, dash: [5]))
                                                .foregroundColor(supp != nil ? .appPrimary : .gray.opacity(0.3))
                                                .background(supp != nil ? Color.appPrimary.opacity(0.1) : Color.clear)
                                            
                                            if let s = supp {
                                                VStack {
                                                    Text(s.name).font(.caption).bold().multilineTextAlignment(.center).foregroundColor(.white)
                                                    Text("Tap to remove").font(.caption2).foregroundColor(.appPrimary)
                                                }
                                                .padding()
                                            } else {
                                                Image(systemName: "plus")
                                                    .foregroundColor(.gray)
                                            }
                                        }
                                        .frame(height: 120)
                                    }
                                }
                            }
                            .padding()
                        }
                        
                        if selectedSupplements.count > 0 {
                            // Basic Table
                            VStack(spacing: 0) {
                                TableRow(title: "Metric", val1: selectedSupplements.first?.name.components(separatedBy: " ").first ?? "", val2: selectedSupplements.count > 1 ? selectedSupplements[1].name.components(separatedBy: " ").first ?? "" : "", isHeader: true)
                                
                                // Nutrition
                                TableRow(title: "Protein", val1: "\(selectedSupplements.first?.nutrition.protein ?? 0)g", val2: selectedSupplements.count > 1 ? "\(selectedSupplements[1].nutrition.protein)g" : "-")
                                TableRow(title: "Calories", val1: "\(selectedSupplements.first?.nutrition.calories ?? 0)", val2: selectedSupplements.count > 1 ? "\(selectedSupplements[1].nutrition.calories)" : "-")
                                TableRow(title: "Carbs", val1: "\(selectedSupplements.first?.nutrition.carbs ?? 0)g", val2: selectedSupplements.count > 1 ? "\(selectedSupplements[1].nutrition.carbs)g" : "-")
                                TableRow(title: "Fats", val1: "\(selectedSupplements.first?.nutrition.fats ?? 0)g", val2: selectedSupplements.count > 1 ? "\(selectedSupplements[1].nutrition.fats)g" : "-")
                                
                                // Price
                                TableRow(title: "Price/Serving", val1: formatPrice(selectedSupplements.first?.price.perServing ?? 0), val2: selectedSupplements.count > 1 ? formatPrice(selectedSupplements[1].price.perServing) : "-")
                                
                                // Attributes
                                TableRow(title: "Speed", val1: "\(Int(selectedSupplements.first?.attributes.speed ?? 0))", val2: selectedSupplements.count > 1 ? "\(Int(selectedSupplements[1].attributes.speed))" : "-")
                                TableRow(title: "Evidence", val1: "\(Int(selectedSupplements.first?.attributes.evidence ?? 0))", val2: selectedSupplements.count > 1 ? "\(Int(selectedSupplements[1].attributes.evidence))" : "-")
                                TableRow(title: "Muscle Building", val1: "\(Int(selectedSupplements.first?.attributes.muscleBuilding ?? 0))", val2: selectedSupplements.count > 1 ? "\(Int(selectedSupplements[1].attributes.muscleBuilding))" : "-")
                                TableRow(title: "Fat Loss", val1: "\(Int(selectedSupplements.first?.attributes.fatLoss ?? 0))", val2: selectedSupplements.count > 1 ? "\(Int(selectedSupplements[1].attributes.fatLoss))" : "-")
                            }
                            .background(Color.appSurface)
                            .cornerRadius(12)
                            .padding(.horizontal)
                            
                            // Radar Chart (PRO)
                            VStack(spacing: 0) {
                                // Header with gradient
                                HStack {
                                    Text("Performance Analysis")
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                    Spacer()
                                    
                                    if dataManager.isPro {
                                        Image(systemName: "sparkles")
                                            .foregroundColor(.appPrimary)
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.top, 20)
                                .padding(.bottom, 16)
                                
                                // Legend with values - compact
                                if selectedSupplements.count > 0 {
                                    VStack(spacing: 6) {
                                        if let s1 = selectedSupplements.first {
                                            LegendRow(
                                                name: s1.name.components(separatedBy: " ").prefix(2).joined(separator: " "),
                                                color: .appPrimary,
                                                speed: s1.attributes.speed,
                                                value: 100 - s1.attributes.cost,
                                                evidence: s1.attributes.evidence,
                                                muscle: s1.attributes.muscleBuilding,
                                                fatLoss: s1.attributes.fatLoss
                                            )
                                        }
                                        
                                        if selectedSupplements.count > 1 {
                                            let s2 = selectedSupplements[1]
                                            LegendRow(
                                                name: s2.name.components(separatedBy: " ").prefix(2).joined(separator: " "),
                                                color: .blue,
                                                speed: s2.attributes.speed,
                                                value: 100 - s2.attributes.cost,
                                                evidence: s2.attributes.evidence,
                                                muscle: s2.attributes.muscleBuilding,
                                                fatLoss: s2.attributes.fatLoss
                                            )
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.bottom, 12)
                                }
                                
                                // Chart with enhanced styling
                                ZStack {
                                    // Subtle background glow
                                    RoundedRectangle(cornerRadius: 24)
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    Color.appSurface.opacity(0.6),
                                                    Color.appSurfaceHighlight.opacity(0.4)
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .blur(radius: 20)
                                    
                                    RadarGrid(labels: ["Speed", "Value", "Evidence", "Muscle", "Fat Loss"])
                                    
                                    if let s1 = selectedSupplements.first {
                                        RadarChart(
                                            data: [
                                                s1.attributes.speed,
                                                100 - s1.attributes.cost,
                                                s1.attributes.evidence,
                                                s1.attributes.muscleBuilding,
                                                s1.attributes.fatLoss
                                            ],
                                            color: .appPrimary,
                                            showValues: false
                                        )
                                    }
                                    
                                    if selectedSupplements.count > 1 {
                                        let s2 = selectedSupplements[1]
                                        RadarChart(
                                            data: [
                                                s2.attributes.speed,
                                                100 - s2.attributes.cost,
                                                s2.attributes.evidence,
                                                s2.attributes.muscleBuilding,
                                                s2.attributes.fatLoss
                                            ],
                                            color: .blue,
                                            showValues: false
                                        )
                                    }
                                }
                                .frame(height: 320)
                                .padding(.horizontal, 20)
                            }
                            .padding(.vertical, 20)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.appSurface)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(
                                                LinearGradient(
                                                    colors: [Color.appPrimary.opacity(0.3), Color.clear],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 1
                                            )
                                    )
                            )
                            .opacity(dataManager.isPro ? 1 : 0.2)
                            .padding(.horizontal)
                            
                            if !dataManager.isPro {
                                VStack(spacing: 12) {
                                    Image(systemName: "lock.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(.appPrimary)
                                    Text("Unlock Pro to compare charts")
                                        .font(.subheadline)
                                        .foregroundColor(.white)
                                    Button(action: { showPaywall = true }) {
                                        Text("Go Pro")
                                            .fontWeight(.semibold)
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 24)
                                            .padding(.vertical, 10)
                                            .background(
                                                LinearGradient(
                                                    colors: [Color.appPrimary, Color.appPrimaryDark],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                )
                                            )
                                            .cornerRadius(12)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 30)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Compare")
            .sheet(isPresented: $showSelector) {
                SupplementSelector(selectedIDs: $selectedIDs)
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }
}

struct TableRow: View {
    let title: String, val1: String, val2: String
    var isHeader = false
    
    var body: some View {
        HStack {
            Text(title).frame(width: 80, alignment: .leading)
                .foregroundColor(isHeader ? .gray : .white)
            Text(val1).frame(maxWidth: .infinity)
                .foregroundColor(isHeader ? .gray : .appPrimary)
            Text(val2).frame(maxWidth: .infinity)
                .foregroundColor(isHeader ? .gray : .blue)
        }
        .font(isHeader ? .caption.bold().uppercaseSmallCaps() : .subheadline)
        .padding()
        .background(Color.appSurface)
        .overlay(Rectangle().frame(height: 1).foregroundColor(Color.white.opacity(0.05)), alignment: .bottom)
    }
}

struct SupplementSelector: View {
    @EnvironmentObject var dataManager: DataManager
    @Binding var selectedIDs: Set<String>
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    @State private var selectedCategory: String? = nil
    
    var filteredSupplements: [Supplement] {
        var filtered = dataManager.supplements
        
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            filtered = filtered.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.brand.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return filtered
    }
    
    var categories: [String] {
        Array(Set(dataManager.supplements.map { $0.category })).sorted()
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Category Filter
                if !categories.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            Button(action: { selectedCategory = nil }) {
                                Text("All")
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(selectedCategory == nil ? Color.appPrimary : Color.appSurface)
                                    .foregroundColor(selectedCategory == nil ? .white : .appTextMuted)
                                    .cornerRadius(12)
                            }
                            
                            ForEach(categories, id: \.self) { category in
                                Button(action: { selectedCategory = category }) {
                                    Text(category)
                                        .font(.caption)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(selectedCategory == category ? Color.appPrimary : Color.appSurface)
                                        .foregroundColor(selectedCategory == category ? .white : .appTextMuted)
                                        .cornerRadius(12)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical, 8)
                    .background(Color.appBackground)
                }
                
                // Search & List
                List {
                    ForEach(filteredSupplements) { supp in
                        Button(action: {
                            if selectedIDs.contains(supp.id) { 
                                selectedIDs.remove(supp.id) 
                            } else if selectedIDs.count < 2 { 
                                selectedIDs.insert(supp.id) 
                            }
                            if selectedIDs.count == 2 { dismiss() }
                        }) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(supp.name)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    HStack {
                                        Text(supp.brand)
                                            .font(.caption)
                                            .foregroundColor(.appTextMuted)
                                        Text("•")
                                            .font(.caption)
                                            .foregroundColor(.appTextMuted)
                                        Text(supp.category)
                                            .font(.caption)
                                            .foregroundColor(.appTextMuted)
                                    }
                                }
                                Spacer()
                                if selectedIDs.contains(supp.id) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.appPrimary)
                                } else if selectedIDs.count >= 2 {
                                    Image(systemName: "circle")
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                    }
                }
                .searchable(text: $searchText, prompt: "Search by name or brand...")
            }
            .navigationTitle("Select Product")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Helper Views
struct StatCard: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.appPrimary)
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.appTextMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.appSurface.opacity(0.5))
        .cornerRadius(12)
    }
}

struct LegendRow: View {
    let name: String
    let color: Color
    let speed: Double
    let value: Double
    let evidence: Double
    let muscle: Double
    let fatLoss: Double
    
    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 6) {
                Circle()
                    .fill(color)
                    .frame(width: 8, height: 8)
                Text(name)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
            }
            
            HStack(spacing: 6) {
                Text("S:\(Int(speed))")
                Text("V:\(Int(value))")
                Text("E:\(Int(evidence))")
                Text("M:\(Int(muscle))")
                Text("F:\(Int(fatLoss))")
            }
            .font(.system(size: 9, weight: .medium))
            .foregroundColor(.appTextMuted)
            
            Spacer()
        }
    }
}

// MARK: - SETTINGS VIEW
struct SettingsView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showPaywall = false
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(dataManager.isPro ? "Pro Active" : "Free Plan")
                                .font(.title3.bold())
                            if dataManager.isPro {
                                Image(systemName: "star.fill").foregroundColor(.yellow)
                            }
                        }
                        Text(dataManager.isPro ? "Thank you for supporting!" : "Upgrade to unlock advanced features.")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        if !dataManager.isPro {
                            Button(action: { showPaywall = true }) {
                                Text("Go Pro - $4.99")
                                    .bold()
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(Color.appPrimary)
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Membership")
                }
                
                Section("Legal") {
                    Text("Privacy Policy")
                    Text("Terms of Use")
                    Button("Restore Purchases") { dataManager.restorePurchases() }
                }
                
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }
}
