//
//  WatchlistView.swift
//  stockbypzj
//
//  Created by JZ P on 2025/9/16.
//

import SwiftUI

struct WatchlistView: View {
    @EnvironmentObject var stockDataService: StockDataService
    @EnvironmentObject var portfolioService: PortfolioService
    @State private var selectedStock: Stock?
    @State private var watchlist: [Stock] = []
    
    var body: some View {
        NavigationView {
            Group {
                if watchlist.isEmpty {
                    EmptyWatchlistView()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(watchlist) { stock in
                                WatchlistStockRow(stock: stock) {
                                    selectedStock = stock
                                } onRemove: {
                                    removeFromWatchlist(stock)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .refreshable {
                        refreshWatchlist()
                    }
                }
            }
            .navigationTitle("自选股")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: SearchView().environmentObject(stockDataService).environmentObject(portfolioService)) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(item: $selectedStock) { stock in
                StockDetailView(stock: stock)
                    .environmentObject(stockDataService)
                    .environmentObject(portfolioService)
            }
        }
        .onAppear {
            loadWatchlist()
        }
    }
    
    private func loadWatchlist() {
        // 模拟数据，实际应用中从用户偏好或数据库加载
        watchlist = Array(stockDataService.getPopularStocks().prefix(4))
    }
    
    private func refreshWatchlist() {
        // 刷新自选股数据
        stockDataService.refreshData()
        loadWatchlist()
    }
    
    private func removeFromWatchlist(_ stock: Stock) {
        watchlist.removeAll { $0.id == stock.id }
    }
}

// MARK: - Empty Watchlist View
struct EmptyWatchlistView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "star")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("还没有自选股")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("添加您关注的股票到自选股列表，方便随时查看价格变化")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            NavigationLink(destination: SearchView()) {
                Text("添加自选股")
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

// MARK: - Watchlist Stock Row
struct WatchlistStockRow: View {
    let stock: Stock
    let onTap: () -> Void
    let onRemove: () -> Void
    @State private var showingRemoveAlert = false
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                // 股票信息
                VStack(alignment: .leading, spacing: 4) {
                    Text(stock.symbol)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text(stock.name)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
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
                
                // 价格信息
                VStack(alignment: .trailing, spacing: 4) {
                    Text("¥\(stock.formattedPrice)")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: stock.change >= 0 ? "triangle.fill" : "triangle.fill")
                            .font(.caption)
                            .foregroundColor(stock.change >= 0 ? .green : .red)
                            .rotationEffect(.degrees(stock.change >= 0 ? 0 : 180))
                        
                        Text(stock.formattedChange)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(stock.change >= 0 ? .green : .red)
                        
                        Text(stock.formattedChangePercent)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(stock.change >= 0 ? .green : .red)
                    }
                    
                    // 简单的迷你图表
                    MiniChartView(stock: stock)
                        .frame(width: 60, height: 20)
                }
                
                // 更多操作按钮
                Menu {
                    Button("查看详情", action: onTap)
                    Button("添加到投资组合") { /* TODO */ }
                    Divider()
                    Button("移除", role: .destructive) {
                        showingRemoveAlert = true
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundColor(.secondary)
                        .padding(.leading, 8)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
        .alert("移除自选股", isPresented: $showingRemoveAlert) {
            Button("取消", role: .cancel) { }
            Button("移除", role: .destructive) {
                onRemove()
            }
        } message: {
            Text("确定要从自选股中移除 \(stock.symbol) 吗？")
        }
    }
}

// MARK: - Mini Chart View
struct MiniChartView: View {
    let stock: Stock
    
    var body: some View {
        GeometryReader { geometry in
            // 模拟简单的价格走势
            Path { path in
                let width = geometry.size.width
                let height = geometry.size.height
                
                // 生成一些模拟数据点
                let points = (0..<20).map { i in
                    let x = CGFloat(i) * (width / 19)
                    let randomFactor = Double.random(in: 0.8...1.2)
                    let baseY = height / 2
                    let y = baseY + CGFloat(sin(Double(i) * 0.3) * randomFactor * Double(height / 4))
                    return CGPoint(x: x, y: y)
                }
                
                guard let firstPoint = points.first else { return }
                path.move(to: firstPoint)
                
                for point in points.dropFirst() {
                    path.addLine(to: point)
                }
            }
            .stroke(stock.change >= 0 ? Color.green : Color.red, lineWidth: 1)
        }
    }
}

#Preview {
    WatchlistView()
        .environmentObject(StockDataService())
        .environmentObject(PortfolioService())
}

