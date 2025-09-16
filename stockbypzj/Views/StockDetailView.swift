//
//  StockDetailView.swift
//  stockbypzj
//
//  Created by JZ P on 2025/9/16.
//

import SwiftUI

struct StockDetailView: View {
    let stock: Stock
    @EnvironmentObject var stockDataService: StockDataService
    @EnvironmentObject var portfolioService: PortfolioService
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedTimeframe: TimeFrame = .oneDay
    @State private var showingAddToPortfolio = false
    @State private var historicalData: [StockDataPoint] = []
    @State private var technicalIndicators: TechnicalIndicators?
    @State private var relatedNews: [MarketNews] = []
    
    enum TimeFrame: String, CaseIterable {
        case oneDay = "1D"
        case oneWeek = "1W"
        case oneMonth = "1M"
        case threeMonths = "3M"
        case oneYear = "1Y"
        
        var days: Int {
            switch self {
            case .oneDay: return 1
            case .oneWeek: return 7
            case .oneMonth: return 30
            case .threeMonths: return 90
            case .oneYear: return 365
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 股票基本信息
                    StockHeaderSection(stock: stock)
                    
                    // 价格图表
                    StockChartSection(
                        stock: stock,
                        selectedTimeframe: $selectedTimeframe,
                        historicalData: $historicalData
                    )
                    
                    // 关键指标
                    KeyMetricsSection(stock: stock, technicalIndicators: technicalIndicators)
                    
                    // 技术分析
                    TechnicalAnalysisSection(stock: stock, technicalIndicators: technicalIndicators)
                    
                    // 相关新闻
                    RelatedNewsSection(news: relatedNews)
                }
                .padding(.horizontal)
            }
            .navigationTitle(stock.symbol)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("关闭") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: { showingAddToPortfolio = true }) {
                            Label("添加到投资组合", systemImage: "plus.circle")
                        }
                        
                        Button(action: { /* Add to watchlist */ }) {
                            Label("添加到自选股", systemImage: "star")
                        }
                        
                        Button(action: { /* Share */ }) {
                            Label("分享", systemImage: "square.and.arrow.up")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
        .onAppear {
            loadData()
        }
        .sheet(isPresented: $showingAddToPortfolio) {
            AddToPortfolioView(stock: stock)
                .environmentObject(portfolioService)
        }
    }
    
    private func loadData() {
        historicalData = stockDataService.getHistoricalData(for: stock.symbol, days: selectedTimeframe.days)
        technicalIndicators = stockDataService.getTechnicalIndicators(for: stock.symbol)
        relatedNews = stockDataService.getMarketNews(for: stock.symbol)
    }
}

// MARK: - Stock Header Section
struct StockHeaderSection: View {
    let stock: Stock
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(stock.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(stock.symbol)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    if let sector = stock.sector {
                        Text(sector)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("¥\(stock.formattedPrice)")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                HStack(spacing: 8) {
                    Text(stock.formattedChange)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(stock.change >= 0 ? .green : .red)
                    
                    Text(stock.formattedChangePercent)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(stock.change >= 0 ? .green : .red)
                    
                    Spacer()
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Stock Chart Section
struct StockChartSection: View {
    let stock: Stock
    @Binding var selectedTimeframe: StockDetailView.TimeFrame
    @Binding var historicalData: [StockDataPoint]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("价格走势")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                // 时间范围选择器
                HStack(spacing: 4) {
                    ForEach(StockDetailView.TimeFrame.allCases, id: \.self) { timeframe in
                        Button(timeframe.rawValue) {
                            selectedTimeframe = timeframe
                        }
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(selectedTimeframe == timeframe ? .white : .blue)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            selectedTimeframe == timeframe ? Color.blue : Color.clear
                        )
                        .cornerRadius(6)
                    }
                }
            }
            
            // 增强的图表视图
            EnhancedChartView(data: historicalData, stock: stock)
                .frame(height: 300)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Simple Chart View
struct SimpleChartView: View {
    let data: [StockDataPoint]
    let stock: Stock
    
    var body: some View {
        GeometryReader { geometry in
            if data.isEmpty {
                VStack {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.largeTitle)
                        .foregroundColor(.gray)
                    Text("暂无图表数据")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                // 简化的线图
                Path { path in
                    let width = geometry.size.width
                    let height = geometry.size.height
                    
                    guard let minPrice = data.map(\.close).min(),
                          let maxPrice = data.map(\.close).max(),
                          maxPrice > minPrice else { return }
                    
                    let priceRange = maxPrice - minPrice
                    let stepX = width / CGFloat(data.count - 1)
                    
                    for (index, point) in data.enumerated() {
                        let x = CGFloat(index) * stepX
                        let y = height - (CGFloat(point.close - minPrice) / CGFloat(priceRange)) * height
                        
                        if index == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                }
                .stroke(stock.change >= 0 ? Color.green : Color.red, lineWidth: 2)
                .background(
                    LinearGradient(
                        colors: [
                            (stock.change >= 0 ? Color.green : Color.red).opacity(0.3),
                            (stock.change >= 0 ? Color.green : Color.red).opacity(0.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}

// MARK: - Key Metrics Section
struct KeyMetricsSection: View {
    let stock: Stock
    let technicalIndicators: TechnicalIndicators?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("关键指标")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                MetricCard(title: "开盘价", value: stock.open?.formatted(.number.precision(.fractionLength(2))) ?? "N/A")
                MetricCard(title: "最高价", value: stock.dayHigh?.formatted(.number.precision(.fractionLength(2))) ?? "N/A")
                MetricCard(title: "最低价", value: stock.dayLow?.formatted(.number.precision(.fractionLength(2))) ?? "N/A")
                MetricCard(title: "昨收价", value: stock.previousClose?.formatted(.number.precision(.fractionLength(2))) ?? "N/A")
                MetricCard(title: "成交量", value: stock.formattedVolume)
                MetricCard(title: "市值", value: stock.formattedMarketCap)
                MetricCard(title: "市盈率", value: stock.pe?.formatted(.number.precision(.fractionLength(1))) ?? "N/A")
                MetricCard(title: "股息", value: stock.dividend?.formatted(.number.precision(.fractionLength(2))) ?? "N/A")
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Metric Card
struct MetricCard: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}

// MARK: - Technical Analysis Section
struct TechnicalAnalysisSection: View {
    let stock: Stock
    let technicalIndicators: TechnicalIndicators?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("技术指标")
                .font(.headline)
                .fontWeight(.semibold)
            
            if let indicators = technicalIndicators {
                VStack(spacing: 12) {
                    TechnicalIndicatorRow(
                        title: "RSI (14)",
                        value: indicators.rsi?.formatted(.number.precision(.fractionLength(1))) ?? "N/A",
                        description: getRSIDescription(indicators.rsi)
                    )
                    
                    TechnicalIndicatorRow(
                        title: "MACD",
                        value: indicators.macd?.formatted(.number.precision(.fractionLength(2))) ?? "N/A",
                        description: getMACDDescription(indicators.macd)
                    )
                    
                    TechnicalIndicatorRow(
                        title: "SMA (20)",
                        value: indicators.sma20?.formatted(.number.precision(.fractionLength(2))) ?? "N/A",
                        description: getSMADescription(stock.price, indicators.sma20)
                    )
                }
            } else {
                Text("技术指标加载中...")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func getRSIDescription(_ rsi: Double?) -> String {
        guard let rsi = rsi else { return "" }
        if rsi > 70 { return "超买" }
        if rsi < 30 { return "超卖" }
        return "正常"
    }
    
    private func getMACDDescription(_ macd: Double?) -> String {
        guard let macd = macd else { return "" }
        return macd > 0 ? "看涨" : "看跌"
    }
    
    private func getSMADescription(_ price: Double, _ sma: Double?) -> String {
        guard let sma = sma else { return "" }
        return price > sma ? "价格在均线上方" : "价格在均线下方"
    }
}

// MARK: - Technical Indicator Row
struct TechnicalIndicatorRow: View {
    let title: String
    let value: String
    let description: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}

// MARK: - Related News Section
struct RelatedNewsSection: View {
    let news: [MarketNews]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("相关新闻")
                .font(.headline)
                .fontWeight(.semibold)
            
            if news.isEmpty {
                Text("暂无相关新闻")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                ForEach(news.prefix(3)) { newsItem in
                    NewsRowView(news: newsItem)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - News Row View
struct NewsRowView: View {
    let news: MarketNews
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(news.headline)
                .font(.subheadline)
                .fontWeight(.medium)
                .lineLimit(2)
            
            HStack {
                Text(news.source)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text(news.formattedDate)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if let summary = news.summary {
                Text(summary)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}

#Preview {
    StockDetailView(stock: Stock(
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
    ))
    .environmentObject(StockDataService())
    .environmentObject(PortfolioService())
}
