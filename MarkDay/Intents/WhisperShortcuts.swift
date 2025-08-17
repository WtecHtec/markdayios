import AppIntents
import Intents
import SwiftUI

@available(iOS 16.0, *)
struct MarkDayShortcuts: AppShortcutsProvider {
    static var shortcutTip: LocalizedStringResource? {
        "Try our text polish shortcuts"
    }
    
    static var shortcutTileColor: ShortcutTileColor {
        .red
    }
    
    @AppShortcutsBuilder
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: MarkShortcutIntent(),
            phrases: ["Mark  with \(.applicationName)", "使用 \(.applicationName) 打卡"],
            shortTitle: "Mark",
            systemImageName: "target"
        )
    }
} 

