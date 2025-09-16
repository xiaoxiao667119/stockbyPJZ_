//
//  StockAlert.swift
//  stockbypzj
//
//  Created by JZ P on 2025/9/16.
//

import Foundation
import SwiftUI
import UserNotifications

// MARK: - Stock Alert Model
struct StockAlert: Identifiable, Codable {
    let id = UUID()
    let stockSymbol: String
    let stockName: String
    let alertType: AlertType
    let targetPrice: Double?
    let targetPercent: Double?
    let isEnabled: Bool
    let createdDate: Date
    let lastTriggeredDate: Date?
    
    enum AlertType: String, CaseIterable, Codable {
        case priceAbove = "价格突破"
        case priceBelow = "价格跌破"
        case percentGain = "涨幅达到"
        case percentLoss = "跌幅达到"
        case volumeSpike = "成交量激增"
        case technicalSignal = "技术信号"
        
        var systemImage: String {
            switch self {
            case .priceAbove: return "arrow.up.circle"
            case .priceBelow: return "arrow.down.circle"
            case .percentGain: return "arrow.up.right.circle"
            case .percentLoss: return "arrow.down.right.circle"
            case .volumeSpike: return "chart.bar.fill"
            case .technicalSignal: return "waveform.path.ecg"
            }
        }
        
        var description: String {
            switch self {
            case .priceAbove: return "当股价突破目标价格时提醒"
            case .priceBelow: return "当股价跌破目标价格时提醒"
            case .percentGain: return "当涨幅达到目标百分比时提醒"
            case .percentLoss: return "当跌幅达到目标百分比时提醒"
            case .volumeSpike: return "当成交量异常放大时提醒"
            case .technicalSignal: return "当出现技术信号时提醒"
            }
        }
    }
    
    var formattedTarget: String {
        switch alertType {
        case .priceAbove, .priceBelow:
            return targetPrice != nil ? "¥\(String(format: "%.2f", targetPrice!))" : "未设置"
        case .percentGain, .percentLoss:
            return targetPercent != nil ? "\(String(format: "%.1f", targetPercent!))%" : "未设置"
        case .volumeSpike, .technicalSignal:
            return "自动检测"
        }
    }
    
    var statusText: String {
        if !isEnabled {
            return "已禁用"
        } else if lastTriggeredDate != nil {
            return "已触发"
        } else {
            return "监控中"
        }
    }
    
    var statusColor: String {
        if !isEnabled {
            return "gray"
        } else if lastTriggeredDate != nil {
            return "orange"
        } else {
            return "green"
        }
    }
}

// MARK: - Stock Alert Service
@MainActor
class StockAlertService: ObservableObject {
    @Published var alerts: [StockAlert] = []
    @Published var isNotificationEnabled = false
    
    private let userDefaults = UserDefaults.standard
    private let alertsKey = "stock_alerts"
    private let notificationKey = "notifications_enabled"
    
    init() {
        loadAlerts()
        checkNotificationPermission()
    }
    
    // MARK: - Alert Management
    func addAlert(_ alert: StockAlert) {
        alerts.append(alert)
        saveAlerts()
        scheduleNotification(for: alert)
    }
    
    func updateAlert(_ alert: StockAlert) {
        if let index = alerts.firstIndex(where: { $0.id == alert.id }) {
            alerts[index] = alert
            saveAlerts()
            scheduleNotification(for: alert)
        }
    }
    
    func deleteAlert(_ alert: StockAlert) {
        alerts.removeAll { $0.id == alert.id }
        saveAlerts()
        cancelNotification(for: alert)
    }
    
    func toggleAlert(_ alert: StockAlert) {
        if let index = alerts.firstIndex(where: { $0.id == alert.id }) {
            alerts[index] = StockAlert(
                stockSymbol: alert.stockSymbol,
                stockName: alert.stockName,
                alertType: alert.alertType,
                targetPrice: alert.targetPrice,
                targetPercent: alert.targetPercent,
                isEnabled: !alert.isEnabled,
                createdDate: alert.createdDate,
                lastTriggeredDate: alert.lastTriggeredDate
            )
            saveAlerts()
            
            if alerts[index].isEnabled {
                scheduleNotification(for: alerts[index])
            } else {
                cancelNotification(for: alerts[index])
            }
        }
    }
    
    // MARK: - Alert Checking
    func checkAlerts(for stock: Stock) {
        let stockAlerts = alerts.filter { 
            $0.stockSymbol == stock.symbol && $0.isEnabled 
        }
        
        for alert in stockAlerts {
            if shouldTriggerAlert(alert: alert, stock: stock) {
                triggerAlert(alert, stock: stock)
            }
        }
    }
    
    private func shouldTriggerAlert(alert: StockAlert, stock: Stock) -> Bool {
        switch alert.alertType {
        case .priceAbove:
            guard let targetPrice = alert.targetPrice else { return false }
            return stock.price >= targetPrice
        case .priceBelow:
            guard let targetPrice = alert.targetPrice else { return false }
            return stock.price <= targetPrice
        case .percentGain:
            guard let targetPercent = alert.targetPercent else { return false }
            return stock.changePercent >= targetPercent
        case .percentLoss:
            guard let targetPercent = alert.targetPercent else { return false }
            return stock.changePercent <= -targetPercent
        case .volumeSpike:
            // 简化的成交量激增检测
            return stock.volume > 10_000_000 // 超过1000万成交量
        case .technicalSignal:
            // 简化的技术信号检测
            return stock.changePercent > 5 || stock.changePercent < -5 // 涨跌幅超过5%
        }
    }
    
    private func triggerAlert(_ alert: StockAlert, stock: Stock) {
        // 更新触发时间
        if let index = alerts.firstIndex(where: { $0.id == alert.id }) {
            alerts[index] = StockAlert(
                stockSymbol: alert.stockSymbol,
                stockName: alert.stockName,
                alertType: alert.alertType,
                targetPrice: alert.targetPrice,
                targetPercent: alert.targetPercent,
                isEnabled: alert.isEnabled,
                createdDate: alert.createdDate,
                lastTriggeredDate: Date()
            )
            saveAlerts()
        }
        
        // 发送通知
        sendNotification(for: alert, stock: stock)
    }
    
    // MARK: - Notifications
    private func checkNotificationPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isNotificationEnabled = settings.authorizationStatus == .authorized
            }
        }
    }
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                self.isNotificationEnabled = granted
            }
        }
    }
    
    private func scheduleNotification(for alert: StockAlert) {
        guard isNotificationEnabled else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "股票预警"
        content.body = "\(alert.stockName)(\(alert.stockSymbol)) 触发预警"
        content.sound = .default
        
        let request = UNNotificationRequest(
            identifier: alert.id.uuidString,
            content: content,
            trigger: nil // 立即触发，实际应用中应该设置合适的触发条件
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    private func cancelNotification(for alert: StockAlert) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [alert.id.uuidString])
    }
    
    private func sendNotification(for alert: StockAlert, stock: Stock) {
        guard isNotificationEnabled else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "🚨 股票预警触发"
        
        let message = getAlertMessage(for: alert, stock: stock)
        content.body = message
        content.sound = .default
        content.badge = 1
        
        let request = UNNotificationRequest(
            identifier: "\(alert.id.uuidString)_\(Date().timeIntervalSince1970)",
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    private func getAlertMessage(for alert: StockAlert, stock: Stock) -> String {
        switch alert.alertType {
        case .priceAbove:
            return "\(alert.stockName) 股价突破 ¥\(String(format: "%.2f", alert.targetPrice ?? 0))，当前价格 ¥\(String(format: "%.2f", stock.price))"
        case .priceBelow:
            return "\(alert.stockName) 股价跌破 ¥\(String(format: "%.2f", alert.targetPrice ?? 0))，当前价格 ¥\(String(format: "%.2f", stock.price))"
        case .percentGain:
            return "\(alert.stockName) 涨幅达到 \(String(format: "%.1f", alert.targetPercent ?? 0))%，当前涨幅 \(String(format: "%.1f", stock.changePercent))%"
        case .percentLoss:
            return "\(alert.stockName) 跌幅达到 \(String(format: "%.1f", alert.targetPercent ?? 0))%，当前跌幅 \(String(format: "%.1f", abs(stock.changePercent)))%"
        case .volumeSpike:
            return "\(alert.stockName) 成交量异常放大，当前成交量 \(stock.formattedVolume)"
        case .technicalSignal:
            return "\(alert.stockName) 出现技术信号，当前价格 ¥\(String(format: "%.2f", stock.price))"
        }
    }
    
    // MARK: - Data Persistence
    private func saveAlerts() {
        if let data = try? JSONEncoder().encode(alerts) {
            userDefaults.set(data, forKey: alertsKey)
        }
    }
    
    private func loadAlerts() {
        if let data = userDefaults.data(forKey: alertsKey),
           let loadedAlerts = try? JSONDecoder().decode([StockAlert].self, from: data) {
            alerts = loadedAlerts
        }
    }
    
    // MARK: - Statistics
    var totalAlerts: Int {
        alerts.count
    }
    
    var activeAlerts: Int {
        alerts.filter { $0.isEnabled }.count
    }
    
    var triggeredAlerts: Int {
        alerts.filter { $0.lastTriggeredDate != nil }.count
    }
    
    var alertsByType: [StockAlert.AlertType: Int] {
        var counts: [StockAlert.AlertType: Int] = [:]
        for alert in alerts {
            counts[alert.alertType, default: 0] += 1
        }
        return counts
    }
}

// MARK: - Alert Creation View
struct CreateAlertView: View {
    let stock: Stock
    @EnvironmentObject var alertService: StockAlertService
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedAlertType: StockAlert.AlertType = .priceAbove
    @State private var targetPrice = ""
    @State private var targetPercent = ""
    @State private var isEnabled = true
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("股票信息")) {
                    HStack {
                        Text(stock.symbol)
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Spacer()
                        
                        Text(stock.name)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("当前价格")
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text("¥\(stock.formattedPrice)")
                            .fontWeight(.medium)
                    }
                }
                
                Section(header: Text("预警类型")) {
                    Picker("预警类型", selection: $selectedAlertType) {
                        ForEach(StockAlert.AlertType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.systemImage)
                                Text(type.rawValue)
                            }
                            .tag(type)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    
                    Text(selectedAlertType.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Section(header: Text("预警条件")) {
                    switch selectedAlertType {
                    case .priceAbove, .priceBelow:
                        HStack {
                            Text("目标价格")
                            Spacer()
                            TextField("输入价格", text: $targetPrice)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                        }
                    case .percentGain, .percentLoss:
                        HStack {
                            Text("目标百分比")
                            Spacer()
                            TextField("输入百分比", text: $targetPercent)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                        }
                    case .volumeSpike, .technicalSignal:
                        Text("系统将自动检测相关信号")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                Section(header: Text("设置")) {
                    Toggle("启用预警", isOn: $isEnabled)
                }
            }
            .navigationTitle("创建预警")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("创建") {
                        createAlert()
                    }
                    .disabled(!canCreateAlert)
                }
            }
        }
    }
    
    private var canCreateAlert: Bool {
        switch selectedAlertType {
        case .priceAbove, .priceBelow:
            return !targetPrice.isEmpty && Double(targetPrice) != nil
        case .percentGain, .percentLoss:
            return !targetPercent.isEmpty && Double(targetPercent) != nil
        case .volumeSpike, .technicalSignal:
            return true
        }
    }
    
    private func createAlert() {
        let alert = StockAlert(
            stockSymbol: stock.symbol,
            stockName: stock.name,
            alertType: selectedAlertType,
            targetPrice: Double(targetPrice),
            targetPercent: Double(targetPercent),
            isEnabled: isEnabled,
            createdDate: Date(),
            lastTriggeredDate: nil
        )
        
        alertService.addAlert(alert)
        dismiss()
    }
}

// MARK: - Alert List View
struct AlertListView: View {
    @StateObject private var alertService = StockAlertService()
    @State private var showingCreateAlert = false
    @State private var selectedStock: Stock?
    
    var body: some View {
        NavigationView {
            VStack {
                if alertService.alerts.isEmpty {
                    EmptyAlertsView(showingCreateAlert: $showingCreateAlert)
                } else {
                    List {
                        ForEach(alertService.alerts) { alert in
                            AlertRowView(alert: alert) {
                                alertService.toggleAlert(alert)
                            } onDelete: {
                                alertService.deleteAlert(alert)
                            }
                        }
                    }
                    .refreshable {
                        // 刷新预警状态
                    }
                }
            }
            .navigationTitle("股票预警")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingCreateAlert = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateAlert) {
                if let stock = selectedStock {
                    CreateAlertView(stock: stock)
                        .environmentObject(alertService)
                } else {
                    Text("请先选择股票")
                }
            }
        }
    }
}

// MARK: - Empty Alerts View
struct EmptyAlertsView: View {
    @Binding var showingCreateAlert: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "bell")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("还没有股票预警")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("设置价格预警，及时掌握股票动态")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: {
                showingCreateAlert = true
            }) {
                Text("创建预警")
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

// MARK: - Alert Row View
struct AlertRowView: View {
    let alert: StockAlert
    let onToggle: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: alert.alertType.systemImage)
                        .foregroundColor(.blue)
                    
                    Text(alert.stockSymbol)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    Text(alert.statusText)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(Color(alert.statusColor))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color(alert.statusColor).opacity(0.1))
                        .cornerRadius(4)
                }
                
                Text(alert.stockName)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack {
                    Text(alert.alertType.rawValue)
                        .font(.caption)
                        .fontWeight(.medium)
                    
                    Text(alert.formattedTarget)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    if let triggeredDate = alert.lastTriggeredDate {
                        Text("触发于 \(triggeredDate.formatted(.dateTime.hour().minute()))")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
            
            Spacer()
            
            Toggle("", isOn: .constant(alert.isEnabled))
                .onChange(of: alert.isEnabled) { _ in
                    onToggle()
                }
        }
        .padding(.vertical, 4)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button("删除", role: .destructive) {
                onDelete()
            }
        }
    }
}

#Preview {
    AlertListView()
        .environmentObject(StockAlertService())
}
