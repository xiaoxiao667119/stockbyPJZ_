//
//  NewsView.swift
//  stockbypzj
//
//  Created by JZ P on 2025/9/16.
//

import SwiftUI

struct NewsView: View {
    @EnvironmentObject var stockDataService: StockDataService
    @State private var selectedCategory: NewsCategory = .all
    @State private var news: [MarketNews] = []
    @State private var isLoading = false
    
    enum NewsCategory: String, CaseIterable {
        case all = "全部"
        case market = "市场"
        case technology = "科技"
        case finance = "金融"
        case policy = "政策"
        case international = "国际"
        
        var systemImage: String {
            switch self {
            case .all: return "newspaper"
            case .market: return "chart.bar"
            case .technology: return "laptopcomputer"
            case .finance: return "banknote"
            case .policy: return "building.columns"
            case .international: return "globe"
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 分类选择器
                NewsCategorySelector(selectedCategory: $selectedCategory)
                    .padding(.horizontal)
                
                // 新闻列表
                if isLoading {
                    ProgressView("加载中...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(filteredNews) { newsItem in
                                NewsCard(news: newsItem)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top)
                    }
                    .refreshable {
                        loadNews()
                    }
                }
            }
            .navigationTitle("财经资讯")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            loadNews()
        }
        .onChange(of: selectedCategory) { _ in
            loadNews()
        }
    }
    
    private var filteredNews: [MarketNews] {
        // 根据选中的分类过滤新闻
        return news
    }
    
    private func loadNews() {
        isLoading = true
        
        // 模拟网络延迟
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            news = stockDataService.getMarketNews()
            isLoading = false
        }
    }
}

// MARK: - News Category Selector
struct NewsCategorySelector: View {
    @Binding var selectedCategory: NewsView.NewsCategory
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(NewsView.NewsCategory.allCases, id: \.self) { category in
                    CategoryButton(
                        category: category,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }
}

// MARK: - Category Button
struct CategoryButton: View {
    let category: NewsView.NewsCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category.systemImage)
                    .font(.caption)
                
                Text(category.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                isSelected ? Color.blue : Color(.systemGray6)
            )
            .foregroundColor(
                isSelected ? .white : .primary
            )
            .cornerRadius(20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - News Card
struct NewsCard: View {
    let news: MarketNews
    @State private var showingDetail = false
    
    var body: some View {
        Button(action: {
            showingDetail = true
        }) {
            VStack(alignment: .leading, spacing: 12) {
                // 新闻标题
                Text(news.headline)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)
                
                // 新闻摘要
                if let summary = news.summary {
                    Text(summary)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(4)
                }
                
                // 相关股票标签
                if !news.relatedSymbols.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(news.relatedSymbols.prefix(3), id: \.self) { symbol in
                                Text(symbol)
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.blue)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(6)
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                }
                
                // 新闻信息
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "building.2")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(news.source)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(news.formattedDate)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showingDetail) {
            NewsDetailView(news: news)
        }
    }
}

// MARK: - News Detail View
struct NewsDetailView: View {
    let news: MarketNews
    @Environment(\.dismiss) var dismiss
    @Environment(\.openURL) var openURL
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // 新闻标题
                    Text(news.headline)
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.leading)
                    
                    // 新闻信息
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 4) {
                                Image(systemName: "building.2")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Text(news.source)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            HStack(spacing: 4) {
                                Image(systemName: "clock")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Text(news.formattedDate)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            if let url = URL(string: news.url) {
                                openURL(url)
                            }
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "safari")
                                    .font(.caption)
                                
                                Text("查看原文")
                                    .font(.caption)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(15)
                        }
                    }
                    
                    Divider()
                    
                    // 新闻内容
                    if let summary = news.summary {
                        Text(summary)
                            .font(.body)
                            .lineSpacing(4)
                            .multilineTextAlignment(.leading)
                    }
                    
                    // 相关股票
                    if !news.relatedSymbols.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("相关股票")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                                ForEach(news.relatedSymbols, id: \.self) { symbol in
                                    RelatedStockCard(symbol: symbol)
                                }
                            }
                        }
                    }
                    
                    Spacer(minLength: 50)
                }
                .padding()
            }
            .navigationTitle("新闻详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("关闭") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: {
                            // 分享功能
                        }) {
                            Label("分享", systemImage: "square.and.arrow.up")
                        }
                        
                        Button(action: {
                            // 收藏功能
                        }) {
                            Label("收藏", systemImage: "bookmark")
                        }
                        
                        Button(action: {
                            if let url = URL(string: news.url) {
                                openURL(url)
                            }
                        }) {
                            Label("在浏览器中打开", systemImage: "safari")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
    }
}

// MARK: - Related Stock Card
struct RelatedStockCard: View {
    let symbol: String
    @EnvironmentObject var stockDataService: StockDataService
    @State private var selectedStock: Stock?
    
    var body: some View {
        Button(action: {
            selectedStock = stockDataService.getStock(symbol: symbol)
        }) {
            VStack(spacing: 4) {
                Text(symbol)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                if let stock = stockDataService.getStock(symbol: symbol) {
                    Text("¥\(stock.formattedPrice)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(stock.formattedChangePercent)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(stock.change >= 0 ? .green : .red)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(item: $selectedStock) { stock in
            StockDetailView(stock: stock)
                .environmentObject(stockDataService)
                .environmentObject(PortfolioService())
        }
    }
}

// MARK: - Mock Data Extension
extension StockDataService {
    func getMarketNews() -> [MarketNews] {
        return [
            MarketNews(
                headline: "科技股强势反弹，苹果和微软领涨",
                summary: "在最新财报公布后，科技巨头们展现出强劲的盈利能力，推动整个科技板块大幅上涨。苹果公司季度营收超预期，微软云服务业务持续增长。",
                url: "https://example.com/news/tech-rebound",
                source: "财经日报",
                publishedDate: Date().addingTimeInterval(-3600),
                relatedSymbols: ["AAPL", "MSFT", "GOOGL"]
            ),
            MarketNews(
                headline: "新能源汽车销量创历史新高",
                summary: "据最新统计数据显示，本季度新能源汽车销量同比增长45%，特斯拉、蔚来等头部企业表现亮眼。政策支持和技术进步推动行业快速发展。",
                url: "https://example.com/news/ev-sales",
                source: "汽车周刊",
                publishedDate: Date().addingTimeInterval(-7200),
                relatedSymbols: ["TSLA", "NIO"]
            ),
            MarketNews(
                headline: "人工智能芯片需求激增，英伟达业绩超预期",
                summary: "随着AI应用的快速普及，对高性能芯片的需求急剧增长。英伟达最新财报显示，数据中心业务营收创历史新高，股价应声大涨。",
                url: "https://example.com/news/nvidia-earnings",
                source: "科技前沿",
                publishedDate: Date().addingTimeInterval(-10800),
                relatedSymbols: ["NVDA", "AMD"]
            ),
            MarketNews(
                headline: "美联储暗示可能调整利率政策",
                summary: "在最新的货币政策会议上，美联储官员表示将密切关注通胀数据和就业市场表现，不排除在未来几个月内调整利率的可能性。",
                url: "https://example.com/news/fed-policy",
                source: "金融时报",
                publishedDate: Date().addingTimeInterval(-14400),
                relatedSymbols: ["SPY", "QQQ"]
            ),
            MarketNews(
                headline: "电商巨头财报季表现分化",
                summary: "亚马逊云服务业务增长强劲，但零售业务面临压力。阿里巴巴在国际市场拓展方面取得进展，但国内竞争加剧影响利润率。",
                url: "https://example.com/news/ecommerce-earnings",
                source: "商业观察",
                publishedDate: Date().addingTimeInterval(-18000),
                relatedSymbols: ["AMZN"]
            ),
            MarketNews(
                headline: "生物医药板块获政策利好",
                summary: "国家发改委发布新版医药产业发展规划，重点支持创新药研发和生产。多家生物医药公司有望受益于政策红利。",
                url: "https://example.com/news/biotech-policy",
                source: "医药资讯",
                publishedDate: Date().addingTimeInterval(-21600),
                relatedSymbols: ["JNJ", "PFE"]
            )
        ]
    }
}

#Preview {
    NewsView()
        .environmentObject(StockDataService())
}
