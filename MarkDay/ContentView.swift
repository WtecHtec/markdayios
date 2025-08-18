import SwiftUI
import SwiftData

struct ContentView: View {

      // 查询所有目标，按创建时间排序
    @Query(sort: \Target.createdAt, order: .reverse) var cards: [Target]
    
    // 获取模型上下文，用于增删改查操作
    @Environment(\.modelContext) private var modelContext

    // 状态变量
    @State private var selectedCardIndex = 0
    @State private var isDragging = false
    @State private var dragOffset: CGFloat = 0
    @State private var longPressActive = false
    @State private var navigateToNextScreen = false
    @State private var showAddTargetSheet = false // 添加显示目标弹窗的状态变量
    @State private var  showHistoryView = false
    @State private var newTargetContent = ""
    @State private var dragToNextScreen = false
    
    @State private var dragToNexting = false

    
    // 示例卡片数据
    // let cards = ["习惯1", "习惯2", "习惯3", "习惯4", "习惯5"]
    
    // 黑金主题颜色
    let goldColor = Color(red: 212/255, green: 175/255, blue: 55/255) // 金色
    let darkGoldColor = Color(red: 133/255, green: 117/255, blue: 63/255) // 暗金色
    let blackColor = Color.black // 黑色背景
    let darkGrayColor = Color(white: 0.15) // 深灰色，用于卡片背景
    
    var body: some View {
        NavigationView {
            ZStack {
                // 背景色改为黑色
                blackColor
                    .edgesIgnoringSafeArea(.all)
                
                VStack {
                    // 标题区域
                    HStack {
                        Text("Mark")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(goldColor) // 标题改为金色
                        
                        Spacer()
                          // 添加按钮
                        Button(action: {
                            showAddTargetSheet = true // 显示添加目标弹窗
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title)
                                .foregroundColor(goldColor)
                                .shadow(color: goldColor.opacity(0.7), radius: 5)
                        }
                     
                    }
                    .padding(.horizontal)
                    .padding(.top)
                    .background(blackColor) // 背景改为黑色
                    .zIndex(2) // 设置标题区域的层级高于卡片
                    
                    Spacer()
                    
                    // 卡片区域
                    ZStack {
                      
                         if cards.isEmpty {
                            // 兜底页面 - 当没有卡片时显示
                            VStack(spacing: 20) {
                                Image(systemName: "plus.circle")
                                    .font(.system(size: 70))
                                    .foregroundColor(goldColor)
                                    .opacity(0.8)
                                    .shadow(color: goldColor.opacity(0.5), radius: 10)
                                
                                Text("还没有目标")
                                    .font(.title2)
                                    .fontWeight(.medium)
                                    .foregroundColor(goldColor)
                                
                                Text("点击右上角加号添加你的第一个目标")
                                    .font(.body)
                                    .foregroundColor(darkGoldColor)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)
                                
                                Button(action: {
                                    showAddTargetSheet = true
                                }) {
                                    Text("添加目标")
                                        .font(.headline)
                                        .foregroundColor(blackColor)
                                        .padding(.vertical, 12)
                                        .padding(.horizontal, 30)
                                        .background(goldColor)
                                        .cornerRadius(25)
                                        .shadow(color: goldColor.opacity(0.5), radius: 5)
                                }
                                .padding(.top, 20)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(30)
                        } else {
                        // 卡片轮播
                        CarouselView(items: cards, selectedIndex: $selectedCardIndex, longPressActive: $longPressActive, isDragging: $isDragging, dragOffset: $dragOffset, navigateToNextScreen: $dragToNextScreen, goldColor: goldColor , darkGrayColor: darkGrayColor)
                        }
                    }
                    .zIndex(1) // 设置卡片区域的层级
                    
                    Spacer()
                    
                    // 底部区域 - 优化交互效果，改为金色
                    VStack {
                        // 底部交互区域
                        ZStack {
                          
                        
                          
                            

                        
                            // 发光体
                          


                           
  // 1. 最上方阴影线条 - 增强默认阴影效果
                             Rectangle()
                               .edgesIgnoringSafeArea([.horizontal])
                                .frame(height: 1)
                                .foregroundColor(goldColor)
                                .blur(radius: 0.5) // 减小模糊半径
                                .shadow(color: goldColor.opacity(min(0.8, 0.2 + max(0, dragOffset) / 80.0)), radius: min(3, 1 + max(0, dragOffset) / 10))
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: dragOffset)
                                .offset(y: -30) // 随拖拽微微下移


                                 Rectangle()
                               .edgesIgnoringSafeArea([.horizontal])
                                .frame(height: 1)
                                .foregroundColor(goldColor)
                                .blur(radius: 3) // 减小模糊半径
                                .shadow(color: goldColor.opacity(min(0.8, 0.2 + max(0, dragOffset) / 80.0)), radius: min(3, 1 + max(0, dragOffset) / 10))
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: dragOffset)
                                .offset(y: -30) // 随拖拽微微下移
                            
                            
                            // 3. 底部中心点和拉长线条
                            HStack(spacing: 0) {
                                // 左侧线条 - 长度随拖拽距离变化
                                Rectangle()
                                    .frame(width: min(120, max(0, dragOffset - 4) / 2), height: 3)
                                    .foregroundColor(goldColor) // 改为金色
                                    .opacity(isDragging ? 1.0 : 0.0) // 只在拖拽时显示
                                    .animation(.spring(response: 0.3), value: dragOffset)
                                    .cornerRadius(3)
                                
                                // 中心点 - 随拖拽距离增加亮度和发光效果
                                // Circle()
                                //     .frame(width: 6, height: 6)
                                //     .foregroundColor(goldColor) // 改为金色
                                //     .shadow(color: goldColor, radius: min(20, 8 + max(0, dragOffset) / 10)) // 改为金色阴影
                                //     .animation(.spring(response: 0.3), value: dragOffset)
                                //     .opacity(isDragging && max(0, dragOffset) > 1 ? 1.0 : 0.0) // 只在拖拽时显示
                                //     .offset(y: 0) // 将中心点放在胶囊底部
                                   
                                
                                // 右侧线条 - 长度随拖拽距离变化
                                Rectangle()
                                    .frame(width: min(120, max(0, dragOffset - 4) / 2), height: 3)
                                    .foregroundColor(goldColor) // 改为金色
                                    .opacity(isDragging ? 1.0 : 0.0) // 只在拖拽时显示
                                    .animation(.spring(response: 0.3), value: dragOffset)
                                    .cornerRadius(3)
                            }
                            .offset(y: -30) // 将线条放在胶囊底部
                            // 整体发光效果随拖拽距离增强
                            .shadow(color: goldColor.opacity(min(0.9, 0.3 + max(0, dragOffset) / 200.0)),
                                    radius: min(25, 10 + max(0, dragOffset) / 15))
                        }
                        .frame(height: 60) // 增加胶囊区域的高度，为遮挡效果提供空间
                        
                        Text("试试长按拖到这里")
                            .font(.headline)
                            .foregroundColor(darkGoldColor) // 改为暗金色
                            .padding(.top, 10)
                    }
                    .padding(.bottom, 44)
                    .frame(maxWidth: .infinity) // 设置固定高度并拉伸宽度
                    .background(
                        Rectangle()
                            .fill(blackColor) // 改为黑色背景
                            .edgesIgnoringSafeArea([.horizontal, .bottom]) // 确保背景延伸到屏幕底部和两侧
                    )
                    .opacity(cards.count > 0 ? 1.0 : 0.0)
                    .edgesIgnoringSafeArea([.horizontal, .bottom]) // 确保整个底部区域延伸到屏幕底部和两侧
                    .zIndex(3) // 设置底部区域的层级高于卡片
                   
                }
            }
            .onChange(of: dragToNextScreen, { oldValue, newValue in
                print("dragToNexting::: 0", self.dragToNexting, oldValue, newValue)
                if (newValue == true && cards.count > 0 && self.dragToNexting == false) {
                    print("dragToNexting::: 1", self.dragToNexting, oldValue, newValue)
                    self.dragToNexting = true
                    checkAndNavigate(for: cards[selectedCardIndex])
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                     
                         dragToNextScreen = false
                     }
                }
               
            })
            .navigationBarHidden(true)
            .background(
                          Group {
                              if cards.count > 0 {
                                  NavigationLink("", destination: CompletionView(goldColor: goldColor, darkGoldColor: darkGoldColor, selectedTarget: cards[selectedCardIndex]), isActive: $navigateToNextScreen)
                              } else {
                                  // 当 cards 为空时提供一个空视图
                                  EmptyView()
                              }
                          }
                      )
            .background(
                
                
                Group {
                    if cards.count > 0 {
                        NavigationLink("", destination: HistoryView(isPresented: $showHistoryView, selectedTarget: cards[selectedCardIndex]), isActive: $showHistoryView)
                    } else {
                        // 当 cards 为空时提供一个空视图
                        EmptyView()
                    }
                }
               )
             .sheet(isPresented: $showAddTargetSheet) {
                addTargetView
            }
        }
    }


      // 添加目标视图
      // 添加目标视图
    var addTargetView: some View {
        NavigationStack {
            ZStack {
                // 黑色背景
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // 自定义文本输入框
                    VStack(alignment: .leading) {
                        Text("目标内容")
                            .font(.headline)
                            .foregroundColor(goldColor)
                            .padding(.leading, 5)
                        
                        TextField("", text: $newTargetContent)
                            .padding()
                            .background(darkGrayColor)
                            
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(goldColor, lineWidth: 1)
                            )
                            .foregroundColor(goldColor)
                            .accentColor(goldColor) // 光标颜色
                               .autocorrectionDisabled(true) // 禁用自动更正
                                .keyboardType(.default) // 明确指定键盘类型
                    
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                }
                .padding(.top, 30)
            }
            .navigationTitle("添加新目标")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { 
                        showAddTargetSheet = false 
                    }
                    .foregroundColor(darkGoldColor)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("添加") {
                        addTarget()
                        showAddTargetSheet = false
                    }
                    .disabled(newTargetContent.isEmpty)
                    .foregroundColor(newTargetContent.isEmpty ? darkGoldColor.opacity(0.5) : goldColor)
                }
            }
             // 添加这个修饰符来优化sheet的性能
            .interactiveDismissDisabled()
        }
    }

      // 添加目标方法
    private func addTarget() {
        let newTarget = Target(content: newTargetContent)
        modelContext.insert(newTarget)
        try? modelContext.save() // 添加显式保存
        newTargetContent = ""
    }
    
    
    // 检查当前日期是否已打卡并导航
       private func checkAndNavigate(for target: Target) {
           let dataManager = DataManager()
           let todayCheckIns = dataManager.fetchCheckIns(byDate: Date(), context: modelContext)
           
           print("todayCheckIns::", todayCheckIns)
           todayCheckIns.forEach { CheckIn in
               print("todayCheckIns::", CheckIn.date, CheckIn.target?.content)
           }
          
           // 检查当前目标在今天是否已经打卡
          let hasCheckedIn = dataManager.checkInExists(byDate: Date(), targetId: target.id, context: modelContext)
           print("checkAndNavigate target:: 当前打卡：", target.content, target.id, hasCheckedIn)
           
           if hasCheckedIn {
               // 如果已经打卡，直接跳转到历史记录页面
               showHistoryView = true
           } else {
               // 如果未打卡，创建新的打卡记录并跳转到打卡完成页面
               let newCheckIn = CheckIn(target: target)
               modelContext.insert(newCheckIn)
               try? modelContext.save() // 添加显式保存
               navigateToNextScreen = true
           }
           
           DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                dragToNexting = false
//                dragToNextScreen = false
            }
           
          
       }
}


// 卡片轮播视图
struct CarouselView: View {
    let items: [Target]
    @Binding var selectedIndex: Int
    @Binding var longPressActive: Bool
    @Binding var isDragging: Bool
    @Binding var dragOffset: CGFloat
    @Binding var navigateToNextScreen: Bool
   
    
    // 黑金主题颜色
    let goldColor: Color
    let darkGrayColor: Color

    
    @GestureState private var dragState = DragState.inactive
    @State private var offset: CGFloat = 0
    @State private var debounceTimer: Timer? = nil
    // 卡片间距参数
    private let cardSpacing: CGFloat = 360 // 增加间距
    private let arcFactor: CGFloat = 0.1 // 控制弧度
    
    // 卡片高度常量，用于计算拖拽阈值
    private let cardHeight: CGFloat = 350
    // 跳转阈值，当拖拽距离超过卡片高度的70%时触发
    private let navigationThreshold: CGFloat = 0.8
    // 胶囊遮挡阈值，当卡片接近胶囊时开始遮挡
    private let capsuleThreshold: CGFloat = 50
    
    // 防抖函数：如果短时间内没有拖拽动作，自动重置状态
    private func debounceResetState() {
        // 取消之前的定时器
        debounceTimer?.invalidate()
        
        // 创建新的定时器
        debounceTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: false) { _ in
            if longPressActive  {
                longPressActive = false
                isDragging = false
                dragOffset = 0
            }
        }
    }
    
    // 计算卡片的隐藏比例 - 修改为更早开始隐藏效果
    private func getCardHidePercentage() -> CGFloat {
        // 确保拖拽值为正数（向下拖拽）
        let positiveOffset = max(0, dragOffset)
        
        // 当拖拽距离超过胶囊遮挡阈值时，开始计算隐藏百分比
        if positiveOffset > capsuleThreshold {
            // 计算隐藏百分比，最大为1（完全隐藏）
            return min(1, (positiveOffset - capsuleThreshold) / ((cardHeight * navigationThreshold) - capsuleThreshold))
        } else {
            // 当拖拽距离小于胶囊遮挡阈值时，开始轻微隐藏
            return min(0.3, positiveOffset / capsuleThreshold)
        }
    }

    var body: some View {
        ZStack {
            ForEach(0..<items.count, id: \.self) { index in
                CardView(text: items[index], goldColor: goldColor, darkGrayColor: darkGrayColor)
                    .scaleEffect(index == selectedIndex ? (longPressActive ? 1.1 : 1.0) : 0.8) // 长按时放大卡片
                    .offset(x: getOffsetX(for: index) + offset, 
                            y: index == selectedIndex ? dragOffset : getOffsetY(for: index))
                    // 增强卡片隐藏效果 - 当拖拽向下时，卡片逐渐向下移出视图并缩小
                    // 修改为更早开始隐藏效果
                    .offset(y: index == selectedIndex && (isDragging || dragOffset > 0) ? getCardHidePercentage() * 150 : 0) // 增加移动距离
                    .scaleEffect(index == selectedIndex && (isDragging || dragOffset > 0) ? 1.0 - getCardHidePercentage() * 0.3 : 1.0) // 添加缩小效果
//                    .opacity(index == selectedIndex && (isDragging || dragOffset > 0) ? 1.0 - getCardHidePercentage() * 0.5 : 1.0) // 添加透明度效果
                    .zIndex(index == selectedIndex ? 1 : 0)
                    .rotationEffect(Angle(degrees: getRotation(for: index)))
                    .animation(.spring(), value: selectedIndex)
                    .animation(.spring(), value: dragOffset)
                    .animation(.easeInOut(duration: 0.2), value: longPressActive) // 添加动画效果
                    // 只对选中的卡片应用长按拖拽手势
                    .gesture(index == selectedIndex ? 
                        LongPressGesture(minimumDuration: 0.5)
                            .onEnded { _ in
                                // 长按结束但未开始拖拽时，重置状态
                                longPressActive = true
                                
                                print("LongPressGesture:: onEnded")
                                // 添加定时器，如果短时间内没有拖拽动作，自动重置状态
                                debounceResetState()
                               
                            }
                            .sequenced(before: DragGesture())
                            .updating($dragState) { value, state, _ in
                                switch value {
                                case .first(true):
                                    state = .pressing
                                  
                                case .second(true, let drag):
                                    state = .dragging(translation: drag?.translation ?? .zero)
                                    isDragging = true
                                    dragOffset = drag?.translation.height ?? 0
                                    
                                    // 修改触发导航的条件 - 当拖拽距离超过卡片高度的70%时触发
                                    if dragOffset > cardHeight * navigationThreshold {
                                       
                                        // 检查当前日期是否已打卡
                                        let isValidIndex = selectedIndex < items.count
                                        if isValidIndex {
                                            navigateToNextScreen = true
                                        }
                                        
                                    }
                                default:
                                    state = .inactive
                                }
                                print("LongPressGesture:: updating", state)
                                 debounceResetState()
                            }
                            .onEnded { value in
                                print("LongPressGesture:: onEnded 1")
                                guard case .second(true, let drag?) = value else {
                                    // 如果没有进入拖拽阶段，确保状态重置
                                    longPressActive = false
                                    isDragging = false
                                    dragOffset = 0
                                    return
                                }
                                
                                // 处理拖拽结束
                                longPressActive = false
                                isDragging = false
                                dragOffset = 0
                            } : nil
                    )
            }
        }
        // 添加普通滑动手势，用于直接切换卡片
        .gesture(
            DragGesture()
                .onChanged { gesture in
                    // 只有在没有长按拖拽时才允许水平滑动
                    if !longPressActive && !isDragging {
                        offset = gesture.translation.width
                    }
                }
                .onEnded { gesture in
                    print("onEnded 2")
                    // 只有在没有长按拖拽时才允许切换卡片
                    if !longPressActive && !isDragging {
                        // 根据滑动方向和距离决定是否切换卡片
                        if abs(gesture.translation.width) > 50 {
                            if gesture.translation.width > 0 {
                                selectedIndex = max(selectedIndex - 1, 0)
                            } else {
                                selectedIndex = min(selectedIndex + 1, items.count - 1)
                            }
                        }
                        // 重置偏移量
                        offset = 0
                    }
                }
        )
        // 添加点击手势，用于重置卡住的状态
        .onTapGesture {
            // 如果状态卡住，点击任意位置重置
            if longPressActive && !isDragging {
                longPressActive = false
                isDragging = false
                dragOffset = 0
            }
        }
    }
    
    // 计算每个卡片的X轴偏移量，实现旋转木马效果
    private func getOffsetX(for index: Int) -> CGFloat {
        let difference = index - selectedIndex
        // 使用正弦函数计算X轴位置，创建弧形效果，增加间距
        return cardSpacing * CGFloat(difference) * cos(CGFloat(difference) * arcFactor)
    }
    
    // 计算每个卡片的Y轴偏移量，实现旋转木马效果
    private func getOffsetY(for index: Int) -> CGFloat {
        let difference = index - selectedIndex
        // 使用正弦函数计算Y轴位置，创建弧形效果
        return 80 * sin(CGFloat(difference) * arcFactor)
    }
    
    // 计算每个卡片的旋转角度
    private func getRotation(for index: Int) -> Double {
        let difference = index - selectedIndex
        // 根据位置计算旋转角度，增加旋转角度
        return Double(difference) * -8.0
    }
    
    // 拖拽状态
    enum DragState {
        case inactive
        case pressing
        case dragging(translation: CGSize)
    }
}

// 单个卡片视图
struct CardView: View {
    let text: Target
    let goldColor: Color
    let darkGrayColor: Color
    
    var body: some View {
        ZStack {
            // 黑金风格卡片背景
            RoundedRectangle(cornerRadius: 15)
                .fill(darkGrayColor) // 深灰色背景
            
                .shadow(color: goldColor.opacity(0.6), radius: 5) // 金色阴影
            
            // 卡片内容
            VStack {
                Text(text.content)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(goldColor) // 金色文字
                    .padding()
                
                // 可以在这里添加更多黑金风格的装饰元素
                // Image(systemName: "star.fill")
                //     .foregroundColor(goldColor)
                //     .font(.system(size: 30))
                //     .padding(.bottom, 10)
            }
        }
        .frame(width: 230, height: 330)
    }
}










struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
