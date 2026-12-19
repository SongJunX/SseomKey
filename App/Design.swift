import SwiftUI

extension Color {
    init(_ hex: Int) { self.init(red:Double(hex>>16 & 255)/255,green:Double(hex>>8 & 255)/255,blue:Double(hex & 255)/255) }
    static func adaptive(_ light:Int,_ dark:Int) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(Color(dark)) : UIColor(Color(light)) })
    }
    static let ink = adaptive(0x272230,0xFFF5FA)
    static let quiet = adaptive(0x746D7B,0xC1B9C9)
    static let hint = adaptive(0x958F9B,0xACA3B5)
    static let accent = adaptive(0xE83063,0xFF7C9C)
    static let tintSoft = adaptive(0xFFF0F4,0x452934)
    static let card = adaptive(0xFFFFFF,0x29242F)
    static let line = adaptive(0xF0E9ED,0x413946)
    static let panel = adaptive(0xF5F2F5,0x211B26)
    static let action = LinearGradient(colors: [Color(0xFF6177),Color(0xF53672)],startPoint:.topLeading,endPoint:.bottomTrailing)
}

struct Sky: View {
    var body: some View {
        ZStack(alignment:.top) {
            Color.adaptive(0xFFFBFC,0x19151D)
            LinearGradient(colors:[.adaptive(0xFFE2E9,0x442334),.adaptive(0xFFF3EF,0x2A2026),.clear],startPoint:.topTrailing,endPoint:.bottom)
                .frame(height:540)
            RadialGradient(colors:[.adaptive(0xFFFBF8,0x201B25),.clear],center:.topLeading,startRadius:10,endRadius:330)
        }.ignoresSafeArea()
    }
}

struct HeartArt: View {
    var size: CGFloat = 128
    var body: some View {
        ZStack {
            Ellipse().fill(Color(0xF58392).opacity(0.22)).frame(width:size*0.62,height:size*0.09)
                .blur(radius:size*0.055).offset(y:size*0.44)
            Image("Muse").resizable().scaledToFit().frame(width:size*0.82)
                .rotationEffect(.degrees(12)).offset(x:size*0.04,y:-size*0.025)
            Image("Star").resizable().frame(width:size*0.22,height:size*0.24)
                .rotationEffect(.degrees(-9)).offset(x:-size*0.48,y:-size*0.17)
            Image("Star").resizable().frame(width:size*0.135,height:size*0.155)
                .rotationEffect(.degrees(8)).offset(x:size*0.49,y:size*0.21)
            Image("Flirt").resizable().frame(width:size*0.19,height:size*0.19)
                .rotationEffect(.degrees(-20)).offset(x:-size*0.36,y:size*0.235)
        }.frame(width:size*1.15,height:size).accessibilityHidden(true)
    }
}

extension View {
    func surface(_ radius: CGFloat = 23) -> some View {
        background(Color.card,in:RoundedRectangle(cornerRadius:radius,style:.continuous))
            .overlay(RoundedRectangle(cornerRadius:radius,style:.continuous).stroke(Color.line.opacity(0.75),lineWidth:0.85))
            .shadow(color:Color(0x7B344D).opacity(0.052),radius:12,y:5)
    }
    func headerFont(_ size:CGFloat = 18) -> some View {
        font(.system(size:size,weight:.bold,design:.rounded)).tracking(-0.55)
    }
    func softButton() -> some View {
        font(.system(size:14,weight:.semibold)).foregroundStyle(Color.accent)
            .padding(.horizontal,13).frame(height:34).background(Color.tintSoft,in:Capsule())
    }
}

struct ActionButton: View {
    var title: String
    var icon: String = "sparkles"
    var perform: () -> Void
    var body: some View {
        Button(action:perform) {
            HStack(spacing:8) {
                Image(systemName:icon).font(.system(size:19,weight:.semibold))
                Text(title).headerFont(18)
            }.foregroundStyle(.white).frame(maxWidth:.infinity).frame(height:58)
                .background(Color.action,in:RoundedRectangle(cornerRadius:19,style:.continuous))
                .shadow(color:Color(0xF53968).opacity(0.23),radius:10,y:6)
        }.buttonStyle(PressStyle())
    }
}
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed ? 0.965 : 1)
            .opacity(configuration.isPressed ? 0.84 : 1)
            .animation(.easeOut(duration:0.12),value:configuration.isPressed)
    }
}
struct RoundIcon: View {
    let name:String
    let title:String
    var perform:()->Void
    var body: some View {
        Button(action:perform) {
            Image(systemName:name).font(.system(size:18,weight:.medium)).foregroundStyle(Color.ink)
                .frame(width:42,height:42).background(Color.card.opacity(0.83),in:Circle())
        }.accessibilityLabel(title)
    }
}

struct StylePicker: View {
    @Binding var choice: Choice
    var compact = false
    var body: some View {
        VStack(spacing:compact ? 11 : 15) {
            VStack(alignment:.leading,spacing:11) {
                HStack {
                    Text("Where we are").headerFont()
                    Spacer()
                    Menu {
                        ForEach(Goal.allCases) { goal in
                            Button { choice.goal = goal } label: {
                                if choice.intent == goal { Label(goal.rawValue,systemImage:"checkmark") }
                                else { Text(goal.rawValue) }
                            }
                        }
                    } label: {
                        HStack(spacing:6) {
                            Image(systemName:"scope")
                            Text(choice.intent.rawValue)
                            Image(systemName:"chevron.down").font(.caption2)
                        }.softButton()
                    }.accessibilityIdentifier("goal")
                }
                HStack(spacing:4) {
                    ForEach(Stage.allCases) { stage in
                        let selected = choice.stage == stage
                        Button {
                            choice.stage = stage
                            choice.polite = stage == .first
                        } label: {
                            Text(stage.rawValue).font(.system(size:15,weight:selected ? .bold : .medium))
                                .lineLimit(1).minimumScaleFactor(0.78)
                                .foregroundStyle(selected ? Color.accent : Color.quiet)
                                .frame(maxWidth:.infinity).frame(height:42)
                                .background(selected ? Color.card : Color.clear,in:RoundedRectangle(cornerRadius:13))
                                .shadow(color:.black.opacity(selected ? 0.07:0),radius:3,y:1)
                        }.accessibilityAddTraits(selected ? .isSelected:[])
                    }
                }.padding(4).background(Color.panel,in:RoundedRectangle(cornerRadius:16))
            }
            VStack(spacing:11) {
                HStack {
                    Text("Tone").headerFont()
                    Spacer()
                    HStack(spacing:0) {
                        ForEach([false,true],id:\.self) { polite in
                            let active = choice.polite == polite
                            Button { choice.polite = polite } label: {
                                Text(polite ? "Polished":"Casual")
                                    .font(.system(size:13,weight:active ? .bold:.medium))
                                    .foregroundStyle(active ? Color.accent:Color.quiet)
                                    .frame(width:70,height:30)
                                    .background(active ? Color.card:Color.clear,in:Capsule())
                                    .shadow(color:.black.opacity(active ? 0.065:0),radius:2,y:1)
                            }.accessibilityAddTraits(active ? .isSelected:[])
                        }
                    }.padding(3).background(Color.panel,in:Capsule())
                }
                HStack(spacing:9) {
                    ForEach(Tone.allCases) { tone in
                        let active = tone == choice.tone
                        Button { choice.tone = tone } label: {
                            VStack(spacing:6) {
                                Image(tone.asset).resizable().scaledToFit().frame(width:compact ? 31:41,height:compact ? 31:41)
                                Text(tone.rawValue).font(.system(size:14,weight:active ? .bold:.semibold))
                                    .tracking(-0.5).lineLimit(1).minimumScaleFactor(0.73)
                                    .foregroundStyle(active ? Color.accent:Color.ink)
                            }.padding(.horizontal,3).frame(maxWidth:.infinity).frame(height:compact ? 74:86)
                            .background(active ? Color.tintSoft:Color.card,in:RoundedRectangle(cornerRadius:19))
                            .overlay(RoundedRectangle(cornerRadius:19).stroke(active ? Color(0xFF557D):Color.line,lineWidth:active ? 1.8:1))
                        }.buttonStyle(PressStyle()).accessibilityAddTraits(active ? .isSelected:[])
                    }
                }
            }
        }.sensoryFeedback(.selection,trigger:choice)
    }
}
