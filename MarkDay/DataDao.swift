//
//  DataDao.swift
//  MarkDay
//
//  Created by shenruqi on 2025/8/17.
//

import SwiftUI
import SwiftData

// 1. 定义模型
@Model
class Target {
    var id: UUID
    var content: String
    var createdAt: Date
    var isActive: Bool
    
    @Relationship(deleteRule: .cascade) var checkIns: [CheckIn]?
    
    init( content: String) {
        self.id = UUID()
        self.content = content
        self.createdAt = Date()
        self.isActive = true
    }
}

@Model
class CheckIn {
    var id: UUID
    var date: Date
    var note: String?
    
    @Relationship var target: Target?
    
    init(target: Target, date: Date = Date() ) {
//        let today = Date()
//        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)
        self.id = UUID()
        self.date = date
        self.target = target
    }
}

// 2. 数据管理类
class DataManager {
    // 获取所有目标
    func fetchTargets(context: ModelContext) -> [Target] {
        let descriptor = FetchDescriptor<Target>(sortBy: [SortDescriptor(\Target.createdAt, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }
    
    // 按ID查询打卡记录
    func fetchCheckIns(byTargetId targetId: UUID, context: ModelContext) -> [CheckIn] {
        let predicate = #Predicate<CheckIn> { checkIn in
            checkIn.target?.id == targetId
        }
        let descriptor = FetchDescriptor<CheckIn>(predicate: predicate, sortBy: [SortDescriptor(\CheckIn.date, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }
    
    // 按日期查询打卡记录
    func fetchCheckIns(byDate date: Date, context: ModelContext) -> [CheckIn] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let predicate = #Predicate<CheckIn> { checkIn in
            checkIn.date >= startOfDay && checkIn.date < endOfDay
        }
        let descriptor = FetchDescriptor<CheckIn>(predicate: predicate)
        return (try? context.fetch(descriptor)) ?? []
    }
    
    // 按年份查询打卡记录
    func fetchCheckIns(byYear year: Int, context: ModelContext) -> [CheckIn] {
        let calendar = Calendar.current
        var components = DateComponents()
        components.year = year
        components.month = 1
        components.day = 1
        let startOfYear = calendar.date(from: components)!
        
        components.year = year + 1
        let startOfNextYear = calendar.date(from: components)!
        
        let predicate = #Predicate<CheckIn> { checkIn in
            checkIn.date >= startOfYear && checkIn.date < startOfNextYear
        }
        let descriptor = FetchDescriptor<CheckIn>(predicate: predicate)
        return (try? context.fetch(descriptor)) ?? []
    }
    
    // 按月份查询打卡记录
    func fetchCheckIns(byYear year: Int, month: Int, context: ModelContext) -> [CheckIn] {
        let calendar = Calendar.current
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = 1
        let startOfMonth = calendar.date(from: components)!
        
        components.month = month + 1
        let startOfNextMonth = calendar.date(from: components)!
        
        let predicate = #Predicate<CheckIn> { checkIn in
            checkIn.date >= startOfMonth && checkIn.date < startOfNextMonth
        }
        let descriptor = FetchDescriptor<CheckIn>(predicate: predicate)
        return (try? context.fetch(descriptor)) ?? []
    }
    
    // 按日期范围查询打卡记录
    func fetchCheckIns(fromDate: Date, toDate: Date, context: ModelContext) -> [CheckIn] {
        let predicate = #Predicate<CheckIn> { checkIn in
            checkIn.date >= fromDate && checkIn.date <= toDate
        }
        let descriptor = FetchDescriptor<CheckIn>(predicate: predicate)
        return (try? context.fetch(descriptor)) ?? []
    }
    
    func fetchAllCheckIns(context: ModelContext) -> [CheckIn] {
        let descriptor = FetchDescriptor<CheckIn>(sortBy: [SortDescriptor(\CheckIn.date, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }

     func checkInExists(byDate date: Date, targetId: UUID, context: ModelContext) -> Bool {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let predicate = #Predicate<CheckIn> { checkIn in
            checkIn.date >= startOfDay && checkIn.date < endOfDay && checkIn.target?.id == targetId
        }
        let descriptor = FetchDescriptor<CheckIn>(predicate: predicate)
        let results = (try? context.fetch(descriptor)) ?? []
       
        return !results.isEmpty
    }
}
