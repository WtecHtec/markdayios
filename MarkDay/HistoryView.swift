//
//  HistoryView.swift
//  MarkDay
//
//  Created by shenruqi on 2025/8/17.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
      // 添加一个绑定变量来控制视图的显示
    @Binding var isPresented: Bool

     // 添加选中的目标参数
    var selectedTarget: Target
    
    // 获取模型上下文，用于查询数据
    @Environment(\.modelContext) private var modelContext
    
    // 查询所有目标（当前未使用，保留以兼容项目结构）
    @Query(sort: \Target.createdAt, order: .reverse) var targets: [Target]
    
    // 黑金主题颜色
    let goldColor = Color(red: 212/255, green: 175/255, blue: 55/255) // 金色
    let darkGoldColor = Color(red: 133/255, green: 117/255, blue: 63/255) // 暗金色
    let blackColor = Color.black // 黑色背景
    let darkGrayColor = Color(white: 0.15) // 深灰色
    
    // 状态变量
    @State private var selectedYear: Int
    @State private var availableYears: [Int] = []
    @State private var showYearPicker = false
    
    // 初始化当前年份
    init(isPresented: Binding<Bool>, selectedTarget: Target) {
        _isPresented = isPresented
        self.selectedTarget = selectedTarget
        let calendar = Calendar.current
        let currentDate = Date()
        let year = calendar.component(.year, from: currentDate)
        _selectedYear = State(initialValue: year)
    }
    
    var body: some View {
        NavigationView {
  VStack(spacing: 0) {
   
      
            ZStack {
                // 黑色背景
                blackColor.edgesIgnoringSafeArea(.all)
                
                ScrollView {
                    VStack(spacing: 10) {
                        // 星期标题行（全局）
                        // HStack(spacing: 0) {
                        //     ForEach(["日", "一", "二", "三", "四", "五", "六"], id: \.self) { day in
                        //         Text(day)
                        //             .font(.subheadline)
                        //             .fontWeight(.medium)
                        //             .foregroundColor(darkGoldColor)
                        //             .frame(maxWidth: .infinity)
                        //     }
                        // }
                        // .padding(.horizontal)
                        
                        // 全年合并网格（按周连续排列）
                        let totalDays = daysInYear(selectedYear)
                        let firstWeekday = firstWeekdayOfYear(selectedYear) // 0 表示周日
                        let totalCellsUsed = totalDays + firstWeekday
                        let weeksNeeded = (totalCellsUsed + 6) / 7 // 向上取整
                        let totalCells = weeksNeeded * 7
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 7), spacing: 5) {
                            ForEach(0..<totalCells, id: \.self) { index in
                                let dayOfYear = index - firstWeekday + 1
                                
                                if dayOfYear <= 0 || dayOfYear > totalDays {
                                    // 年份前后补位空白
                                    Rectangle()
                                        .foregroundColor(.clear)
                                        .aspectRatio(1, contentMode: .fit)
                                } else {
                                    // 显示当天格子
                                    let date = dateForDayOfYear(year: selectedYear, dayOfYear: dayOfYear)
                                    let hasCheckIn = hasCheckInOnDate(date, target: selectedTarget)
                                    
                                    ZStack {
                                        Rectangle()
                                            .foregroundColor(hasCheckIn ? goldColor : darkGrayColor)
                                            .cornerRadius(5)
                                    }
                                    .aspectRatio(1, contentMode: .fit)
                                }
                            }
                        }
                        .padding(.horizontal)
                        
                        // 底部留白
                        Spacer(minLength: 30)
                    }
                    .padding(.top, 20)
                }
            }
  }
            .navigationTitle("\(selectedYear)年打卡记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Button(action: {
                        showYearPicker = true
                    }) {
                        HStack {
                            Text("\(selectedYear)年")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(goldColor)
                            
                            Image(systemName: "chevron.down")
                                .foregroundColor(goldColor)
                                .font(.caption)
                        }
                    }
                }
            }
            .onAppear {
                loadAvailableYears()
            }
            .sheet(isPresented: $showYearPicker) {
                yearPickerView
            }
        }
        //  .navigationBarHidden(true) // 隐藏系统导航栏
    }
    
    // 年份选择器视图
    var yearPickerView: some View {
        NavigationView {
            ZStack {
                blackColor.edgesIgnoringSafeArea(.all)
                
                List {
                    ForEach(availableYears, id: \.self) { year in
                        Button(action: {
                            selectedYear = year
                            showYearPicker = false
                        }) {
                            HStack {
                                Text("\(year)年")
                                    .foregroundColor(goldColor)
                                
                                Spacer()
                                
                                if year == selectedYear {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(goldColor)
                                }
                            }
                        }
                        .listRowBackground(darkGrayColor)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("选择年份")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        showYearPicker = false
                    }
                    .foregroundColor(darkGoldColor)
                }
            }
        }
    }
    
    // 加载可用的年份
    private func loadAvailableYears() {
        let dataManager = DataManager()
        print("selectedTarget:::", selectedTarget.content)
        let allCheckIns = dataManager.fetchCheckIns(byTargetId: selectedTarget.id, context: modelContext)
        
        allCheckIns.forEach { CheckIn in
            print("todayCheckIns::", CheckIn.date, CheckIn.target?.content)
        }
        
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        
        // 从打卡记录中提取年份
        var years = Set<Int>()
        for checkIn in allCheckIns {
            let year = calendar.component(.year, from: checkIn.date)
            years.insert(year)
        }
        
        // 确保当前年份在列表中
        years.insert(currentYear)
        
        // 转换为数组并排序
        availableYears = Array(years).sorted(by: >)
    }
    
    // 获取当年第一天是星期几（0表示周日，1表示周一...）
    private func firstWeekdayOfYear(_ year: Int) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 1 // 周日
        var components = DateComponents()
        components.year = year
        components.month = 1
        components.day = 1
        guard let firstDay = calendar.date(from: components) else { return 0 }
        return calendar.component(.weekday, from: firstDay) - 1 // 调整为0-6（周日-周六）
    }
    
    // 获取当年的总天数
    private func daysInYear(_ year: Int) -> Int {
        return isLeapYear(year) ? 366 : 365
    }
    
    // 通过年内的第几天获取日期
    private func dateForDayOfYear(year: Int, dayOfYear: Int) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        let startOfYear = calendar.date(from: DateComponents(year: year, month: 1, day: 1)) ?? Date()
        return calendar.date(byAdding: .day, value: dayOfYear - 1, to: startOfYear) ?? startOfYear
    }
    
    // 判断是否为闰年
    private func isLeapYear(_ year: Int) -> Bool {
        return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)
    }
    
    // 检查指定日期是否有打卡记录
    private func hasCheckInOnDate(_ date: Date,  target: Target) -> Bool {
        let dataManager = DataManager()
        let hasCheckedIn = dataManager.checkInExists(byDate: date, targetId: target.id, context: modelContext)
        return hasCheckedIn
    }
}

