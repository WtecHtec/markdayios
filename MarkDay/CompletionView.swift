//
//  CompletionView.swift
//  MarkDay
//
//  Created by shenruqi on 2025/8/17.
//
import SwiftUI
import ConfettiSwiftUI
// 完成打卡后的页面
struct CompletionView: View {
    
    // 黑金主题颜色
    let goldColor: Color
    let darkGoldColor: Color
    
    // 添加状态变量，用于控制礼花效果
    @State private var showConfetti = false
    
    // 添加状态变量，用于导航到历史记录页面
    @State private var navigateToHistory = false
    
    // 获取当前选中的目标
  let selectedTarget: Target
    
    var body: some View {
        ZStack {
            // 黑色背景
            Color.black.edgesIgnoringSafeArea(.all)
            
            VStack {
                Text("打卡成功！")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(goldColor) // 金色文字
                    .padding()
                
                Image(systemName: "checkmark.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundColor(goldColor) // 金色图标
                    .shadow(color: goldColor.opacity(0.7), radius: 10) // 金色阴影
                    .padding()
                
                Text("继续保持")
                    .font(.title2)
                    .foregroundColor(darkGoldColor) // 暗金色文字
                    .padding()
                
                // 添加一些黑金风格的装饰
                HStack(spacing: 20) {
                    ForEach(0..<5) { _ in
                        Image(systemName: "star.fill")
                            .foregroundColor(goldColor.opacity(0.8))
                    }
                }
                .padding(.top, 20)
                
                Spacer()
                
                // 添加前往历史记录页面的按钮
                Button(action: {
                    navigateToHistory = true
                   
                }) {
                    Text("查看历史记录")
                        .font(.headline)
                        .foregroundColor(.black)
                        .padding()
                        .frame(width: 200, height: 50)
                        .background(goldColor)
                        .cornerRadius(25)
                        .shadow(color: goldColor.opacity(0.7), radius: 5)
                }
                .padding(.bottom, 50)
            }
            
            // 添加礼花效果
            ConfettiCannon(trigger: $showConfetti, num: 50, colors: [.red, .orange, .yellow, .green, .blue, .purple, goldColor], openingAngle: Angle(degrees: 0), closingAngle: Angle(degrees: 360), radius: 200)
        }
        .background(NavigationLink("", destination: HistoryView(isPresented: $navigateToHistory, selectedTarget: selectedTarget), isActive: $navigateToHistory))
        .onAppear {
            // 在页面出现时触发礼花效果
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showConfetti = true
            }
        }
       
    }
}
