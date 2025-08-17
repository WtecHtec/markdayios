//
//  MarkDayApp.swift
//  MarkDay
//
//  Created by shenruqi on 2025/8/17.
//

import SwiftUI
import SwiftData
@main
struct MarkDayApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Target.self, CheckIn.self])
        
    }
}
