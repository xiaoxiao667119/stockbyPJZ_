//
//  PortfolioAnalysis.swift
//  stockbypzj
//
//  Created by JZ P on 2025/9/16.
//

import SwiftUI

// MARK: - Portfolio Analysis Service
@MainActor
class PortfolioAnalysisService: ObservableObject {
    @Published var analysis: PortfolioAnalysis?
    @Published var riskMetrics: RiskMetrics?
    @Published var performanceMetrics: PerformanceMetrics?
    
    func analyzePortfolio(_ positions: [PortfolioPosition]) {
        guard !positions.isEmpty else {
            analysis = nil
            riskMetrics = nil
            performanceMetrics = nil
            return
        }
        
        analysis = calculatePortfolioAnalysis(positions)
        riskMetrics = calculateRiskMetrics(positions)
        performanceMetrics = calculatePerformanceMetrics(positions)
    }
    
    private func calculatePortfolioAnalysis(_ positions: [PortfolioPosition]) -> PortfolioAnalysis {
        let totalValue = positions.reduce(0) { $0 + $1.currentValue }
        let totalCost = positions.reduce(0) { $0 + $1.totalCost }
        let totalGainLoss = totalValue - totalCost
        let totalGainLossPercent = totalCost > 0 ? (totalGainLoss / totalCost) * 100 : 0
        
        // 计算各行业分布
        var sectorDistribution: [String: Double] = [:]
        for position in positions {
            if let sector = position.stock.sector {
                sectorDistribution[sector, default: 0] += position.currentValue
            }
        }
        
        // 计算各股票权重
        var stockWeights: [String: Double] = [:]
        for position in positions {
            stockWeights[position.stock.symbol] = position.currentValue / totalValue
        }
        
        // 计算集中度
        let maxWeight = stockWeights.values.max() ?? 0
        let concentrationRisk = maxWeight > 0.3 ? "高" : maxWeight > 0.2 ? "中" : "低"
        
        return PortfolioAnalysis(
            totalValue: totalValue,
            totalCost: totalCost,
            totalGainLoss: totalGainLoss,
            totalGainLossPercent: totalGainLossPercent,
            sectorDistribution: sectorDistribution,
            stockWeights: stockWeights,
            concentrationRisk: concentrationRisk,
            diversificationScore: calculateDiversificationScore(sectorDistribution, stockWeights)
        )
    }
    
    private func calculateRiskMetrics(_ positions: [PortfolioPosition]) -> RiskMetrics {
        let totalValue = positions.reduce(0) { $0 + $1.currentValue }
        
        // 计算波动率（简化版）
        let returns = positions.map { $0.gainLossPercent }
        let avgReturn = returns.reduce(0, +) / Double(returns.count)
        let squaredDeviations = returns.map { pow($0 - avgReturn, 2) }
        let variance = squaredDeviations.reduce(0, +) / Double(returns.count)
        let volatility = sqrt(variance)
        
        // 计算最大回撤（简化版）
        let maxDrawdown = calculateMaxDrawdown(positions)
        
        // 计算夏普比率（简化版）
        let riskFreeRate = 3.0 // 假设无风险利率3%
        let sharpeRatio = (avgReturn - riskFreeRate) / volatility
        
        // 计算VaR（简化版）
        let var95 = calculateVaR(returns, confidence: 0.95)
        
        return RiskMetrics(
            volatility: volatility,
            maxDrawdown: maxDrawdown,
            sharpeRatio: sharpeRatio,
            var95: var95,
            beta: calculateBeta(positions),
            riskLevel: determineRiskLevel(volatility, maxDrawdown)
        )
    }
    
    private func calculatePerformanceMetrics(_ positions: [PortfolioPosition]) -> PerformanceMetrics {
        let totalValue = positions.reduce(0) { $0 + $1.currentValue }
        let totalCost = positions.reduce(0) { $0 + $1.totalCost }
        
        // 计算年化收益率（简化版）
        let totalReturn = (totalValue - totalCost) / totalCost
        let daysHeld = positions.map { Calendar.current.dateComponents([.day], from: $0.purchaseDate, to: Date()).day ?? 1 }.min() ?? 1
        let annualizedReturn = pow(1 + totalReturn, 365.0 / Double(daysHeld)) - 1
        
        // 计算胜率
        let winningPositions = positions.filter { $0.gainLoss > 0 }.count
        let winRate = Double(winningPositions) / Double(positions.count) * 100
        
        // 计算平均收益
        let avgGainLoss = positions.map { $0.gainLoss }.reduce(0, +) / Double(positions.count)
        
        // 计算最佳和最差表现
        let bestPerformer = positions.max { $0.gainLossPercent < $1.gainLossPercent }
        let worstPerformer = positions.min { $0.gainLossPercent < $1.gainLossPercent }
        
        return PerformanceMetrics(
            annualizedReturn: annualizedReturn,
            winRate: winRate,
            avgGainLoss: avgGainLoss,
            bestPerformer: bestPerformer?.stock.symbol ?? "N/A",
            worstPerformer: worstPerformer?.stock.symbol ?? "N/A",
            totalTrades: positions.count,
            performanceGrade: calculatePerformanceGrade(annualizedReturn, winRate)
        )
    }
    
    private func calculateDiversificationScore(_ sectorDistribution: [String: Double], _ stockWeights: [String: Double]) -> Double {
        let sectorCount = Double(sectorDistribution.count)
        let stockCount = Double(stockWeights.count)
        
        // 简化的多样化评分
        let sectorScore = min(sectorCount / 5.0, 1.0) // 最多5个行业得满分
        let stockScore = min(stockCount / 10.0, 1.0) // 最多10只股票得满分
        
        return (sectorScore + stockScore) / 2.0
    }
    
    private func calculateMaxDrawdown(_ positions: [PortfolioPosition]) -> Double {
        // 简化的最大回撤计算
        let returns = positions.map { $0.gainLossPercent }
        var maxDrawdown = 0.0
        var peak = 0.0
        
        for returnValue in returns {
            if returnValue > peak {
                peak = returnValue
            }
            let drawdown = peak - returnValue
            if drawdown > maxDrawdown {
                maxDrawdown = drawdown
            }
        }
        
        return maxDrawdown
    }
    
    private func calculateVaR(_ returns: [Double], confidence: Double) -> Double {
        let sortedReturns = returns.sorted()
        let index = Int((1 - confidence) * Double(sortedReturns.count))
        return sortedReturns[index]
    }
    
    private func calculateBeta(_ positions: [PortfolioPosition]) -> Double {
        // 简化的Beta计算
        return 1.0 // 实际应用中需要与市场指数比较
    }
    
    private func determineRiskLevel(_ volatility: Double, _ maxDrawdown: Double) -> String {
        if volatility > 30 || maxDrawdown > 20 {
            return "高风险"
        } else if volatility > 15 || maxDrawdown > 10 {
            return "中风险"
        } else {
            return "低风险"
        }
    }
    
    private func calculatePerformanceGrade(_ annualizedReturn: Double, _ winRate: Double) -> String {
        if annualizedReturn > 15 && winRate > 70 {
            return "A"
        } else if annualizedReturn > 10 && winRate > 60 {
            return "B"
        } else if annualizedReturn > 5 && winRate > 50 {
            return "C"
        } else {
            return "D"
        }
    }
}

// MARK: - Portfolio Analysis Models
struct PortfolioAnalysis {
    let totalValue: Double
    let totalCost: Double
    let totalGainLoss: Double
    let totalGainLossPercent: Double
    let sectorDistribution: [String: Double]
    let stockWeights: [String: Double]
    let concentrationRisk: String
    let diversificationScore: Double
    
    var formattedTotalValue: String {
        return "¥\(String(format: "%.2f", totalValue))"
    }
    
    var formattedTotalGainLoss: String {
        let sign = totalGainLoss >= 0 ? "+" : ""
        return "\(sign)¥\(String(format: "%.2f", totalGainLoss))"
    }
    
    var formattedTotalGainLossPercent: String {
        let sign = totalGainLossPercent >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", totalGainLossPercent))%"
    }
    
    var topSectors: [(String, Double)] {
        return sectorDistribution.sorted { $0.value > $1.value }.prefix(3).map { ($0.key, $0.value) }
    }
    
    var topStocks: [(String, Double)] {
        return stockWeights.sorted { $0.value > $1.value }.prefix(3).map { ($0.key, $0.value) }
    }
}

struct RiskMetrics {
    let volatility: Double
    let maxDrawdown: Double
    let sharpeRatio: Double
    let var95: Double
    let beta: Double
    let riskLevel: String
    
    var formattedVolatility: String {
        return "\(String(format: "%.1f", volatility))%"
    }
    
    var formattedMaxDrawdown: String {
        return "\(String(format: "%.1f", maxDrawdown))%"
    }
    
    var formattedSharpeRatio: String {
        return String(format: "%.2f", sharpeRatio)
    }
    
    var formattedVaR: String {
        return "\(String(format: "%.1f", var95))%"
    }
    
    var formattedBeta: String {
        return String(format: "%.2f", beta)
    }
    
    var riskColor: Color {
        switch riskLevel {
        case "高风险": return .red
        case "中风险": return .orange
        case "低风险": return .green
        default: return .gray
        }
    }
}

struct PerformanceMetrics {
    let annualizedReturn: Double
    let winRate: Double
    let avgGainLoss: Double
    let bestPerformer: String
    let worstPerformer: String
    let totalTrades: Int
    let performanceGrade: String
    
    var formattedAnnualizedReturn: String {
        let sign = annualizedReturn >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.1f", annualizedReturn * 100))%"
    }
    
    var formattedWinRate: String {
        return "\(String(format: "%.1f", winRate))%"
    }
    
    var formattedAvgGainLoss: String {
        let sign = avgGainLoss >= 0 ? "+" : ""
        return "\(sign)¥\(String(format: "%.2f", avgGainLoss))"
    }
    
    var gradeColor: Color {
        switch performanceGrade {
        case "A": return .green
        case "B": return .blue
        case "C": return .orange
        case "D": return .red
        default: return .gray
        }
    }
}

// MARK: - Portfolio Analysis View
struct PortfolioAnalysisView: View {
    @EnvironmentObject var portfolioService: PortfolioService
    @StateObject private var analysisService = PortfolioAnalysisService()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    if let analysis = analysisService.analysis {
                        // 投资组合概览
                        PortfolioOverviewCard(analysis: analysis)
                        
                        // 风险分析
                        if let riskMetrics = analysisService.riskMetrics {
                            RiskAnalysisCard(riskMetrics: riskMetrics)
                        }
                        
                        // 表现分析
                        if let performanceMetrics = analysisService.performanceMetrics {
                            PerformanceAnalysisCard(performanceMetrics: performanceMetrics)
                        }
                        
                        // 行业分布
                        SectorDistributionCard(analysis: analysis)
                        
                        // 股票权重
                        StockWeightCard(analysis: analysis)
                        
                        // 投资建议
                        InvestmentAdviceCard(analysis: analysis, riskMetrics: analysisService.riskMetrics)
                    } else {
                        EmptyAnalysisView()
                    }
                }
                .padding()
            }
            .navigationTitle("投资组合分析")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                analysisService.analyzePortfolio(portfolioService.positions)
            }
            .onChange(of: portfolioService.positions) { _ in
                analysisService.analyzePortfolio(portfolioService.positions)
            }
        }
    }
}

// MARK: - Portfolio Overview Card
struct PortfolioOverviewCard: View {
    let analysis: PortfolioAnalysis
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("投资组合概览")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            VStack(spacing: 12) {
                HStack {
                    Text("总价值")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(analysis.formattedTotalValue)
                        .font(.title2)
                        .fontWeight(.bold)
                }
                
                HStack {
                    Text("总盈亏")
                        .foregroundColor(.secondary)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(analysis.formattedTotalGainLoss)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(analysis.totalGainLoss >= 0 ? .green : .red)
                        
                        Text(analysis.formattedTotalGainLossPercent)
                            .font(.subheadline)
                            .foregroundColor(analysis.totalGainLossPercent >= 0 ? .green : .red)
                    }
                }
                
                HStack {
                    Text("多样化评分")
                        .foregroundColor(.secondary)
                    Spacer()
                    HStack(spacing: 4) {
                        Text("\(String(format: "%.0f", analysis.diversificationScore * 100))分")
                            .fontWeight(.medium)
                        
                        ProgressView(value: analysis.diversificationScore)
                            .frame(width: 60)
                    }
                }
                
                HStack {
                    Text("集中度风险")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(analysis.concentrationRisk)
                        .fontWeight(.medium)
                        .foregroundColor(analysis.concentrationRisk == "高" ? .red : analysis.concentrationRisk == "中" ? .orange : .green)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Risk Analysis Card
struct RiskAnalysisCard: View {
    let riskMetrics: RiskMetrics
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("风险分析")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
                
                Text(riskMetrics.riskLevel)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(riskMetrics.riskColor)
                    .cornerRadius(8)
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                RiskMetricItem(title: "波动率", value: riskMetrics.formattedVolatility, description: "年化波动率")
                RiskMetricItem(title: "最大回撤", value: riskMetrics.formattedMaxDrawdown, description: "历史最大亏损")
                RiskMetricItem(title: "夏普比率", value: riskMetrics.formattedSharpeRatio, description: "风险调整收益")
                RiskMetricItem(title: "VaR(95%)", value: riskMetrics.formattedVaR, description: "95%置信度风险值")
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Risk Metric Item
struct RiskMetricItem: View {
    let title: String
    let value: String
    let description: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}

// MARK: - Performance Analysis Card
struct PerformanceAnalysisCard: View {
    let performanceMetrics: PerformanceMetrics
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("表现分析")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
                
                Text(performanceMetrics.performanceGrade)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(performanceMetrics.gradeColor)
                    .cornerRadius(20)
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                PerformanceMetricItem(title: "年化收益率", value: performanceMetrics.formattedAnnualizedReturn, description: "年化投资回报")
                PerformanceMetricItem(title: "胜率", value: performanceMetrics.formattedWinRate, description: "盈利交易比例")
                PerformanceMetricItem(title: "平均收益", value: performanceMetrics.formattedAvgGainLoss, description: "单笔平均收益")
                PerformanceMetricItem(title: "交易次数", value: "\(performanceMetrics.totalTrades)", description: "总交易笔数")
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("最佳表现")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(performanceMetrics.bestPerformer)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.green)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("最差表现")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(performanceMetrics.worstPerformer)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.red)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Performance Metric Item
struct PerformanceMetricItem: View {
    let title: String
    let value: String
    let description: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}

// MARK: - Sector Distribution Card
struct SectorDistributionCard: View {
    let analysis: PortfolioAnalysis
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("行业分布")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            VStack(spacing: 8) {
                ForEach(analysis.topSectors, id: \.0) { sector, value in
                    SectorDistributionRow(
                        sector: sector,
                        value: value,
                        totalValue: analysis.totalValue
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Sector Distribution Row
struct SectorDistributionRow: View {
    let sector: String
    let value: Double
    let totalValue: Double
    
    var body: some View {
        HStack {
            Text(sector)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("¥\(String(format: "%.0f", value))")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("\(String(format: "%.1f", value / totalValue * 100))%")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            ProgressView(value: value / totalValue)
                .frame(width: 80)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Stock Weight Card
struct StockWeightCard: View {
    let analysis: PortfolioAnalysis
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("股票权重")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            VStack(spacing: 8) {
                ForEach(analysis.topStocks, id: \.0) { symbol, weight in
                    StockWeightRow(symbol: symbol, weight: weight)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Stock Weight Row
struct StockWeightRow: View {
    let symbol: String
    let weight: Double
    
    var body: some View {
        HStack {
            Text(symbol)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Spacer()
            
            Text("\(String(format: "%.1f", weight * 100))%")
                .font(.subheadline)
                .fontWeight(.medium)
            
            ProgressView(value: weight)
                .frame(width: 80)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Investment Advice Card
struct InvestmentAdviceCard: View {
    let analysis: PortfolioAnalysis
    let riskMetrics: RiskMetrics?
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("投资建议")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 12) {
                ForEach(generateAdvice(), id: \.self) { advice in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "lightbulb")
                            .foregroundColor(.yellow)
                            .font(.caption)
                        
                        Text(advice)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func generateAdvice() -> [String] {
        var advice: [String] = []
        
        // 多样化建议
        if analysis.diversificationScore < 0.6 {
            advice.append("建议增加行业多样性，分散投资风险")
        }
        
        // 集中度建议
        if analysis.concentrationRisk == "高" {
            advice.append("投资过于集中，建议适当分散持仓")
        }
        
        // 风险建议
        if let risk = riskMetrics {
            if risk.riskLevel == "高风险" {
                advice.append("投资组合风险较高，建议降低仓位或增加稳健资产")
            }
        }
        
        // 表现建议
        if analysis.totalGainLossPercent < 0 {
            advice.append("当前投资出现亏损，建议重新评估投资策略")
        }
        
        if advice.isEmpty {
            advice.append("投资组合表现良好，建议保持当前策略")
        }
        
        return advice
    }
}

// MARK: - Empty Analysis View
struct EmptyAnalysisView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.bar.doc.horizontal")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("暂无分析数据")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("添加股票持仓后即可查看详细分析")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    PortfolioAnalysisView()
        .environmentObject(PortfolioService())
}
