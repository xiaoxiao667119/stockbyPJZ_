//
//  SearchView.swift
//  stockbypzj
//
//  Created by JZ P on 2025/9/16.
//

import SwiftUI

struct SearchView: View {
    @EnvironmentObject var stockDataService: StockDataService
    @EnvironmentObject var portfolioService: PortfolioService
    @State private var searchText = ""
    @State private var selectedStock: Stock?
    @State private var isSearching = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 搜索栏
                SearchBar(text: $searchText, isSearching: $isSearching) {
                    performSearch()
                }
                .padding(.horizontal)
                .padding(.top)
                
                if searchText.isEmpty {
                    // 默认内容：热门股票和分类
                    DefaultSearchContent()
                        .environmentObject(stockDataService)
                } else {
                    // 搜索结果
                    SearchResultsView(
                        searchText: searchText,
                        selectedStock: $selectedStock
                    )
                    .environmentObject(stockDataService)
                }
                
                Spacer()
            }
            .navigationTitle("搜索股票")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedStock) { stock in
                StockDetailView(stock: stock)
                    .environmentObject(stockDataService)
                    .environmentObject(portfolioService)
            }
        }
    }
    
    private func performSearch() {
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        
        isSearching = true
        stockDataService.searchStocks(query: searchText)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isSearching = false
        }
    }
}

// MARK: - Search Bar
struct SearchBar: View {
    @Binding var text: String
    @Binding var isSearching: Bool
    let onSearchButtonClicked: () -> Void
    
    var body: some View {
        HStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                TextField("搜索股票代码或名称", text: $text)
                    .textFieldStyle(PlainTextFieldStyle())
                    .onSubmit {
                        onSearchButtonClicked()
                    }
                    .onChange(of: text) { newValue in
                        if !newValue.isEmpty {
                            onSearchButtonClicked()
                        }
                    }
                
                if !text.isEmpty {
                    Button(action: {
                        text = ""
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))
            .cornerRadius(10)
            
            if isSearching {
                ProgressView()
                    .scaleEffect(0.8)
            }
        }
    }
}

// MARK: - Default Search Content
struct DefaultSearchContent: View {
    @EnvironmentObject var stockDataService: StockDataService
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 热门搜索
                PopularSearchSection()
                    .environmentObject(stockDataService)
                
                // 股票分类
                StockCategoriesSection()
                    .environmentObject(stockDataService)
                
                // 市场指数
                MarketIndicesSection()
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - Popular Search Section
struct PopularSearchSection: View {
    @EnvironmentObject var stockDataService: StockDataService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("热门搜索")
                .font(.headline)
                .fontWeight(.semibold)
            
            let popularStocks = stockDataService.getPopularStocks()
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ForEach(popularStocks) { stock in
                    PopularStockCard(stock: stock)
                }
            }
        }
    }
}

// MARK: - Popular Stock Card
struct PopularStockCard: View {
    let stock: Stock
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(stock.symbol)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(stock.name)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("¥\(stock.formattedPrice)")
                    .font(.caption)
                    .fontWeight(.medium)
                
                Text(stock.formattedChangePercent)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(stock.change >= 0 ? .green : .red)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// MARK: - Stock Categories Section
struct StockCategoriesSection: View {
    @EnvironmentObject var stockDataService: StockDataService
    
    private let categories = [
        ("科技股", "laptopcomputer", ["AAPL", "MSFT", "GOOGL"]),
        ("新能源", "bolt.fill", ["TSLA", "NIO"]),
        ("金融股", "banknote", ["JPM", "BAC"]),
        ("医疗股", "cross.case", ["JNJ", "PFE"]),
        ("消费股", "cart", ["AMZN", "WMT"]),
        ("芯片股", "cpu", ["NVDA", "AMD"])
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("股票分类")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                ForEach(categories, id: \.0) { category in
                    CategoryCard(
                        title: category.0,
                        icon: category.1,
                        symbols: category.2
                    )
                }
            }
        }
    }
}

// MARK: - Category Card
struct CategoryCard: View {
    let title: String
    let icon: String
    let symbols: [String]
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
            
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Text("\(symbols.count)只股票")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(height: 80)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Market Indices Section
struct MarketIndicesSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("市场指数")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 8) {
                IndexRowView(
                    name: "标普500",
                    symbol: "SPY",
                    value: "4,567.89",
                    change: "+12.34",
                    changePercent: "+0.27%",
                    isPositive: true
                )
                
                IndexRowView(
                    name: "纳斯达克",
                    symbol: "QQQ",
                    value: "15,234.56",
                    change: "-23.45",
                    changePercent: "-0.15%",
                    isPositive: false
                )
                
                IndexRowView(
                    name: "道琼斯",
                    symbol: "DIA",
                    value: "34,567.12",
                    change: "+45.67",
                    changePercent: "+0.13%",
                    isPositive: true
                )
            }
        }
    }
}

// MARK: - Index Row View
struct IndexRowView: View {
    let name: String
    let symbol: String
    let value: String
    let change: String
    let changePercent: String
    let isPositive: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(symbol)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                HStack(spacing: 4) {
                    Text(change)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(isPositive ? .green : .red)
                    
                    Text(changePercent)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(isPositive ? .green : .red)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// MARK: - Search Results View
struct SearchResultsView: View {
    let searchText: String
    @Binding var selectedStock: Stock?
    @EnvironmentObject var stockDataService: StockDataService
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                if stockDataService.isLoading {
                    ProgressView("搜索中...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding()
                } else if stockDataService.searchResults.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                        
                        Text("未找到相关股票")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text("请尝试搜索股票代码或公司名称")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                } else {
                    ForEach(stockDataService.searchResults) { stock in
                        SearchResultRow(stock: stock) {
                            selectedStock = stock
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - Search Result Row
struct SearchResultRow: View {
    let stock: Stock
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(stock.symbol)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Text(stock.name)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                    
                    if let sector = stock.sector {
                        Text(sector)
                            .font(.caption)
                            .foregroundColor(.blue)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(4)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("¥\(stock.formattedPrice)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 4) {
                        Text(stock.formattedChange)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(stock.change >= 0 ? .green : .red)
                        
                        Text(stock.formattedChangePercent)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(stock.change >= 0 ? .green : .red)
                    }
                }
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(8)
            .shadow(color: .black.opacity(0.05), radius: 1, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    SearchView()
        .environmentObject(StockDataService())
        .environmentObject(PortfolioService())
}
