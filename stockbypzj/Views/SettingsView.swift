//
//  SettingsView.swift
//  stockbypzj
//
//  Created by JZ P on 2025/9/16.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var stockDataService: StockDataService
    @EnvironmentObject var portfolioService: PortfolioService
    @StateObject private var alertService = StockAlertService()
    
    @State private var showingAbout = false
    @State private var showingDataManagement = false
    @State private var showingNotificationSettings = false
    
    var body: some View {
        NavigationView {
            List {
                // 用户信息
                UserProfileSection()
                
                // 数据设置
                DataSettingsSection(showingDataManagement: $showingDataManagement)
                
                // 通知设置
                NotificationSettingsSection(
                    alertService: alertService,
                    showingNotificationSettings: $showingNotificationSettings
                )
                
                // 显示设置
                DisplaySettingsSection()
                
                // 投资设置
                InvestmentSettingsSection()
                
                // 关于应用
                AboutSection(showingAbout: $showingAbout)
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingAbout) {
                AboutView()
            }
            .sheet(isPresented: $showingDataManagement) {
                DataManagementView()
                    .environmentObject(stockDataService)
                    .environmentObject(portfolioService)
            }
            .sheet(isPresented: $showingNotificationSettings) {
                NotificationSettingsView()
                    .environmentObject(alertService)
            }
        }
    }
}

// MARK: - User Profile Section
struct UserProfileSection: View {
    var body: some View {
        Section {
            HStack {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("投资者")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text("免费版用户")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("已使用 15 天")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button("升级") {
                    // 升级功能
                }
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .padding(.vertical, 8)
        }
    }
}

// MARK: - Data Settings Section
struct DataSettingsSection: View {
    @Binding var showingDataManagement: Bool
    
    var body: some View {
        Section(header: Text("数据管理")) {
            SettingsRow(
                icon: "icloud.and.arrow.up",
                title: "数据备份",
                subtitle: "备份到iCloud",
                action: { showingDataManagement = true }
            )
            
            SettingsRow(
                icon: "icloud.and.arrow.down",
                title: "数据恢复",
                subtitle: "从iCloud恢复",
                action: { showingDataManagement = true }
            )
            
            SettingsRow(
                icon: "trash",
                title: "清除缓存",
                subtitle: "释放存储空间",
                action: { clearCache() }
            )
            
            SettingsRow(
                icon: "square.and.arrow.up",
                title: "导出数据",
                subtitle: "导出为CSV",
                action: { exportData() }
            )
        }
    }
    
    private func clearCache() {
        // 清除缓存逻辑
    }
    
    private func exportData() {
        // 导出数据逻辑
    }
}

// MARK: - Notification Settings Section
struct NotificationSettingsSection: View {
    @ObservedObject var alertService: StockAlertService
    @Binding var showingNotificationSettings: Bool
    
    var body: some View {
        Section(header: Text("通知设置")) {
            SettingsRow(
                icon: "bell",
                title: "推送通知",
                subtitle: alertService.isNotificationEnabled ? "已启用" : "未启用",
                action: { showingNotificationSettings = true }
            )
            
            SettingsRow(
                icon: "bell.badge",
                title: "预警通知",
                subtitle: "\(alertService.activeAlerts) 个活跃预警",
                action: { showingNotificationSettings = true }
            )
            
            SettingsRow(
                icon: "clock",
                title: "通知时间",
                subtitle: "交易时间 9:00-15:00",
                action: { showingNotificationSettings = true }
            )
        }
    }
}

// MARK: - Display Settings Section
struct DisplaySettingsSection: View {
    @AppStorage("theme") private var selectedTheme = "system"
    @AppStorage("currency") private var selectedCurrency = "CNY"
    @AppStorage("numberFormat") private var numberFormat = "decimal"
    
    var body: some View {
        Section(header: Text("显示设置")) {
            NavigationLink(destination: ThemeSelectionView(selectedTheme: $selectedTheme)) {
                SettingsRow(
                    icon: "paintbrush",
                    title: "主题",
                    subtitle: getThemeName(selectedTheme),
                    showChevron: true
                )
            }
            
            NavigationLink(destination: CurrencySelectionView(selectedCurrency: $selectedCurrency)) {
                SettingsRow(
                    icon: "yensign.circle",
                    title: "货币",
                    subtitle: getCurrencyName(selectedCurrency),
                    showChevron: true
                )
            }
            
            NavigationLink(destination: NumberFormatView(numberFormat: $numberFormat)) {
                SettingsRow(
                    icon: "number",
                    title: "数字格式",
                    subtitle: getNumberFormatName(numberFormat),
                    showChevron: true
                )
            }
        }
    }
    
    private func getThemeName(_ theme: String) -> String {
        switch theme {
        case "light": return "浅色"
        case "dark": return "深色"
        case "system": return "跟随系统"
        default: return "跟随系统"
        }
    }
    
    private func getCurrencyName(_ currency: String) -> String {
        switch currency {
        case "CNY": return "人民币 (¥)"
        case "USD": return "美元 ($)"
        case "HKD": return "港币 (HK$)"
        default: return "人民币 (¥)"
        }
    }
    
    private func getNumberFormatName(_ format: String) -> String {
        switch format {
        case "decimal": return "小数 (123.45)"
        case "integer": return "整数 (123)"
        case "percentage": return "百分比 (12.34%)"
        default: return "小数 (123.45)"
        }
    }
}

// MARK: - Investment Settings Section
struct InvestmentSettingsSection: View {
    @AppStorage("riskTolerance") private var riskTolerance = "medium"
    @AppStorage("investmentGoal") private var investmentGoal = "growth"
    @AppStorage("autoRefresh") private var autoRefresh = true
    
    var body: some View {
        Section(header: Text("投资设置")) {
            NavigationLink(destination: RiskToleranceView(riskTolerance: $riskTolerance)) {
                SettingsRow(
                    icon: "shield",
                    title: "风险偏好",
                    subtitle: getRiskToleranceName(riskTolerance),
                    showChevron: true
                )
            }
            
            NavigationLink(destination: InvestmentGoalView(investmentGoal: $investmentGoal)) {
                SettingsRow(
                    icon: "target",
                    title: "投资目标",
                    subtitle: getInvestmentGoalName(investmentGoal),
                    showChevron: true
                )
            }
            
            SettingsRow(
                icon: "arrow.clockwise",
                title: "自动刷新",
                subtitle: autoRefresh ? "已启用" : "已禁用",
                action: { autoRefresh.toggle() }
            )
        }
    }
    
    private func getRiskToleranceName(_ risk: String) -> String {
        switch risk {
        case "low": return "保守型"
        case "medium": return "平衡型"
        case "high": return "激进型"
        default: return "平衡型"
        }
    }
    
    private func getInvestmentGoalName(_ goal: String) -> String {
        switch goal {
        case "preservation": return "保值"
        case "income": return "收益"
        case "growth": return "增长"
        case "speculation": return "投机"
        default: return "增长"
        }
    }
}

// MARK: - About Section
struct AboutSection: View {
    @Binding var showingAbout: Bool
    
    var body: some View {
        Section(header: Text("关于")) {
            SettingsRow(
                icon: "info.circle",
                title: "关于应用",
                subtitle: "版本 1.0.0",
                action: { showingAbout = true }
            )
            
            SettingsRow(
                icon: "star",
                title: "评价应用",
                subtitle: "在App Store评分",
                action: { rateApp() }
            )
            
            SettingsRow(
                icon: "envelope",
                title: "意见反馈",
                subtitle: "发送建议",
                action: { sendFeedback() }
            )
            
            SettingsRow(
                icon: "questionmark.circle",
                title: "帮助中心",
                subtitle: "常见问题",
                action: { showHelp() }
            )
        }
    }
    
    private func rateApp() {
        // 跳转到App Store评分
    }
    
    private func sendFeedback() {
        // 发送反馈
    }
    
    private func showHelp() {
        // 显示帮助
    }
}

// MARK: - Settings Row
struct SettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let showChevron: Bool
    let action: (() -> Void)?
    
    init(icon: String, title: String, subtitle: String, showChevron: Bool = false, action: (() -> Void)? = nil) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.showChevron = showChevron
        self.action = action
    }
    
    var body: some View {
        Button(action: action ?? {}) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if showChevron {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - About View
struct AboutView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // 应用图标
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    VStack(spacing: 8) {
                        Text("股票分析")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("版本 1.0.0")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    VStack(spacing: 16) {
                        Text("专业的股票分析与投资管理工具")
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                        
                        Text("功能特色")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            FeatureRow(icon: "chart.bar", title: "实时行情", description: "获取最新股票价格和交易数据")
                            FeatureRow(icon: "chart.line.uptrend.xyaxis", title: "技术分析", description: "专业的技术指标和图表分析")
                            FeatureRow(icon: "briefcase", title: "投资组合", description: "管理持仓，跟踪投资收益")
                            FeatureRow(icon: "bell", title: "智能预警", description: "价格预警和技术信号提醒")
                            FeatureRow(icon: "newspaper", title: "财经资讯", description: "最新市场动态和新闻")
                        }
                    }
                    
                    VStack(spacing: 8) {
                        Text("© 2025 股票分析")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("保留所有权利")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
            }
            .navigationTitle("关于")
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

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

// MARK: - Data Management View
struct DataManagementView: View {
    @EnvironmentObject var stockDataService: StockDataService
    @EnvironmentObject var portfolioService: PortfolioService
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("数据统计")) {
                    DataStatRow(title: "自选股", count: 4, unit: "只")
                    DataStatRow(title: "投资组合", count: portfolioService.positions.count, unit: "只")
                    DataStatRow(title: "预警设置", count: 0, unit: "个")
                    DataStatRow(title: "缓存数据", count: 0, unit: "MB")
                }
                
                Section(header: Text("数据操作")) {
                    Button("备份到iCloud") {
                        // 备份逻辑
                    }
                    .foregroundColor(.blue)
                    
                    Button("从iCloud恢复") {
                        // 恢复逻辑
                    }
                    .foregroundColor(.blue)
                    
                    Button("导出数据") {
                        // 导出逻辑
                    }
                    .foregroundColor(.blue)
                    
                    Button("清除所有数据") {
                        // 清除逻辑
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("数据管理")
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

// MARK: - Data Stat Row
struct DataStatRow: View {
    let title: String
    let count: Int
    let unit: String
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text("\(count) \(unit)")
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Notification Settings View
struct NotificationSettingsView: View {
    @EnvironmentObject var alertService: StockAlertService
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("通知权限")) {
                    HStack {
                        Text("推送通知")
                        Spacer()
                        if alertService.isNotificationEnabled {
                            Text("已启用")
                                .foregroundColor(.green)
                        } else {
                            Button("启用") {
                                alertService.requestNotificationPermission()
                            }
                            .foregroundColor(.blue)
                        }
                    }
                }
                
                Section(header: Text("预警统计")) {
                    HStack {
                        Text("总预警数")
                        Spacer()
                        Text("\(alertService.totalAlerts)")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("活跃预警")
                        Spacer()
                        Text("\(alertService.activeAlerts)")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("已触发预警")
                        Spacer()
                        Text("\(alertService.triggeredAlerts)")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section(header: Text("通知时间")) {
                    Text("交易时间: 9:00 - 15:00")
                        .foregroundColor(.secondary)
                    Text("非交易时间: 仅重要预警")
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("通知设置")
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

// MARK: - Theme Selection View
struct ThemeSelectionView: View {
    @Binding var selectedTheme: String
    
    var body: some View {
        List {
            ThemeOption(title: "跟随系统", value: "system", selectedTheme: $selectedTheme)
            ThemeOption(title: "浅色模式", value: "light", selectedTheme: $selectedTheme)
            ThemeOption(title: "深色模式", value: "dark", selectedTheme: $selectedTheme)
        }
        .navigationTitle("主题设置")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Theme Option
struct ThemeOption: View {
    let title: String
    let value: String
    @Binding var selectedTheme: String
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            if selectedTheme == value {
                Image(systemName: "checkmark")
                    .foregroundColor(.blue)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            selectedTheme = value
        }
    }
}

// MARK: - Currency Selection View
struct CurrencySelectionView: View {
    @Binding var selectedCurrency: String
    
    var body: some View {
        List {
            CurrencyOption(title: "人民币 (¥)", value: "CNY", selectedCurrency: $selectedCurrency)
            CurrencyOption(title: "美元 ($)", value: "USD", selectedCurrency: $selectedCurrency)
            CurrencyOption(title: "港币 (HK$)", value: "HKD", selectedCurrency: $selectedCurrency)
        }
        .navigationTitle("货币设置")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Currency Option
struct CurrencyOption: View {
    let title: String
    let value: String
    @Binding var selectedCurrency: String
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            if selectedCurrency == value {
                Image(systemName: "checkmark")
                    .foregroundColor(.blue)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            selectedCurrency = value
        }
    }
}

// MARK: - Number Format View
struct NumberFormatView: View {
    @Binding var numberFormat: String
    
    var body: some View {
        List {
            NumberFormatOption(title: "小数 (123.45)", value: "decimal", numberFormat: $numberFormat)
            NumberFormatOption(title: "整数 (123)", value: "integer", numberFormat: $numberFormat)
            NumberFormatOption(title: "百分比 (12.34%)", value: "percentage", numberFormat: $numberFormat)
        }
        .navigationTitle("数字格式")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Number Format Option
struct NumberFormatOption: View {
    let title: String
    let value: String
    @Binding var numberFormat: String
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            if numberFormat == value {
                Image(systemName: "checkmark")
                    .foregroundColor(.blue)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            numberFormat = value
        }
    }
}

// MARK: - Risk Tolerance View
struct RiskToleranceView: View {
    @Binding var riskTolerance: String
    
    var body: some View {
        List {
            RiskOption(title: "保守型", description: "低风险，稳定收益", value: "low", riskTolerance: $riskTolerance)
            RiskOption(title: "平衡型", description: "中等风险，平衡收益", value: "medium", riskTolerance: $riskTolerance)
            RiskOption(title: "激进型", description: "高风险，高收益", value: "high", riskTolerance: $riskTolerance)
        }
        .navigationTitle("风险偏好")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Risk Option
struct RiskOption: View {
    let title: String
    let description: String
    let value: String
    @Binding var riskTolerance: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                if riskTolerance == value {
                    Image(systemName: "checkmark")
                        .foregroundColor(.blue)
                }
            }
            
            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            riskTolerance = value
        }
    }
}

// MARK: - Investment Goal View
struct InvestmentGoalView: View {
    @Binding var investmentGoal: String
    
    var body: some View {
        List {
            InvestmentGoalOption(title: "保值", description: "保持资产价值", value: "preservation", investmentGoal: $investmentGoal)
            InvestmentGoalOption(title: "收益", description: "获得稳定收益", value: "income", investmentGoal: $investmentGoal)
            InvestmentGoalOption(title: "增长", description: "追求资产增长", value: "growth", investmentGoal: $investmentGoal)
            InvestmentGoalOption(title: "投机", description: "短期投机交易", value: "speculation", investmentGoal: $investmentGoal)
        }
        .navigationTitle("投资目标")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Investment Goal Option
struct InvestmentGoalOption: View {
    let title: String
    let description: String
    let value: String
    @Binding var investmentGoal: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                if investmentGoal == value {
                    Image(systemName: "checkmark")
                        .foregroundColor(.blue)
                }
            }
            
            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            investmentGoal = value
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(StockDataService())
        .environmentObject(PortfolioService())
}

