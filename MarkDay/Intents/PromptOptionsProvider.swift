//
//  PromptOptionsProvider.swift
//  WhipserKeyboard
//
//  Created by shenruqi on 2025/1/15.
//

import AppIntents


// 自定义类型
// 动态选项提供器
//struct PromptOptionsProvider: DynamicOptionsProvider {
//    func results() async throws -> [String] {
//        // 模拟从接口加载选项
//        let filteredOptions = await fetchOptionsFromAPI()
//        return []
//    }
//
//    func fetchOptionsFromAPI() async -> [Prompt] {
//        // 模拟网络请求：实际情况可以替换为 URLSession 调用
//        do {
//            let promptDatas = try await PromptAPIService().getUserPrompts(userId: 0, userEmail: "")
//            return promptDatas
//        } catch {
//            
//        }
//        return []
//    }
//}




struct PromptParameter: AppEntity {
    // 唯一标识符
    static var defaultQuery = PrompParameterQuery()

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Prompt")
    }

    // 必须的属性：实体的唯一标识符
    var id: Int

    // 自定义属性
    var name: String
    var value: String

    // 显示给用户的实体描述
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(name)"
//            subtitle: "Value: \(value)"
        )
    }
}

// 自定义查询类型
struct PrompParameterQuery: EntityQuery {
    private var dataMap: [Int: PromptParameter] = [:]
    func entities(for identifiers: [Int]) async throws -> [PromptParameter] {
        identifiers.compactMap { id in
//            return PromptParameter(id: id, name: "Option \(id)", value: "value")
            if let pm = TargetDataManager.shared.promptDatasMap[id] {
                return PromptParameter(id: id, name: pm.content, value: pm.content)
            }
                return nil
        }
    }
    
    // 返回一组实体的默认列表
    func suggestedEntities() async -> [PromptParameter] {
        do {
//
//            let promptDatas = try await PromptAPIService().getUserPrompts(userId: 0, userEmail: "")
            await TargetDataManager.shared.getPromptData()
            let promptDatas = TargetDataManager.shared.promptDatas
            return  promptDatas.enumerated().map {  index, prompt in
                let item = PromptParameter(id: index, name: prompt.content, value: prompt.content)
                return item
            }
        } catch {
            
        }
        return []
    }

 
}

