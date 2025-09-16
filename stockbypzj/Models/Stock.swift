//
//  Stock.swift
//  stockbypzj
//
//  Created by JZ P on 2025/9/16.
//

import Foundation

// MARK: - Stock Data Model
struct Stock: Identifiable, Codable, Hashable {
    let id = UUID()
    let symbol: String
    let name: String
    let price: Double
    let change: Double
    let changePercent: Double
    let volume: Int64
    let marketCap: Double?
    let dayHigh: Double?
    let dayLow: Double?
    let open: Double?
    let previousClose: Double?
    let pe: Double?
    let dividend: Double?
    let sector: String?
    let industry: String?
    
    var changeColor: String {
        return change >= 0 ? "green" : "red"
    }
    
    var formattedPrice: String {
        return String(format: "%.2f", price)
    }
    
    var formattedChange: String {
        let sign = change >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", change))"
    }
    
    var formattedChangePercent: String {
        let sign = changePercent >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", changePercent))%"
    }
    
    var formattedVolume: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: volume)) ?? "\(volume)"
    }
    
    var formattedMarketCap: String {
        guard let marketCap = marketCap else { return "N/A" }
        
        if marketCap >= 1_000_000_000_000 {
            return String(format: "%.2fT", marketCap / 1_000_000_000_000)
        } else if marketCap >= 1_000_000_000 {
            return String(format: "%.2fB", marketCap / 1_000_000_000)
        } else if marketCap >= 1_000_000 {
            return String(format: "%.2fM", marketCap / 1_000_000)
        } else {
            return String(format: "%.0f", marketCap)
        }
    }
}

// MARK: - Stock Quote for Real-time Updates
struct StockQuote: Codable {
    let symbol: String
    let price: Double
    let change: Double
    let changePercent: Double
    let volume: Int64
    let timestamp: Date
}

// MARK: - Historical Data Point
struct StockDataPoint: Identifiable, Codable {
    let id = UUID()
    let date: Date
    let open: Double
    let high: Double
    let low: Double
    let close: Double
    let volume: Int64
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Portfolio Position
struct PortfolioPosition: Identifiable, Codable, Equatable {
    let id = UUID()
    let stock: Stock
    let shares: Double
    let averageCost: Double
    let purchaseDate: Date
    
    var currentValue: Double {
        return shares * stock.price
    }
    
    var totalCost: Double {
        return shares * averageCost
    }
    
    var gainLoss: Double {
        return currentValue - totalCost
    }
    
    var gainLossPercent: Double {
        return (gainLoss / totalCost) * 100
    }
    
    var formattedGainLoss: String {
        let sign = gainLoss >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", gainLoss))"
    }
    
    var formattedGainLossPercent: String {
        let sign = gainLossPercent >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", gainLossPercent))%"
    }
    
    // MARK: - Equatable
    static func == (lhs: PortfolioPosition, rhs: PortfolioPosition) -> Bool {
        return lhs.stock.symbol == rhs.stock.symbol &&
               lhs.shares == rhs.shares &&
               lhs.averageCost == rhs.averageCost &&
               lhs.purchaseDate == rhs.purchaseDate
    }
}

// MARK: - Technical Indicators
struct TechnicalIndicators: Codable {
    let sma20: Double?  // 20-day Simple Moving Average
    let sma50: Double?  // 50-day Simple Moving Average
    let ema12: Double?  // 12-day Exponential Moving Average
    let ema26: Double?  // 26-day Exponential Moving Average
    let rsi: Double?    // Relative Strength Index
    let macd: Double?   // MACD
    let macdSignal: Double?
    let macdHistogram: Double?
    let bollinger_upper: Double?
    let bollinger_lower: Double?
    let bollinger_middle: Double?
}

// MARK: - Market News
struct MarketNews: Identifiable, Codable {
    let id = UUID()
    let headline: String
    let summary: String?
    let url: String
    let source: String
    let publishedDate: Date
    let relatedSymbols: [String]
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: publishedDate)
    }
}
