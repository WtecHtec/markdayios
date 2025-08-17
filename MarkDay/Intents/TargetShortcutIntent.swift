//
//  TargetShortcutIntent.swift
//  MarkDay
//
//  Created by shenruqi on 2025/8/17.
//



import AppIntents

struct MarkShortcutIntent: AppIntent {
    // 快捷指令的标题
    static var title: LocalizedStringResource = "Target"

    // 快捷指令的描述
    static var description = IntentDescription(
        "选择你的目标"
    )
    @Parameter(title: "Select Target")
    var promptParameter: PromptParameter
    
    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        print("perform:::", promptParameter)
        do {
            await TargetDataManager.shared.markCheckIn(index: promptParameter.id)
            return .result(value:  promptParameter.value)
        } catch {
            return .result(value:  "")
        }
    }
}
