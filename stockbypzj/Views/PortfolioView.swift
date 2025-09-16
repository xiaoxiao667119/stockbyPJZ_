//
//  PortfolioView.swift
//  stockbypzj
//
//  Created by JZ P on 2025/9/16.
//

import SwiftUI

struct PortfolioView: View {
    @EnvironmentObject var stockDataService: StockDataService
    @EnvironmentObject var portfolioService: PortfolioService
    @State private var selectedPosition: PortfolioPosition?
    @State private var showingAddPosition = false
    
    var body: some View {
        NavigationView {
            Group {
                if portfolioService.positions.isEmpty {
                    EmptyPortfolioView(showingAddPosition: $showingAddPosition)
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            // 投资组合概览
                            PortfolioSummaryCard()
                                .environmentObject(portfolioService)
                            
                            // 持仓列表
                            PortfolioPositionsList(selectedPosition: $selectedPosition)
                                .environmentObject(portfolioService)
                        }
                        .padding(.horizontal)
                    }
                    .refreshable {
                        // 刷新投资组合数据
                    }
                }
            }
            .navigationTitle("投资组合")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddPosition = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddPosition) {
                AddPositionView()
                    .environmentObject(stockDataService)
                    .environmentObject(portfolioService)
            }
            .sheet(item: $selectedPosition) { position in
                PositionDetailView(position: position)
                    .environmentObject(stockDataService)
                    .environmentObject(portfolioService)
            }
        }
    }
}

// MARK: - Empty Portfolio View
struct EmptyPortfolioView: View {
    @Binding var showingAddPosition: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "briefcase")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("还没有投资组合")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("添加您的股票持仓，跟踪投资表现和收益情况")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: {
                showingAddPosition = true
            }) {
                Text("添加持仓")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color.blue)
                    .cornerRadius(25)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Portfolio Summary Card
struct PortfolioSummaryCard: View {
    @EnvironmentObject var portfolioService: PortfolioService
    
    var body: some View {
        VStack(spacing: 16) {
            // 总价值
            VStack(spacing: 4) {
                Text("投资组合总价值")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text("¥\(String(format: "%.2f", portfolioService.totalValue))")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            }
            
            // 盈亏信息
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("今日盈亏")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 4) {
                        Text("¥\(portfolioService.totalGainLoss >= 0 ? "+" : "")\(String(format: "%.2f", portfolioService.totalGainLoss))")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(portfolioService.totalGainLoss >= 0 ? .green : .red)
                        
                        Text("(\(portfolioService.totalGainLossPercent >= 0 ? "+" : "")\(String(format: "%.2f", portfolioService.totalGainLossPercent))%)")
                            .font(.caption)
                            .foregroundColor(portfolioService.totalGainLossPercent >= 0 ? .green : .red)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("持仓数量")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("\(portfolioService.positions.count)只")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                }
            }
            
            // 投资分布图表（简化版）
            PortfolioDistributionChart()
                .environmentObject(portfolioService)
                .frame(height: 100)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

// MARK: - Portfolio Distribution Chart
struct PortfolioDistributionChart: View {
    @EnvironmentObject var portfolioService: PortfolioService
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(portfolioService.positions.indices, id: \.self) { index in
                let position = portfolioService.positions[index]
                let percentage = position.currentValue / portfolioService.totalValue
                
                VStack(spacing: 4) {
                    Rectangle()
                        .fill(Color.blue.opacity(0.7 + Double(index) * 0.1))
                        .frame(height: CGFloat(percentage * 80) + 20)
                        .cornerRadius(4)
                    
                    Text(position.stock.symbol)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Portfolio Positions List
struct PortfolioPositionsList: View {
    @EnvironmentObject var portfolioService: PortfolioService
    @Binding var selectedPosition: PortfolioPosition?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("持仓明细")
                .font(.headline)
                .fontWeight(.semibold)
            
            ForEach(portfolioService.positions) { position in
                PositionRow(position: position) {
                    selectedPosition = position
                }
            }
        }
    }
}

// MARK: - Position Row
struct PositionRow: View {
    let position: PortfolioPosition
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(position.stock.symbol)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text(position.stock.name)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("¥\(String(format: "%.2f", position.currentValue))")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        HStack(spacing: 4) {
                            Text(position.formattedGainLoss)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(position.gainLoss >= 0 ? .green : .red)
                            
                            Text(position.formattedGainLossPercent)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(position.gainLossPercent >= 0 ? .green : .red)
                        }
                    }
                }
                
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("持股数量")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("\(String(format: "%.0f", position.shares))股")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .center, spacing: 2) {
                        Text("成本价")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("¥\(String(format: "%.2f", position.averageCost))")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("现价")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("¥\(String(format: "%.2f", position.stock.price))")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Add Position View
struct AddPositionView: View {
    @EnvironmentObject var stockDataService: StockDataService
    @EnvironmentObject var portfolioService: PortfolioService
    @Environment(\.dismiss) var dismiss
    
    @State private var searchText = ""
    @State private var selectedStock: Stock?
    @State private var shares = ""
    @State private var averageCost = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // 股票搜索
                VStack(alignment: .leading, spacing: 8) {
                    Text("选择股票")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    HStack {
                        TextField("搜索股票", text: $searchText)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        
                        Button("搜索") {
                            stockDataService.searchStocks(query: searchText)
                        }
                        .disabled(searchText.isEmpty)
                    }
                    
                    if !stockDataService.searchResults.isEmpty {
                        ScrollView {
                            LazyVStack(spacing: 4) {
                                ForEach(stockDataService.searchResults.prefix(5)) { stock in
                                    Button(action: {
                                        selectedStock = stock
                                        searchText = stock.symbol
                                        stockDataService.searchResults = []
                                    }) {
                                        HStack {
                                            Text(stock.symbol)
                                                .fontWeight(.medium)
                                            Text(stock.name)
                                                .foregroundColor(.secondary)
                                            Spacer()
                                        }
                                        .padding(.vertical, 8)
                                        .padding(.horizontal, 12)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                        .frame(maxHeight: 150)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                    }
                }
                
                // 持股信息输入
                if selectedStock != nil {
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("持股数量")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            TextField("输入股数", text: $shares)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .keyboardType(.numberPad)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("平均成本")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            TextField("输入成本价", text: $averageCost)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .keyboardType(.decimalPad)
                        }
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("添加持仓")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("添加") {
                        addPosition()
                    }
                    .disabled(!canAddPosition)
                }
            }
        }
    }
    
    private var canAddPosition: Bool {
        selectedStock != nil && 
        !shares.isEmpty && 
        !averageCost.isEmpty &&
        Double(shares) != nil &&
        Double(averageCost) != nil
    }
    
    private func addPosition() {
        guard let stock = selectedStock,
              let sharesValue = Double(shares),
              let costValue = Double(averageCost) else {
            return
        }
        
        portfolioService.addPosition(
            stock: stock,
            shares: sharesValue,
            averageCost: costValue
        )
        
        dismiss()
    }
}

// MARK: - Position Detail View
struct PositionDetailView: View {
    let position: PortfolioPosition
    @EnvironmentObject var stockDataService: StockDataService
    @EnvironmentObject var portfolioService: PortfolioService
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 持仓概览
                    PositionOverviewCard(position: position)
                    
                    // 股票详细信息
                    StockInfoCard(stock: position.stock)
                    
                    // 操作按钮
                    VStack(spacing: 12) {
                        Button("查看股票详情") {
                            // TODO: 打开股票详情页
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        
                        Button("编辑持仓") {
                            // TODO: 编辑持仓
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .foregroundColor(.primary)
                        .cornerRadius(10)
                        
                        Button("移除持仓") {
                            portfolioService.removePosition(position)
                            dismiss()
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                .padding()
            }
            .navigationTitle(position.stock.symbol)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Position Overview Card
struct PositionOverviewCard: View {
    let position: PortfolioPosition
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("持仓价值")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Text("¥\(String(format: "%.2f", position.currentValue))")
                    .font(.title2)
                    .fontWeight(.bold)
            }
            
            HStack {
                Text("盈亏金额")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Text(position.formattedGainLoss)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(position.gainLoss >= 0 ? .green : .red)
            }
            
            HStack {
                Text("盈亏比例")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Text(position.formattedGainLossPercent)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(position.gainLossPercent >= 0 ? .green : .red)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Stock Info Card
struct StockInfoCard: View {
    let stock: Stock
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("股票信息")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            VStack(spacing: 8) {
                HStack {
                    Text("当前价格")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("¥\(stock.formattedPrice)")
                        .fontWeight(.medium)
                }
                
                HStack {
                    Text("今日涨跌")
                        .foregroundColor(.secondary)
                    Spacer()
                    HStack(spacing: 4) {
                        Text(stock.formattedChange)
                            .fontWeight(.medium)
                            .foregroundColor(stock.change >= 0 ? .green : .red)
                        Text(stock.formattedChangePercent)
                            .fontWeight(.medium)
                            .foregroundColor(stock.change >= 0 ? .green : .red)
                    }
                }
                
                if let marketCap = stock.marketCap {
                    HStack {
                        Text("市值")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(stock.formattedMarketCap)
                            .fontWeight(.medium)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Add to Portfolio View
struct AddToPortfolioView: View {
    let stock: Stock
    @EnvironmentObject var portfolioService: PortfolioService
    @Environment(\.dismiss) var dismiss
    
    @State private var shares = ""
    @State private var averageCost = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // 股票信息
                VStack(alignment: .leading, spacing: 8) {
                    Text("添加到投资组合")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(stock.symbol)
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Text(stock.name)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Text("¥\(stock.formattedPrice)")
                            .font(.title3)
                            .fontWeight(.semibold)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                }
                
                // 输入字段
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("持股数量")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        TextField("输入股数", text: $shares)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.numberPad)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("平均成本")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        TextField("输入成本价", text: $averageCost)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.decimalPad)
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("添加") {
                        addToPortfolio()
                    }
                    .disabled(!canAdd)
                }
            }
        }
    }
    
    private var canAdd: Bool {
        !shares.isEmpty && 
        !averageCost.isEmpty &&
        Double(shares) != nil &&
        Double(averageCost) != nil
    }
    
    private func addToPortfolio() {
        guard let sharesValue = Double(shares),
              let costValue = Double(averageCost) else {
            return
        }
        
        portfolioService.addPosition(
            stock: stock,
            shares: sharesValue,
            averageCost: costValue
        )
        
        dismiss()
    }
}

#Preview {
    PortfolioView()
        .environmentObject(StockDataService())
        .environmentObject(PortfolioService())
}

