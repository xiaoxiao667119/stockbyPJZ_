//
//  ContentView.swift
//  stockbypzj
//
//  Created by JZ P on 2025/9/16.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var stockDataService = StockDataService()
    @StateObject private var portfolioService = PortfolioService()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // 市场首页
            MarketView()
                .environmentObject(stockDataService)
                .environmentObject(portfolioService)
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("市566场")
                }
                .tag(0)
            
            // 搜索页面
            SearchView()
                .environmentObject(stockDataService)
                .environmentObject(portfolioService)
                .tabItem {
                    Image(systemName: "magnifyingglass")
                    Text("搜索")
                }
                .tag(1)
            
            // 自选股
            WatchlistView()
                .environmentObject(stockDataService)
                .environmentObject(portfolioService)
                .tabItem {
                    Image(systemName: "star")
                    Text("自选")
                }
                .tag(2)
            
            // 投资组合
            PortfolioView()
                .environmentObject(stockDataService)
                .environmentObject(portfolioService)
                .tabItem {
                    Image(systemName: "briefcase")
                    Text("组合")
                }
                .tag(3)
            
            // 投资分析
            PortfolioAnalysisView()
                .environmentObject(portfolioService)
                .tabItem {
                    Image(systemName: "chart.bar.doc.horizontal")
                    Text("分析")
                }
                .tag(4)
            
            // 股票预警
            AlertListView()
                .tabItem {
                    Image(systemName: "bell")
                    Text("预警")
                }
                .tag(5)
            
            // 新闻资讯
            NewsView()
                .environmentObject(stockDataService)
                .tabItem {
                    Image(systemName: "newspaper")
                    Text("资讯")
                }
                .tag(6)
            
            // 设置
            SettingsView()
                .environmentObject(stockDataService)
                .environmentObject(portfolioService)
                .tabItem {
                    Image(systemName: "gear")
                    Text("设置")
                }
                .tag(7)
        }
        .accentColor(.blue)
    }
}

#Preview {
    ContentView()
}
