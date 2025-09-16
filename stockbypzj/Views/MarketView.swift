//
//  MarketView.swift
//  stockbypzj
//
//  Created by JZ P on 2025/9/16.
//

import SwiftUI

struct MarketView: View {
    @EnvironmentObject var stockDataService: StockDataService
    @EnvironmentObject var portfolioService: PortfolioService
    @State private var showingStockDetail = false
    @State private var selectedStock: Stock?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 市场概览
                    MarketOverviewSection()
                    
                    // 投资组合摘要
                    if !portfolioService.positions.isEmpty {
                        PortfolioSummarySection()
                            .environmentObject(portfolioService)
                    }
                    
                    // 热门股票
                    PopularStocksSection(selectedStock: $selectedStock, showingDetail: $showingStockDetail)
                        .environmentObject(stockDataService)
                    
                    // 市场动态
                    MarketMoversSection(selectedStock: $selectedStock, showingDetail: $showingStockDetail)
                        .environmentObject(stockDataService)
                }
                .padding(.horizontal)
            }
            .navigationTitle("股票市场")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                stockDataService.refreshData()
            }
            .sheet(item: $selectedStock) { stock in
                StockDetailView(stock: stock)
                    .environmentObject(stockDataService)
                    .environmentObject(portfolioService)
            }
        }
    }
}

// MARK: - Market Overview Section
struct MarketOverviewSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(.blue)
                Text("市场概览")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                MarketIndexCard(
                    name: "上证指数",
                    symbol: "000001.SS",
                    value: "3,247.89",
                    change: "+12.34",
                    changePercent: "+0.38%",
                    isPositive: true
                )
                
                MarketIndexCard(
                    name: "深证成指",
                    symbol: "399001.SZ",
                    value: "10,892.45",
                    change: "-23.67",
                    changePercent: "-0.22%",
                    isPositive: false
                )
                
                MarketIndexCard(
                    name: "创业板指",
                    symbol: "399006.SZ",
                    value: "2,156.78",
                    change: "+5.43",
                    changePercent: "+0.25%",
                    isPositive: true
                )
                
                MarketIndexCard(
                    name: "科创50",
                    symbol: "000688.SH",
                    value: "987.65",
                    change: "-8.21",
                    changePercent: "-0.82%",
                    isPositive: false
                )
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Market Index Card
struct MarketIndexCard: View {
    let name: String
    let symbol: String
    let value: String
    let change: String
    let changePercent: String
    let isPositive: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(name)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.title3)
                .fontWeight(.semibold)
            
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
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}

// MARK: - Portfolio Summary Section
struct PortfolioSummarySection: View {
    @EnvironmentObject var portfolioService: PortfolioService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "briefcase.fill")
                    .foregroundColor(.green)
                Text("投资组合")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
                NavigationLink(destination: PortfolioView().environmentObject(portfolioService)) {
                    Text("查看全部")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            
            VStack(spacing: 8) {
                HStack {
                    Text("总价值")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("¥\(String(format: "%.2f", portfolioService.totalValue))")
                        .font(.title2)
                        .fontWeight(.semibold)
                }
                
                HStack {
                    Text("总盈亏")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("¥\(portfolioService.totalGainLoss >= 0 ? "+" : "")\(String(format: "%.2f", portfolioService.totalGainLoss))")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(portfolioService.totalGainLoss >= 0 ? .green : .red)
                        
                        Text("\(portfolioService.totalGainLossPercent >= 0 ? "+" : "")\(String(format: "%.2f", portfolioService.totalGainLossPercent))%")
                            .font(.caption)
                            .foregroundColor(portfolioService.totalGainLossPercent >= 0 ? .green : .red)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Popular Stocks Section
struct PopularStocksSection: View {
    @EnvironmentObject var stockDataService: StockDataService
    @Binding var selectedStock: Stock?
    @Binding var showingDetail: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(.orange)
                Text("热门股票")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(stockDataService.getPopularStocks()) { stock in
                        StockCard(stock: stock) {
                            selectedStock = stock
                        }
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }
}

// MARK: - Market Movers Section
struct MarketMoversSection: View {
    @EnvironmentObject var stockDataService: StockDataService
    @Binding var selectedStock: Stock?
    @Binding var showingDetail: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "arrow.up.arrow.down")
                    .foregroundColor(.purple)
                Text("涨跌排行")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            let movers = stockDataService.getMarketMovers()
            
            VStack(spacing: 16) {
                // 涨幅榜
                VStack(alignment: .leading, spacing: 8) {
                    Text("涨幅榜")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.green)
                    
                    ForEach(movers.gainers.prefix(3)) { stock in
                        StockRowView(stock: stock) {
                            selectedStock = stock
                        }
                    }
                }
                
                Divider()
                
                // 跌幅榜
                VStack(alignment: .leading, spacing: 8) {
                    Text("跌幅榜")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.red)
                    
                    ForEach(movers.losers.prefix(3)) { stock in
                        StockRowView(stock: stock) {
                            selectedStock = stock
                        }
                    }
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
}

// MARK: - Stock Card
struct StockCard: View {
    let stock: Stock
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(stock.symbol)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        
                        Text(stock.name)
                            .font(.caption)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer()
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("¥\(stock.formattedPrice)")
                        .font(.title3)
                        .fontWeight(.semibold)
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
            }
            .frame(width: 120, height: 80)
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Stock Row View
struct StockRowView: View {
    let stock: Stock
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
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
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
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
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    MarketView()
        .environmentObject(StockDataService())
        .environmentObject(PortfolioService())
}

