//
//  ChartView.swift
//  stockbypzj
//
//  Created by JZ P on 2025/9/16.
//

import SwiftUI

// MARK: - Enhanced Chart View
struct EnhancedChartView: View {
    let data: [StockDataPoint]
    let stock: Stock
    @State private var selectedChartType: ChartType = .candlestick
    @State private var selectedIndicator: TechnicalIndicator = .none
    @State private var showVolume = true
    
    enum ChartType: String, CaseIterable {
        case candlestick = "K线"
        case line = "线图"
        case area = "面积图"
        case bar = "柱状图"
    }
    
    enum TechnicalIndicator: String, CaseIterable {
        case none = "无"
        case sma = "SMA"
        case ema = "EMA"
        case bollinger = "布林带"
        case macd = "MACD"
        case rsi = "RSI"
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // 图表控制栏
            ChartControlsView(
                selectedChartType: $selectedChartType,
                selectedIndicator: $selectedIndicator,
                showVolume: $showVolume
            )
            
            // 主图表区域
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    // 价格图表
                    ChartContentView(
                        data: data,
                        stock: stock,
                        chartType: selectedChartType,
                        indicator: selectedIndicator,
                        frame: geometry.frame(in: .local)
                    )
                    .frame(height: geometry.size.height * (showVolume ? 0.7 : 0.9))
                    
                    // 成交量图表
                    if showVolume {
                        VolumeChartView(
                            data: data,
                            frame: geometry.frame(in: .local)
                        )
                        .frame(height: geometry.size.height * 0.2)
                    }
                    
                    // 技术指标图表
                    if selectedIndicator != .none {
                        IndicatorChartView(
                            data: data,
                            indicator: selectedIndicator,
                            frame: geometry.frame(in: .local)
                        )
                        .frame(height: geometry.size.height * 0.1)
                    }
                }
            }
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .padding()
    }
}

// MARK: - Chart Controls
struct ChartControlsView: View {
    @Binding var selectedChartType: EnhancedChartView.ChartType
    @Binding var selectedIndicator: EnhancedChartView.TechnicalIndicator
    @Binding var showVolume: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            // 图表类型选择
            HStack {
                Text("图表类型")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Picker("图表类型", selection: $selectedChartType) {
                    ForEach(EnhancedChartView.ChartType.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .frame(width: 200)
            }
            
            // 技术指标选择
            HStack {
                Text("技术指标")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Picker("技术指标", selection: $selectedIndicator) {
                    ForEach(EnhancedChartView.TechnicalIndicator.allCases, id: \.self) { indicator in
                        Text(indicator.rawValue).tag(indicator)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .frame(width: 300)
            }
            
            // 显示选项
            HStack {
                Toggle("显示成交量", isOn: $showVolume)
                    .font(.caption)
                
                Spacer()
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Chart Content View
struct ChartContentView: View {
    let data: [StockDataPoint]
    let stock: Stock
    let chartType: EnhancedChartView.ChartType
    let indicator: EnhancedChartView.TechnicalIndicator
    let frame: CGRect
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 背景网格
                ChartGrid(frame: geometry.frame(in: .local))
                
                // 主图表
                switch chartType {
                case .candlestick:
                    CandlestickChart(data: data, frame: geometry.frame(in: .local))
                case .line:
                    LineChart(data: data, stock: stock, frame: geometry.frame(in: .local))
                case .area:
                    AreaChart(data: data, stock: stock, frame: geometry.frame(in: .local))
                case .bar:
                    BarChart(data: data, frame: geometry.frame(in: .local))
                }
                
                // 技术指标叠加
                if indicator != .none {
                    IndicatorOverlay(
                        data: data,
                        indicator: indicator,
                        frame: geometry.frame(in: .local)
                    )
                }
                
                // 价格标签
                PriceLabels(data: data, frame: geometry.frame(in: .local))
            }
        }
    }
}

// MARK: - Chart Grid
struct ChartGrid: View {
    let frame: CGRect
    
    var body: some View {
        Path { path in
            let width = frame.width
            let height = frame.height
            
            // 水平网格线
            for i in 0...4 {
                let y = height * CGFloat(i) / 4
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: width, y: y))
            }
            
            // 垂直网格线
            for i in 0...6 {
                let x = width * CGFloat(i) / 6
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: height))
            }
        }
        .stroke(Color.gray.opacity(0.2), lineWidth: 0.5)
    }
}

// MARK: - Candlestick Chart
struct CandlestickChart: View {
    let data: [StockDataPoint]
    let frame: CGRect
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            if let minPrice = data.map({ min($0.low, $0.open, $0.close) }).min(),
               let maxPrice = data.map({ max($0.high, $0.open, $0.close) }).max(),
               maxPrice > minPrice {
                
                let priceRange = maxPrice - minPrice
                let stepX = width / CGFloat(data.count)
                
                ForEach(Array(data.enumerated()), id: \.offset) { index, point in
                    let x = CGFloat(index) * stepX + stepX / 2
                    let candleWidth = stepX * 0.8
                    
                    // 计算K线位置
                    let highY = height - (CGFloat(point.high - minPrice) / CGFloat(priceRange)) * height
                    let lowY = height - (CGFloat(point.low - minPrice) / CGFloat(priceRange)) * height
                    let openY = height - (CGFloat(point.open - minPrice) / CGFloat(priceRange)) * height
                    let closeY = height - (CGFloat(point.close - minPrice) / CGFloat(priceRange)) * height
                    
                    let isGreen = point.close >= point.open
                    let color = isGreen ? Color.green : Color.red
                    
                    VStack(spacing: 0) {
                        // 上影线
                        Rectangle()
                            .fill(color)
                            .frame(width: 1, height: max(0, highY - min(openY, closeY)))
                            .offset(y: highY - min(openY, closeY))
                        
                        // K线实体
                        Rectangle()
                            .fill(isGreen ? Color.green : Color.red)
                            .frame(width: candleWidth, height: max(1, abs(closeY - openY)))
                            .offset(y: -abs(closeY - openY) / 2)
                        
                        // 下影线
                        Rectangle()
                            .fill(color)
                            .frame(width: 1, height: max(0, max(openY, closeY) - lowY))
                            .offset(y: max(openY, closeY) - lowY)
                    }
                    .position(x: x, y: height / 2)
                }
            }
        }
    }
}

// MARK: - Line Chart
struct LineChart: View {
    let data: [StockDataPoint]
    let stock: Stock
    let frame: CGRect
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            if let minPrice = data.map(\.close).min(),
               let maxPrice = data.map(\.close).max(),
               maxPrice > minPrice {
                
                let priceRange = maxPrice - minPrice
                let stepX = width / CGFloat(data.count - 1)
                
                Path { path in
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
                
                // 渐变填充
                Path { path in
                    path.move(to: CGPoint(x: 0, y: height))
                    
                    for (index, point) in data.enumerated() {
                        let x = CGFloat(index) * stepX
                        let y = height - (CGFloat(point.close - minPrice) / CGFloat(priceRange)) * height
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                    
                    path.addLine(to: CGPoint(x: width, y: height))
                    path.closeSubpath()
                }
                .fill(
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
    }
}

// MARK: - Area Chart
struct AreaChart: View {
    let data: [StockDataPoint]
    let stock: Stock
    let frame: CGRect
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            if let minPrice = data.map(\.close).min(),
               let maxPrice = data.map(\.close).max(),
               maxPrice > minPrice {
                
                let priceRange = maxPrice - minPrice
                let stepX = width / CGFloat(data.count - 1)
                
                Path { path in
                    path.move(to: CGPoint(x: 0, y: height))
                    
                    for (index, point) in data.enumerated() {
                        let x = CGFloat(index) * stepX
                        let y = height - (CGFloat(point.close - minPrice) / CGFloat(priceRange)) * height
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                    
                    path.addLine(to: CGPoint(x: width, y: height))
                    path.closeSubpath()
                }
                .fill(
                    LinearGradient(
                        colors: [
                            (stock.change >= 0 ? Color.green : Color.red).opacity(0.6),
                            (stock.change >= 0 ? Color.green : Color.red).opacity(0.1)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
        }
    }
}

// MARK: - Bar Chart
struct BarChart: View {
    let data: [StockDataPoint]
    let frame: CGRect
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            if let minPrice = data.map(\.close).min(),
               let maxPrice = data.map(\.close).max(),
               maxPrice > minPrice {
                
                let priceRange = maxPrice - minPrice
                let stepX = width / CGFloat(data.count)
                
                ForEach(Array(data.enumerated()), id: \.offset) { index, point in
                    let x = CGFloat(index) * stepX + stepX / 2
                    let barWidth = stepX * 0.6
                    let barHeight = (CGFloat(point.close - minPrice) / CGFloat(priceRange)) * height
                    
                    Rectangle()
                        .fill(point.close >= point.open ? Color.green : Color.red)
                        .frame(width: barWidth, height: barHeight)
                        .position(x: x, y: height - barHeight / 2)
                }
            }
        }
    }
}

// MARK: - Volume Chart
struct VolumeChartView: View {
    let data: [StockDataPoint]
    let frame: CGRect
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            if let maxVolume = data.map(\.volume).max(),
               maxVolume > 0 {
                
                let stepX = width / CGFloat(data.count)
                
                ForEach(Array(data.enumerated()), id: \.offset) { index, point in
                    let x = CGFloat(index) * stepX + stepX / 2
                    let barWidth = stepX * 0.8
                    let barHeight = (CGFloat(point.volume) / CGFloat(maxVolume)) * height
                    
                    Rectangle()
                        .fill(Color.blue.opacity(0.6))
                        .frame(width: barWidth, height: barHeight)
                        .position(x: x, y: height - barHeight / 2)
                }
            }
        }
    }
}

// MARK: - Indicator Overlay
struct IndicatorOverlay: View {
    let data: [StockDataPoint]
    let indicator: EnhancedChartView.TechnicalIndicator
    let frame: CGRect
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            switch indicator {
            case .sma:
                SMAOverlay(data: data, frame: geometry.frame(in: .local))
            case .ema:
                EMAOverlay(data: data, frame: geometry.frame(in: .local))
            case .bollinger:
                BollingerOverlay(data: data, frame: geometry.frame(in: .local))
            case .macd:
                MACDOverlay(data: data, frame: geometry.frame(in: .local))
            case .rsi:
                RSIOverlay(data: data, frame: geometry.frame(in: .local))
            case .none:
                EmptyView()
            }
        }
    }
}

// MARK: - SMA Overlay
struct SMAOverlay: View {
    let data: [StockDataPoint]
    let frame: CGRect
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            if let minPrice = data.map(\.close).min(),
               let maxPrice = data.map(\.close).max(),
               maxPrice > minPrice {
                
                let priceRange = maxPrice - minPrice
                let stepX = width / CGFloat(data.count - 1)
                
                // SMA 20
                Path { path in
                    for (index, point) in data.enumerated() {
                        if index >= 19 {
                            let sma20 = calculateSMA(data: data, index: index, period: 20)
                            let x = CGFloat(index) * stepX
                            let y = height - (CGFloat(sma20 - minPrice) / CGFloat(priceRange)) * height
                            
                            if index == 19 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                }
                .stroke(Color.orange, lineWidth: 1)
                
                // SMA 50
                Path { path in
                    for (index, point) in data.enumerated() {
                        if index >= 49 {
                            let sma50 = calculateSMA(data: data, index: index, period: 50)
                            let x = CGFloat(index) * stepX
                            let y = height - (CGFloat(sma50 - minPrice) / CGFloat(priceRange)) * height
                            
                            if index == 49 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                }
                .stroke(Color.purple, lineWidth: 1)
            }
        }
    }
    
    private func calculateSMA(data: [StockDataPoint], index: Int, period: Int) -> Double {
        let startIndex = max(0, index - period + 1)
        let endIndex = index + 1
        let slice = Array(data[startIndex..<endIndex])
        return slice.map(\.close).reduce(0, +) / Double(slice.count)
    }
}

// MARK: - EMA Overlay
struct EMAOverlay: View {
    let data: [StockDataPoint]
    let frame: CGRect
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            if let minPrice = data.map(\.close).min(),
               let maxPrice = data.map(\.close).max(),
               maxPrice > minPrice {
                
                let priceRange = maxPrice - minPrice
                let stepX = width / CGFloat(data.count - 1)
                
                Path { path in
                    var ema12 = data[0].close
                    path.move(to: CGPoint(x: 0, y: height - (CGFloat(ema12 - minPrice) / CGFloat(priceRange)) * height))
                    
                    for (index, point) in data.enumerated() {
                        if index > 0 {
                            ema12 = calculateEMA(previousEMA: ema12, currentPrice: point.close, period: 12)
                            let x = CGFloat(index) * stepX
                            let y = height - (CGFloat(ema12 - minPrice) / CGFloat(priceRange)) * height
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                }
                .stroke(Color.blue, lineWidth: 1)
            }
        }
    }
    
    private func calculateEMA(previousEMA: Double, currentPrice: Double, period: Int) -> Double {
        let multiplier = 2.0 / (Double(period) + 1.0)
        return (currentPrice * multiplier) + (previousEMA * (1.0 - multiplier))
    }
}

// MARK: - Bollinger Bands Overlay
struct BollingerOverlay: View {
    let data: [StockDataPoint]
    let frame: CGRect
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            if let minPrice = data.map(\.close).min(),
               let maxPrice = data.map(\.close).max(),
               maxPrice > minPrice {
                
                let priceRange = maxPrice - minPrice
                let stepX = width / CGFloat(data.count - 1)
                
                // 上轨
                Path { path in
                    for (index, point) in data.enumerated() {
                        if index >= 19 {
                            let (upper, _, _) = calculateBollingerBands(data: data, index: index, period: 20)
                            let x = CGFloat(index) * stepX
                            let y = height - (CGFloat(upper - minPrice) / CGFloat(priceRange)) * height
                            
                            if index == 19 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                }
                .stroke(Color.red.opacity(0.7), lineWidth: 1)
                
                // 下轨
                Path { path in
                    for (index, point) in data.enumerated() {
                        if index >= 19 {
                            let (_, _, lower) = calculateBollingerBands(data: data, index: index, period: 20)
                            let x = CGFloat(index) * stepX
                            let y = height - (CGFloat(lower - minPrice) / CGFloat(priceRange)) * height
                            
                            if index == 19 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                }
                .stroke(Color.red.opacity(0.7), lineWidth: 1)
            }
        }
    }
    
    private func calculateBollingerBands(data: [StockDataPoint], index: Int, period: Int) -> (upper: Double, middle: Double, lower: Double) {
        let startIndex = max(0, index - period + 1)
        let endIndex = index + 1
        let slice = Array(data[startIndex..<endIndex])
        
        let sma = slice.map(\.close).reduce(0, +) / Double(slice.count)
        let variance = slice.map { pow($0.close - sma, 2) }.reduce(0, +) / Double(slice.count)
        let stdDev = sqrt(variance)
        
        let upper = sma + (2.0 * stdDev)
        let lower = sma - (2.0 * stdDev)
        
        return (upper, sma, lower)
    }
}

// MARK: - MACD Overlay
struct MACDOverlay: View {
    let data: [StockDataPoint]
    let frame: CGRect
    
    var body: some View {
        // MACD 通常在单独的图表中显示
        EmptyView()
    }
}

// MARK: - RSI Overlay
struct RSIOverlay: View {
    let data: [StockDataPoint]
    let frame: CGRect
    
    var body: some View {
        // RSI 通常在单独的图表中显示
        EmptyView()
    }
}

// MARK: - Indicator Chart View
struct IndicatorChartView: View {
    let data: [StockDataPoint]
    let indicator: EnhancedChartView.TechnicalIndicator
    let frame: CGRect
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            switch indicator {
            case .macd:
                MACDChart(data: data, frame: geometry.frame(in: .local))
            case .rsi:
                RSIChart(data: data, frame: geometry.frame(in: .local))
            default:
                EmptyView()
            }
        }
    }
}

// MARK: - MACD Chart
struct MACDChart: View {
    let data: [StockDataPoint]
    let frame: CGRect
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            if data.count >= 26 {
                let stepX = width / CGFloat(data.count - 1)
                
                // MACD 线
                Path { path in
                    var macdValues: [Double] = []
                    
                    for (index, point) in data.enumerated() {
                        if index >= 25 {
                            let macd = calculateMACD(data: data, index: index)
                            macdValues.append(macd)
                            
                            let x = CGFloat(index) * stepX
                            let y = height / 2 - CGFloat(macd) * height / 4
                            
                            if index == 25 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                }
                .stroke(Color.blue, lineWidth: 1)
                
                // 零轴线
                Path { path in
                    path.move(to: CGPoint(x: 0, y: height / 2))
                    path.addLine(to: CGPoint(x: width, y: height / 2))
                }
                .stroke(Color.gray.opacity(0.5), lineWidth: 0.5)
            }
        }
    }
    
    private func calculateMACD(data: [StockDataPoint], index: Int) -> Double {
        let ema12 = calculateEMA(data: data, index: index, period: 12)
        let ema26 = calculateEMA(data: data, index: index, period: 26)
        return ema12 - ema26
    }
    
    private func calculateEMA(data: [StockDataPoint], index: Int, period: Int) -> Double {
        var ema = data[0].close
        
        for i in 1...index {
            let multiplier = 2.0 / (Double(period) + 1.0)
            ema = (data[i].close * multiplier) + (ema * (1.0 - multiplier))
        }
        
        return ema
    }
}

// MARK: - RSI Chart
struct RSIChart: View {
    let data: [StockDataPoint]
    let frame: CGRect
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            if data.count >= 15 {
                let stepX = width / CGFloat(data.count - 1)
                
                Path { path in
                    for (index, point) in data.enumerated() {
                        if index >= 14 {
                            let rsi = calculateRSI(data: data, index: index)
                            let x = CGFloat(index) * stepX
                            let y = height - (CGFloat(rsi) / 100.0) * height
                            
                            if index == 14 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                }
                .stroke(Color.purple, lineWidth: 1)
                
                // RSI 超买超卖线
                Path { path in
                    path.move(to: CGPoint(x: 0, y: height * 0.3))
                    path.addLine(to: CGPoint(x: width, y: height * 0.3))
                    
                    path.move(to: CGPoint(x: 0, y: height * 0.7))
                    path.addLine(to: CGPoint(x: width, y: height * 0.7))
                }
                .stroke(Color.gray.opacity(0.5), lineWidth: 0.5)
            }
        }
    }
    
    private func calculateRSI(data: [StockDataPoint], index: Int) -> Double {
        let period = 14
        let startIndex = max(0, index - period)
        
        var gains: [Double] = []
        var losses: [Double] = []
        
        for i in startIndex..<index {
            let change = data[i + 1].close - data[i].close
            if change > 0 {
                gains.append(change)
                losses.append(0)
            } else {
                gains.append(0)
                losses.append(-change)
            }
        }
        
        let avgGain = gains.reduce(0, +) / Double(gains.count)
        let avgLoss = losses.reduce(0, +) / Double(losses.count)
        
        if avgLoss == 0 {
            return 100
        }
        
        let rs = avgGain / avgLoss
        return 100 - (100 / (1 + rs))
    }
}

// MARK: - Price Labels
struct PriceLabels: View {
    let data: [StockDataPoint]
    let frame: CGRect
    
    var body: some View {
        GeometryReader { geometry in
            let height = geometry.size.height
            
            if let minPrice = data.map(\.close).min(),
               let maxPrice = data.map(\.close).max(),
               maxPrice > minPrice {
                
                VStack {
                    HStack {
                        Text("¥\(String(format: "%.2f", maxPrice))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                    
                    Spacer()
                    
                    HStack {
                        Text("¥\(String(format: "%.2f", minPrice))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                }
                .padding(8)
            }
        }
    }
}

#Preview {
    EnhancedChartView(
        data: [
            StockDataPoint(date: Date().addingTimeInterval(-86400*7), open: 100, high: 105, low: 98, close: 103, volume: 1000000),
            StockDataPoint(date: Date().addingTimeInterval(-86400*6), open: 103, high: 108, low: 101, close: 106, volume: 1200000),
            StockDataPoint(date: Date().addingTimeInterval(-86400*5), open: 106, high: 110, low: 104, close: 108, volume: 1100000),
            StockDataPoint(date: Date().addingTimeInterval(-86400*4), open: 108, high: 112, low: 106, close: 109, volume: 1300000),
            StockDataPoint(date: Date().addingTimeInterval(-86400*3), open: 109, high: 115, low: 107, close: 113, volume: 1400000),
            StockDataPoint(date: Date().addingTimeInterval(-86400*2), open: 113, high: 118, low: 111, close: 116, volume: 1500000),
            StockDataPoint(date: Date().addingTimeInterval(-86400*1), open: 116, high: 120, low: 114, close: 118, volume: 1600000)
        ],
        stock: Stock(
            symbol: "AAPL",
            name: "Apple Inc.",
            price: 118.0,
            change: 2.0,
            changePercent: 1.72,
            volume: 1600000,
            marketCap: 2800000000000,
            dayHigh: 120.0,
            dayLow: 114.0,
            open: 116.0,
            previousClose: 116.0,
            pe: 29.2,
            dividend: 0.96,
            sector: "Technology",
            industry: "Consumer Electronics"
        )
    )
}

