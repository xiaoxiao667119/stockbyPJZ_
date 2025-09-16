//
//  StockDataService.swift
//  stockbypzj
//
//  Created by JZ P on 2025/9/16.
//

import Foundation
import Combine

// MARK: - Stock Data Service
@MainActor
class StockDataService: ObservableObject {
    @Published var stocks: [Stock] = []
    @Published var searchResults: [Stock] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    private let apiKey = "YOUR_API_KEY" // 替换为实际的API密钥
    
    // MARK: - Mock Data for Development
    private let mockStocks = [
        Stock(
            symbol: "AAPL",
            name: "Apple Inc.",
            price: 175.84,
            change: 2.34,
            changePercent: 1.35,
            volume: 52_847_900,
            marketCap: 2_800_000_000_000,
            dayHigh: 176.50,
            dayLow: 173.20,
            open: 174.00,
            previousClose: 173.50,
            pe: 29.2,
            dividend: 0.96,
            sector: "Technology",
            industry: "Consumer Electronics"
        ),
        Stock(
            symbol: "GOOGL",
            name: "Alphabet Inc.",
            price: 142.56,
            change: -1.23,
            changePercent: -0.85,
            volume: 28_934_500,
            marketCap: 1_800_000_000_000,
            dayHigh: 144.20,
            dayLow: 141.80,
            open: 143.50,
            previousClose: 143.79,
            pe: 25.8,
            dividend: nil,
            sector: "Technology",
            industry: "Internet Services"
        ),
        Stock(
            symbol: "MSFT",
            name: "Microsoft Corporation",
            price: 428.92,
            change: 5.67,
            changePercent: 1.34,
            volume: 31_245_600,
            marketCap: 3_200_000_000_000,
            dayHigh: 430.00,
            dayLow: 425.50,
            open: 426.00,
            previousClose: 423.25,
            pe: 35.1,
            dividend: 3.00,
            sector: "Technology",
            industry: "Software"
        ),
        Stock(
            symbol: "TSLA",
            name: "Tesla, Inc.",
            price: 248.50,
            change: -3.45,
            changePercent: -1.37,
            volume: 89_234_700,
            marketCap: 790_000_000_000,
            dayHigh: 252.00,
            dayLow: 246.80,
            open: 251.20,
            previousClose: 251.95,
            pe: 62.4,
            dividend: nil,
            sector: "Consumer Cyclical",
            industry: "Auto Manufacturers"
        ),
        Stock(
            symbol: "NVDA",
            name: "NVIDIA Corporation",
            price: 876.35,
            change: 12.45,
            changePercent: 1.44,
            volume: 45_678_900,
            marketCap: 2_150_000_000_000,
            dayHigh: 880.00,
            dayLow: 865.20,
            open: 868.50,
            previousClose: 863.90,
            pe: 73.2,
            dividend: 0.16,
            sector: "Technology",
            industry: "Semiconductors"
        ),
        Stock(
            symbol: "AMZN",
            name: "Amazon.com, Inc.",
            price: 145.86,
            change: 0.92,
            changePercent: 0.63,
            volume: 37_456_800,
            marketCap: 1_520_000_000_000,
            dayHigh: 147.20,
            dayLow: 144.50,
            open: 145.00,
            previousClose: 144.94,
            pe: 42.8,
            dividend: nil,
            sector: "Consumer Cyclical",
            industry: "Internet Retail"
        )
    ]
    
    init() {
        loadMockData()
    }
    
    // MARK: - Load Mock Data
    func loadMockData() {
        stocks = mockStocks
    }
    
    // MARK: - Search Stocks
    func searchStocks(query: String) {
        guard !query.isEmpty else {
            searchResults = []
            return
        }
        
        isLoading = true
        
        // Simulate API delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.searchResults = self.mockStocks.filter { stock in
                stock.symbol.localizedCaseInsensitiveContains(query) ||
                stock.name.localizedCaseInsensitiveContains(query)
            }
            self.isLoading = false
        }
    }
    
    // MARK: - Get Stock by Symbol
    func getStock(symbol: String) -> Stock? {
        return mockStocks.first { $0.symbol == symbol }
    }
    
    // MARK: - Get Popular Stocks
    func getPopularStocks() -> [Stock] {
        return Array(mockStocks.prefix(6))
    }
    
    // MARK: - Get Market Movers
    func getMarketMovers() -> (gainers: [Stock], losers: [Stock]) {
        let gainers = mockStocks.filter { $0.change > 0 }.sorted { $0.changePercent > $1.changePercent }
        let losers = mockStocks.filter { $0.change < 0 }.sorted { $0.changePercent < $1.changePercent }
        
        return (Array(gainers.prefix(5)), Array(losers.prefix(5)))
    }
    
    // MARK: - Generate Historical Data (Mock)
    func getHistoricalData(for symbol: String, days: Int = 30) -> [StockDataPoint] {
        guard let stock = getStock(symbol: symbol) else { return [] }
        
        var dataPoints: [StockDataPoint] = []
        let calendar = Calendar.current
        let basePrice = stock.price
        
        for i in (0..<days).reversed() {
            let date = calendar.date(byAdding: .day, value: -i, to: Date()) ?? Date()
            let randomFactor = Double.random(in: 0.95...1.05)
            let price = basePrice * randomFactor
            let volatility = Double.random(in: 0.98...1.02)
            
            let open = price * volatility
            let high = price * Double.random(in: 1.00...1.03)
            let low = price * Double.random(in: 0.97...1.00)
            let close = price * Double.random(in: 0.99...1.01)
            let volume = Int64.random(in: 10_000_000...100_000_000)
            
            dataPoints.append(StockDataPoint(
                date: date,
                open: open,
                high: high,
                low: low,
                close: close,
                volume: volume
            ))
        }
        
        return dataPoints
    }
    
    // MARK: - Calculate Technical Indicators (Mock)
    func getTechnicalIndicators(for symbol: String) -> TechnicalIndicators? {
        guard let stock = getStock(symbol: symbol) else { return nil }
        
        return TechnicalIndicators(
            sma20: stock.price * Double.random(in: 0.98...1.02),
            sma50: stock.price * Double.random(in: 0.95...1.05),
            ema12: stock.price * Double.random(in: 0.99...1.01),
            ema26: stock.price * Double.random(in: 0.97...1.03),
            rsi: Double.random(in: 30...70),
            macd: Double.random(in: -2...2),
            macdSignal: Double.random(in: -1.5...1.5),
            macdHistogram: Double.random(in: -1...1),
            bollinger_upper: stock.price * 1.02,
            bollinger_lower: stock.price * 0.98,
            bollinger_middle: stock.price
        )
    }
    
    // MARK: - Get Market News (Mock)
    func getMarketNews(for symbol: String? = nil) -> [MarketNews] {
        let mockNews = [
            MarketNews(
                headline: "Tech Stocks Rally on Strong Earnings Reports",
                summary: "Major technology companies reported better-than-expected quarterly earnings, driving sector-wide gains.",
                url: "https://example.com/news/1",
                source: "Financial Times",
                publishedDate: Date().addingTimeInterval(-3600),
                relatedSymbols: ["AAPL", "MSFT", "GOOGL"]
            ),
            MarketNews(
                headline: "Federal Reserve Hints at Interest Rate Changes",
                summary: "The Federal Reserve's latest statement suggests potential monetary policy adjustments in the coming months.",
                url: "https://example.com/news/2",
                source: "Reuters",
                publishedDate: Date().addingTimeInterval(-7200),
                relatedSymbols: ["SPY", "QQQ"]
            ),
            MarketNews(
                headline: "Electric Vehicle Sales Surge in Q3",
                summary: "Electric vehicle manufacturers report record sales figures for the third quarter.",
                url: "https://example.com/news/3",
                source: "Bloomberg",
                publishedDate: Date().addingTimeInterval(-10800),
                relatedSymbols: ["TSLA", "NIO", "RIVN"]
            )
        ]
        
        if let symbol = symbol {
            return mockNews.filter { $0.relatedSymbols.contains(symbol) }
        }
        
        return mockNews
    }
    
    // MARK: - Refresh Data
    func refreshData() {
        isLoading = true
        
        // Simulate API refresh
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.loadMockData()
            self.isLoading = false
        }
    }
}

// MARK: - Portfolio Service
@MainActor
class PortfolioService: ObservableObject {
    @Published var positions: [PortfolioPosition] = []
    
    private let userDefaults = UserDefaults.standard
    private let positionsKey = "portfolio_positions"
    
    init() {
        loadPositions()
    }
    
    func addPosition(stock: Stock, shares: Double, averageCost: Double) {
        let position = PortfolioPosition(
            stock: stock,
            shares: shares,
            averageCost: averageCost,
            purchaseDate: Date()
        )
        positions.append(position)
        savePositions()
    }
    
    func removePosition(_ position: PortfolioPosition) {
        positions.removeAll { $0.id == position.id }
        savePositions()
    }
    
    func updatePosition(_ position: PortfolioPosition, shares: Double, averageCost: Double) {
        if let index = positions.firstIndex(where: { $0.id == position.id }) {
            positions[index] = PortfolioPosition(
                stock: position.stock,
                shares: shares,
                averageCost: averageCost,
                purchaseDate: position.purchaseDate
            )
            savePositions()
        }
    }
    
    var totalValue: Double {
        positions.reduce(0) { $0 + $1.currentValue }
    }
    
    var totalCost: Double {
        positions.reduce(0) { $0 + $1.totalCost }
    }
    
    var totalGainLoss: Double {
        totalValue - totalCost
    }
    
    var totalGainLossPercent: Double {
        guard totalCost > 0 else { return 0 }
        return (totalGainLoss / totalCost) * 100
    }
    
    private func savePositions() {
        // In a real app, you'd save to Core Data or another persistent store
        // For now, we'll just keep them in memory
    }
    
    private func loadPositions() {
        // Load from persistent storage
        positions = []
    }
}

