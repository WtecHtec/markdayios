//
//  PromptDataManager.swift
//  MarkDay
//
//  Created by shenruqi on 2025/8/17.
//

import SwiftData
import Foundation

struct Prompt: Codable, Hashable {
    var id: Int
    var title: String
    var content: String
    var targId: UUID
}

class TargetDataManager {
    static let shared = TargetDataManager()
    // 全局使用
    var promptDatas: [Prompt] = []
    var promptDatasMap: [Int: Prompt] = [:]
  
    
    func getPromptData() async {
        do {
            let modelContainer = try ModelContainer(for: Target.self)
            let context = await modelContainer.mainContext  // 移除了await关键字
               let dataManager = DataManager()
               let targets = dataManager.fetchTargets(context: context)
               // 将Target数据转换为Prompt格式

            promptDatas =  targets.enumerated().map { index, target in
                let  targetPt =  Prompt(id: index, title: target.content, content:  target.content, targId: target.id)
                promptDatasMap[index] = targetPt
                return targetPt
               }
        } catch {}
    }
    
    func markCheckIn(index: Int) async {
      
        do {
            let modelContainer = try ModelContainer(for: Target.self)
            let context = await modelContainer.mainContext  // 移除了await关键字
               let dataManager = DataManager()
               let targets = dataManager.fetchTargets(context: context)
               
             print("targets::", targets)
               // 将Target数据转换为Prompt格式
            let ptarget =  promptDatasMap[index]
           if let target =  targets.first { t in
                t.id == ptarget?.targId
           } {
               let newCheckIn = CheckIn(target: target)
               context.insert(newCheckIn)
               try? context.save() // 添加显式保存
           }
        } catch {}
    }
    
}
