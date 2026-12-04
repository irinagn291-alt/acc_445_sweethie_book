import SwiftUI
import WidgetKit

#if DEBUG && targetEnvironment(simulator)
private extension View {
 @ViewBuilder func captureScroll(to target: String?, anchor: UnitPoint? = nil) -> some View {
  if let target {
   ScrollViewReader { proxy in
    self.task { @MainActor in
     await Task.yield()
     guard !Task.isCancelled else { return }
     proxy.scrollTo(target, anchor: anchor)
    }
   }
  } else {
   self
  }
 }

 @ViewBuilder func captureScrollTarget(_ target: String, enabled: Bool) -> some View {
  if enabled { id(target) } else { self }
 }
}
#endif

extension Color {
 static let r9=Color(red:215/255,green:38/255,blue:61/255)
 static let g9=Color(red:1,green:183/255,blue:3/255)
 static let c9=Color(red:1,green:243/255,blue:224/255)
 static let i9=Color(red:20/255,green:20/255,blue:20/255)
 init(q9:String) {let v=Int(q9,radix:16) ?? 0xD7263D;self.init(red:Double((v>>16)&255)/255,green:Double((v>>8)&255)/255,blue:Double(v&255)/255)}
}
struct T1:View {
 @EnvironmentObject var m:M4
 @State var tab=0; @State var settings=false; @State var selected:W8?; @State var pR:W8?
 @Environment(\.scenePhase) var phase
 @State private var fromFridge = false
 @State private var journal = false
 @AppStorage("sweethie.onboarding.completed") private var introSeen = false

 #if DEBUG && targetEnvironment(simulator)
 init() {
  switch CaptureScreen.current {
  case .fridge:
   _tab = State(initialValue: 1)
  case .workbench:
   _tab = State(initialValue: 1)
   _fromFridge = State(initialValue: true)
   _selected = State(initialValue: B7.aV.first { $0.id == CaptureScreen.strawberryID })
  case .journal:
   _journal = State(initialValue: true)
  case .planner:
   _tab = State(initialValue: 2)
  case .shopping:
   _tab = State(initialValue: 3)
  case .recipes, nil:
   break
  }
 }
 #endif

 private var showIntro: Bool {
  #if DEBUG && targetEnvironment(simulator)
  if CaptureScreen.current != nil { return false }
  #endif
  #if DEBUG
  if ProcessInfo.processInfo.arguments.contains("--qa-skip-intro") { return false }
  #endif
  return !introSeen
 }

 var body: some View {
  ZStack {
   tabs.accessibilityHidden(showIntro).allowsHitTesting(!showIntro)
   if showIntro {
    PourIntroduction { begin in
     introSeen = true
     if begin { selected = featuredRecipe() }
    }.zIndex(1)
   }
  }.preferredColorScheme(.light)
 }

 private var tabs: some View {
  TabView(selection:$tab) {
   NavigationStack {R2(selected:$selected).toolbar {
    ToolbarItem(placement: .topBarLeading) {
     Button { journal = true } label: { Image(systemName: "list.bullet.rectangle") }
      .accessibilityLabel(qL("journal")).accessibilityIdentifier("open-journal")
    }
    ToolbarItem(placement:.topBarTrailing){Button{settings=true}label:{Image(systemName:"slider.horizontal.3")}.accessibilityLabel(qL("settings"))}}}.tabItem{Label(qL("recipes"),systemImage:"book.closed.fill")}.tag(0)
   NavigationStack {D3(selected: Binding(get: { selected }, set: { fromFridge = true; selected = $0 }))}.tabItem{Label(qL("fridge"),systemImage:"carrot.fill")}.tag(1)
   NavigationStack {P5(selected:$selected)}.tabItem{Label(qL("planner"),systemImage:"calendar")}.tag(2)
   NavigationStack {S7()}.tabItem{Label(qL("shopping"),systemImage:"basket.fill")}.tag(3)
   NavigationStack {F8(selected:$selected)}.tabItem{Label(qL("favorites"),systemImage:"heart.fill")}.tag(4)
  }.tint(.r9).preferredColorScheme(.light)
   .sheet(isPresented: $journal) { NavigationStack { BlendJournal() }.environmentObject(m) }
   .sheet(isPresented:$settings,onDismiss:{if let r=pR{pR=nil;selected=r}}){NavigationStack{C6()}.environmentObject(m)}
   .fullScreenCover(item:$selected,onDismiss: { fromFridge = false }){r in NavigationStack{U8(r: r, fromFridge: fromFridge)}.environmentObject(m)}
   .alert(qL("notice"),isPresented:Binding(get:{m.note != nil && selected == nil && !settings},set:{if !$0{m.note=nil}})){Button(qL("ok")){m.note=nil}}message:{Text(m.note ?? "")}
   .onNativeURL{url in
    #if DEBUG && targetEnvironment(simulator)
    guard CaptureScreen.current == nil else { return }
    #endif
    if url.host=="recipe",let id=url.pathComponents.last {let r=B7.aV.first{$0.id==id};if settings{pR=r;settings=false}else{selected=r}}
    else if ["plan","shopping","favorites"].contains(url.host ?? "") {pR=nil;settings=false;selected=nil;tab=url.host=="plan" ? 2:url.host=="shopping" ? 3:4}
   }
   .task {await m.kC()}
   .task {await m.qU(false)}
   .onReceive(NotificationCenter.default.publisher(for:NSNotification.Name.NSCalendarDayChanged)){_ in Task{await m.kC()};Task{await m.qU(false)}}
   .onChange(of:phase){_,p in if p == .active {Task{await m.kC()};Task{await m.qU(false)}}}
 }
}
private enum JuiceBar {
 static let brand = "Sweethie Book"
 static let ink = Color(q9: "27172A")
 static let paper = Color(q9: "FFF3D9")
 static let cream = Color(q9: "FFF9ED")
 static let peach = Color(q9: "FFB588")
 static let coral = Color(q9: "AE304D")
 static let lime = Color(q9: "DEF284")
 static let rule = ink.opacity(0.18)
}

private func featuredRecipe() -> W8 {
  #if DEBUG
  var pinStrawberry = ProcessInfo.processInfo.arguments.contains("--qa-featured-strawberry")
  #if targetEnvironment(simulator)
  pinStrawberry = pinStrawberry || CaptureScreen.current == .recipes
  #endif
  if pinStrawberry,
     let recipe = B7.aV.first(where: { $0.id == "strawberry" }) { return recipe }
  #endif
  return B7.dQ(Date())
 }

struct R2: View {
 @EnvironmentObject var m: M4
 @Environment(\.dynamicTypeSize) private var typeSize
 @Binding var selected: W8?
 @State private var search = ""
 @State private var filter = "all"
 @ScaledMetric(relativeTo: .largeTitle) private var mastheadSize = 53.0


 private var recipes: [W8] {
  B7.aV.filter { recipe in
   let matches = search.isEmpty || recipe.n.localizedCaseInsensitiveContains(search) ||
    recipe.items.contains { B7.ingredients[$0.ingredient]?.n.localizedCaseInsensitiveContains(search) == true }
   return matches && (filter != "dairyFree" || recipe.dairyFree) &&
    (filter != "protein" || recipe.zN[1] >= 10) &&
    (filter != "seasonal" || recipe.season == season || recipe.season == "all")
  }
 }

 private var season: String {
  switch Calendar.current.component(.month, from: Date()) {
  case 12, 1, 2: return "winter"
  case 3...5: return "spring"
  case 6...8: return "summer"
  default: return "autumn"
  }
 }

 var body: some View {
  GeometryReader { available in
   let wide = available.size.width >= 700 && !typeSize.isAccessibilitySize
   ScrollView {
    VStack(alignment: .leading, spacing: 22) {
     if search.isEmpty && filter == "all" {
      VStack(alignment: .leading, spacing: 3) {
       Text(qL("recipes")).font(.system(.caption, design: .monospaced).weight(.bold))
        .tracking(3).textCase(.uppercase).foregroundStyle(JuiceBar.coral)
       Text(JuiceBar.brand).font(.system(size: min(mastheadSize, 93), weight: .regular, design: .serif))
        .tracking(-2).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
        .accessibilityIdentifier("bar-brand")
      }
      let daily = featuredRecipe()
      Button { selected = daily } label: { DailyPortrait(recipe: daily, wide: wide) }
       .buttonStyle(.plain).accessibilityIdentifier("daily-card")
     }
     filters
     HStack(alignment: .firstTextBaseline) {
      Text(qL("collection")).font(.system(.title2, design: .serif).weight(.semibold))
       .accessibilityAddTraits(.isHeader)
      Spacer()
      Text(AppLanguage.number(recipes.count)).font(.system(.subheadline, design: .monospaced))
     }
     if recipes.isEmpty {
      E4(symbol: "magnifyingglass", title: "search.empty", detail: "search.hint")
     }
     LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 28), count: wide ? 2 : 1), spacing: 0) {
      ForEach(recipes) { recipe in
       Button { selected = recipe } label: {
        RecipeIndexRow(recipe: recipe, detail: recipe.texture.label,
                       trailing: m.s.nF.contains(recipe.id) ? "heart.fill" : "arrow.up.right")
       }.buttonStyle(.plain).accessibilityIdentifier("recipe-\(recipe.id)")
      }
     }
    }.padding(.horizontal, wide ? 36 : 20).padding(.bottom, 30)
     .frame(maxWidth: 1160).frame(maxWidth: .infinity)
   }
  }.foregroundStyle(JuiceBar.ink).background(JuiceBar.paper)
   .navigationBarTitleDisplayMode(.inline).searchable(text: $search, prompt: qL("search"))
 }

 private var filters: some View {
  ScrollView(.horizontal) {
   HStack(spacing: 8) {
    ForEach(["all", "seasonal", "dairyFree", "protein"], id: \.self) { value in
     Button { filter = value } label: {
      Text(qL(value)).font(.subheadline.weight(.semibold))
       .padding(.horizontal, 14).frame(minHeight: 44)
       .foregroundStyle(filter == value ? JuiceBar.cream : JuiceBar.ink)
       .background(filter == value ? JuiceBar.ink : Color.clear, in: Capsule())
       .overlay(Capsule().strokeBorder(JuiceBar.rule))
     }.buttonStyle(.plain).accessibilityAddTraits(filter == value ? .isSelected : [])
    }
   }
  }.scrollIndicators(.hidden)
 }
}

private struct DailyPortrait: View {
 let recipe: W8
 let wide: Bool

 var body: some View {
  let layout = wide ? AnyLayout(HStackLayout(spacing: 0)) : AnyLayout(VStackLayout(spacing: 0))
  layout {
   RecipePhoto(recipe: recipe, height: wide ? 426 : 287)
    .frame(maxWidth: .infinity)
   VStack(alignment: .leading, spacing: wide ? 18 : 8) {
    Label(qL("daily.title"), systemImage: "sun.max").font(.system(.caption, design: .monospaced).weight(.semibold))
     .foregroundStyle(JuiceBar.lime)
    Text(recipe.n).font(.system(wide ? .largeTitle : .title, design: .serif).weight(.semibold))
     .fixedSize(horizontal: false, vertical: true)
    HStack(alignment: .center) {
     Text("\(recipe.texture.label) · \(B7.quantity(Double(recipe.minutes), unit: "min"))").font(.subheadline)
     Spacer(minLength: 4)
     Image(systemName: "arrow.up.right").font(.headline.weight(.semibold))
      .frame(width: 42, height: 42).foregroundStyle(JuiceBar.ink).background(JuiceBar.lime, in: Circle())
      .accessibilityHidden(true)
    }
   }.padding(wide ? 34 : 18).frame(maxWidth: .infinity, alignment: .leading)
    .foregroundStyle(JuiceBar.cream)
  }.background(JuiceBar.ink).clipShape(RoundedRectangle(cornerRadius: 22))
 }

}

private struct RecipePhoto: View {
 let recipe: W8
 let height: CGFloat

 var body: some View {
  GeometryReader { geometry in
   Image(recipe.picture).resizable().scaledToFill()
    .frame(width: geometry.size.width, height: geometry.size.height).clipped()
  }.frame(height: height).background(JuiceBar.peach).accessibilityHidden(true)
 }
}

private struct RecipeIndexRow: View {
 let recipe: W8
 let detail: String
 var trailing = "arrow.up.right"

 var body: some View {
  HStack(spacing: 13) {
   RecipePhoto(recipe: recipe, height: 68).frame(width: 62).clipShape(.rect(cornerRadius: 9))
   VStack(alignment: .leading, spacing: 3) {
    Text(recipe.n).font(.system(.headline, design: .serif)).fixedSize(horizontal: false, vertical: true)
    Text(detail).font(.caption).foregroundStyle(.secondary)
   }
   Spacer(minLength: 4)
   Image(systemName: trailing).foregroundStyle(JuiceBar.coral).accessibilityHidden(true)
  }.padding(.vertical, 9)
   .overlay(alignment: .top) { Rectangle().fill(JuiceBar.rule).frame(height: 1) }
   .contentShape(Rectangle()).accessibilityElement(children: .combine)
 }
}

struct K5:View {
 var r:W8; var favorite=false; var showBaseNutrition=true
 var body:some View {
  HStack(spacing:15) {
   Image(r.picture).resizable().scaledToFill().frame(width:94,height:106).clipShape(RoundedRectangle(cornerRadius:17)).accessibilityHidden(true)
   VStack(alignment:.leading,spacing:8){Text(r.n).font(.headline).foregroundStyle(Color.i9).multilineTextAlignment(.leading);Text(showBaseNutrition ? "\(B7.quantity(r.zN[0].rounded(), unit: "kcal")) · \(B7.quantity(Double(r.minutes), unit: "min"))" : r.texture.label).font(.caption).foregroundStyle(.secondary);if showBaseNutrition && r.dairyFree{Text(qL("dairyFree")).font(.caption2.weight(.semibold)).foregroundStyle(Color.r9)}}
   Spacer(minLength:0);if favorite{Image(systemName:"heart.fill").foregroundStyle(Color.r9).accessibilityLabel(qL("favorites"))}
  }.padding(12).frame(maxWidth:.infinity,alignment:.leading).background(.white,in:RoundedRectangle(cornerRadius:23))
 }
}
struct E4:View {var symbol:String;var title:String;var detail:String
 var body:some View {VStack(spacing:14){Image(systemName:symbol).font(.system(size:38)).foregroundStyle(Color.r9);Text(qL(title)).font(.title3.bold());Text(qL(detail)).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)}.frame(maxWidth:.infinity).padding(36).background(.white,in:RoundedRectangle(cornerRadius:24))}
}
struct D3:View {
 @EnvironmentObject var m:M4;@Binding var selected:W8?
 @Environment(\.dynamicTypeSize) private var typeSize
 @State var onlyReady=false
 @State private var texture: DrinkTexture?
 @State private var showExclusions = false

 #if DEBUG && targetEnvironment(simulator)
 private var showingCaptureMatches: Bool {
  CaptureScreen.current == .fridge || CaptureScreen.current == .workbench
 }

 init(selected: Binding<W8?>) {
  _selected = selected
  if CaptureScreen.current == .fridge || CaptureScreen.current == .workbench {
   _onlyReady = State(initialValue: true)
   _texture = State(initialValue: .creamy)
  }
 }
 #endif

 var results: [(recipe: W8, count: Int)] {
  B7.aV.compactMap { recipe -> (W8, Int)? in
   guard texture == nil || recipe.texture == texture,
         let items = recipe.pantryVersion(stock: m.s.fridge, excluding: m.s.exclusions) else { return nil }
   let count = items.filter { m.s.fridge.contains($0.ingredient) }.count
   guard count > 0, !onlyReady || count == items.count else { return nil }
   return (recipe, count)
  }.sorted { lhs, rhs in
   let a = lhs.count * rhs.recipe.items.count
   let b = rhs.count * lhs.recipe.items.count
   return a == b ? lhs.recipe.n < rhs.recipe.n : a > b
  }
 }
 var body: some View {
  GeometryReader { available in
   let wide = available.size.width >= 760 && !typeSize.isAccessibilitySize
   ScrollView {
    VStack(alignment: .leading, spacing: 23) {
     VStack(alignment: .leading, spacing: 8) {
      Text(qL("fridge")).font(.system(.largeTitle, design: .serif).weight(.semibold))
       .accessibilityAddTraits(.isHeader)
      Text(qL("fridge.intro")).font(.subheadline).fixedSize(horizontal: false, vertical: true)
     }.padding(22).frame(maxWidth: .infinity, alignment: .leading)
      .background(JuiceBar.peach, in: .rect(cornerRadius: 18))
     let layout = wide ? AnyLayout(HStackLayout(alignment: .top, spacing: 34)) :
      AnyLayout(VStackLayout(alignment: .leading, spacing: 26))
     layout {
      pantry.frame(maxWidth: .infinity, alignment: .leading)
      matches.frame(maxWidth: .infinity, alignment: .leading)
     }
    }.padding(wide ? 34 : 18).frame(maxWidth: 1160).frame(maxWidth: .infinity)
   }
   #if DEBUG && targetEnvironment(simulator)
   .captureScroll(to: showingCaptureMatches && !wide ? "fridge-capture-match" : nil, anchor: .bottom)
   #endif
  }.background(JuiceBar.paper).foregroundStyle(JuiceBar.ink).navigationBarTitleDisplayMode(.inline)
 }

 private var pantry: some View {
  VStack(alignment: .leading, spacing: 14) {
   HStack {
    Text(qL("ingredients")).font(.system(.title2, design: .serif).weight(.semibold))
    Spacer()
    if !m.s.fridge.isEmpty { Button(qL("clear")) { m.s.fridge = []; m.xE() } }
   }
   LazyVGrid(columns: [GridItem(.adaptive(minimum: typeSize.isAccessibilitySize ? 220 : 138), spacing: 7)], spacing: 7) {
    ForEach(B7.uZ.sorted { $0.n < $1.n }) { ingredient in
     let stocked = m.s.fridge.contains(ingredient.id)
     Button { m.uI(ingredient.id) } label: {
      Label(ingredient.n, systemImage: stocked ? "checkmark.circle.fill" : "plus")
       .font(.subheadline.weight(.medium)).multilineTextAlignment(.leading)
       .padding(.horizontal, 9).frame(minHeight: 44).frame(maxWidth: .infinity, alignment: .leading)
       .background(stocked ? JuiceBar.lime : .clear, in: .rect(cornerRadius: 9))
       .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(JuiceBar.rule))
     }.buttonStyle(.plain).accessibilityIdentifier("ingredient-\(ingredient.id)")
      .accessibilityAddTraits(stocked ? .isSelected : [])
    }
   }
   Picker(qL("texture"), selection: $texture) {
    Text(qL("texture.any")).tag(nil as DrinkTexture?)
    ForEach(DrinkTexture.allCases) { Text($0.label).tag(Optional($0)) }
   }.pickerStyle(.menu).accessibilityIdentifier("texture-filter")
   Button { showExclusions.toggle() } label: {
    Label(qL("exclude.ingredients"), systemImage: showExclusions ? "chevron.down" : "chevron.right")
   }.accessibilityIdentifier("exclusions")
   if showExclusions {
    ForEach(B7.uZ.sorted { $0.n < $1.n }) { ingredient in
     Toggle(ingredient.n, isOn: Binding(
      get: { m.s.exclusions.contains(ingredient.id) },
      set: { enabled in
       if enabled { m.s.exclusions.insert(ingredient.id) }
       else { m.s.exclusions.remove(ingredient.id) }
       m.xE()
      }
     )).accessibilityIdentifier("exclude-\(ingredient.id)")
    }
   }
   Toggle(qL("fridge.ready"), isOn: $onlyReady).tint(JuiceBar.coral)
  }
 }

 private var matches: some View {
  VStack(alignment: .leading, spacing: 12) {
   Text(qL("fridge.matches")).font(.system(.title2, design: .serif).weight(.semibold))
    .accessibilityAddTraits(.isHeader)
   if results.isEmpty {
    E4(symbol: "carrot", title: m.s.fridge.isEmpty ? "fridge.empty" : "fridge.none", detail: "fridge.hint")
   }
   LazyVStack(spacing: 0) {
    ForEach(results, id: \.recipe.id) { recipe, count in
     Button { selected = recipe } label: {
      RecipeIndexRow(recipe: recipe, detail: AppLanguage.format("fridge.stock.count", AppLanguage.number(count), AppLanguage.number(recipe.items.count)))
     }.buttonStyle(.plain).accessibilityIdentifier("match-\(recipe.id)")
     #if DEBUG && targetEnvironment(simulator)
     .captureScrollTarget("fridge-capture-match", enabled: showingCaptureMatches && recipe.id == CaptureScreen.strawberryID)
     #endif
    }
   }
  }
 }

}
struct U8:View {
 @EnvironmentObject var m:M4; @Environment(\.dismiss) var dismiss
 @Environment(\.dynamicTypeSize) private var typeSize
 @ScaledMetric(relativeTo: .largeTitle) private var recipeTitleSize = 42.0
 var r:W8
 @State var servings=1;@State var date=Date();@State var slot=0;@State var plan=false
 var fromFridge = false
 @State private var presetVolume = 250
 @State private var customVolume = 350
 private var volume: Int { presetVolume == 0 ? customVolume : presetVolume }
 @State private var swap: IngredientSwap?
 @State private var showComparison = false
 @State private var saved = false

 #if DEBUG && targetEnvironment(simulator)
 private var showingCaptureComparison: Bool {
  CaptureScreen.current == .workbench && fromFridge && r.id == CaptureScreen.strawberryID
 }

 init(r: W8, fromFridge: Bool = false) {
  self.r = r
  self.fromFridge = fromFridge
  if showingCaptureComparison {
   _presetVolume = State(initialValue: CaptureScreen.volume)
   _swap = State(initialValue: .captureCherries)
   _showComparison = State(initialValue: true)
  }
 }
 #endif

 private var base: [Q4]? {
  if !fromFridge && r.items.allSatisfy({ !m.s.exclusions.contains($0.ingredient) }) {
   return r.items
  }
  return r.pantryVersion(stock: m.s.fridge, excluding: m.s.exclusions)
 }
 private var active: [Q4] {
  let items = base ?? []
  return swap?.applying(to: items) ?? items
 }
 private var swaps: [IngredientSwap] {
  guard let base else { return [] }
  let occupied = Set(base.map(\.ingredient))
  return base.flatMap { item in
   r.replacements(for: item.ingredient, excluding: m.s.exclusions, occupied: occupied)
    .map { IngredientSwap(from: item.ingredient, to: $0) }
  }
 }

 var body: some View {
  GeometryReader { available in
   let wide = available.size.width >= 880 && !typeSize.isAccessibilitySize
   ScrollView {
    VStack(alignment: .leading, spacing: 26) {
     if let base {
      counter(base: base, wide: wide)
      method
     } else {
      title
      RecipePhoto(recipe: r, height: 310).clipShape(.rect(cornerRadius: 18))
      E4(symbol: "carrot", title: "exclude.unavailable", detail: "exclude.hint")
     }
    }.padding(.horizontal, wide ? 34 : 16).padding(.bottom, 28)
     .frame(maxWidth: 1180).frame(maxWidth: .infinity)
   }
   #if DEBUG && targetEnvironment(simulator)
   .captureScroll(to: showingCaptureComparison ? "blend-comparison" : nil, anchor: .bottom)
   #endif
  }.foregroundStyle(JuiceBar.ink).background(JuiceBar.paper)
   .navigationBarTitleDisplayMode(.inline)
   .toolbar {
    ToolbarItem(placement: .topBarLeading) {
     Button {
      m.yH(r.id)
     } label: {
      Image(systemName: m.s.nF.contains(r.id) ? "heart.fill" : "heart")
     }.accessibilityLabel(qL(m.s.nF.contains(r.id) ? "favorite.remove" : "favorite.add"))
      .accessibilityIdentifier("favorite-toggle")
    }
    ToolbarItem(placement: .topBarTrailing) { Button(qL("done")) { dismiss() } }
   }
   .safeAreaInset(edge: .bottom, spacing: 0) {
    if base != nil {
     Button {
      saved = m.logBlend(r, volume: volume, items: active)
     } label: {
      Label(qL(saved ? "journal.saved" : "journal.log"), systemImage: saved ? "checkmark.circle.fill" : "plus.circle")
       .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 13)
       .foregroundStyle(JuiceBar.ink).background(saved ? JuiceBar.paper : JuiceBar.lime, in: Capsule())
     }.buttonStyle(.plain).disabled(saved).accessibilityIdentifier("log-blend")
      .frame(maxWidth: 420).padding(.horizontal, 18).padding(.vertical, 9)
      .frame(maxWidth: .infinity).background(JuiceBar.ink)
    }
   }
   .onChange(of: volume) { saved = false }
    .onChange(of: swap) {
    saved = false
    if swap == nil { showComparison = false }
   }
   .alert(qL("notice"), isPresented: Binding(get: { m.note != nil && !plan }, set: { if !$0 { m.note = nil } })) {
    Button(qL("ok")) { m.note = nil }
   } message: { Text(m.note ?? "") }
   .sheet(isPresented: $plan) {
    NavigationStack {
     Form {
      DatePicker(qL("date"), selection: $date,
       in: B7.week(offset: -52)[0]...Calendar.current.date(byAdding: .day, value: 1, to: B7.week(offset: 52)[6])!.addingTimeInterval(-1),
       displayedComponents: .date)
      Picker(qL("time"), selection: $slot) {
       Text(qL("morning")).tag(0)
       Text(qL("afternoon")).tag(1)
      }
      Text(qL("plan.replace"))
      Button(qL("plan.save")) { m.dP(r.id, date, slot, servings); plan = false }
       .accessibilityIdentifier("save-plan")
     }.navigationTitle(qL("plan.add")).environment(\.locale, AppLanguage.locale).toolbar {
      ToolbarItem(placement: .topBarLeading) { Button(qL("cancel")) { plan = false } }
     }
    }.presentationDetents([.medium, .large])
   }
 }

 private var title: some View {
  VStack(alignment: .leading, spacing: 3) {
   Text("\(r.texture.label)  /  \(B7.quantity(Double(r.minutes), unit: "min"))")
    .font(.system(.caption, design: .monospaced).weight(.bold)).textCase(.uppercase).tracking(2)
   Text(r.n).font(.system(size: min(recipeTitleSize, 88), weight: .regular, design: .serif))
    .tracking(-1.3).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
  }.frame(maxWidth: .infinity, alignment: .leading)
 }

 private func counter(base: [Q4], wide: Bool) -> some View {
  VStack(alignment: .leading, spacing: 15) {
   title.foregroundStyle(JuiceBar.cream)
   let layout = wide && !showComparison ? AnyLayout(HStackLayout(alignment: .top, spacing: 19)) :
    AnyLayout(VStackLayout(alignment: .leading, spacing: 14))
   layout {
    VStack(alignment: .leading, spacing: 12) {
     stage(wide: wide)
     volumeControls
     if !wide || showComparison { swapControls }
    }.frame(maxWidth: .infinity)

    if showComparison && swap != nil {
     comparison(base: base)
      #if DEBUG && targetEnvironment(simulator)
      .captureScrollTarget("blend-comparison", enabled: showingCaptureComparison)
      #endif
    } else if wide {
     VStack(alignment: .leading, spacing: 14) {
      version(qL("ingredients"), active, accent: JuiceBar.lime)
      swapControls
     }.padding(.top, 5).frame(width: 290)
    } else {
     version(qL("ingredients"), active, accent: JuiceBar.lime)
    }
   }
  }.padding(wide ? 26 : 15).background(JuiceBar.ink, in: .rect(cornerRadius: 22))
 }

 private func stage(wide: Bool) -> some View {
  let height: CGFloat = wide ? 344 : 218
  let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) :
   AnyLayout(HStackLayout(alignment: .top, spacing: 10))
  return layout {
   RecipePhoto(recipe: r, height: height)
    .clipShape(.rect(cornerRadius: 13))
    .overlay(alignment: .bottomLeading) {
     Image(systemName: "photo").font(.caption2.weight(.semibold))
      .foregroundStyle(JuiceBar.cream).padding(7).background(JuiceBar.ink.opacity(0.82), in: Circle())
      .padding(7).accessibilityLabel(qL("photo.caption"))
    }
   PourGauge(volume: volume, color: pourColor) { value in
    if [250, 500, 750].contains(value) {
     presetVolume = value
    } else {
     customVolume = value
     presetVolume = 0
    }
   }.frame(height: height).frame(maxWidth: .infinity)
  }
 }

 private var pourColor: Color {
  if let swap {
   let colors = ["cherry": "E36886", "blueberry": "A98BD7", "strawberry": "F47D8C",
                 "mango": "FFBE5C", "apple": "C9CE78", "pear": "C9CE78", "peach": "FFAF86",
                 "pineapple": "F3CF6F", "banana": "F3D492"]
   if let hex = colors[swap.to] { return Color(q9: hex) }
  }
  return Color(q9: r.tone)
 }

 private var volumeControls: some View {
  VStack(alignment: .leading, spacing: 9) {
   Text(qL("glass.volume")).font(.system(.caption, design: .monospaced).weight(.bold))
    .textCase(.uppercase).tracking(1.7)
   let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 6)) : AnyLayout(HStackLayout(spacing: 5))
   layout {
    ForEach([250, 500, 750], id: \.self) { value in
     volumeButton(B7.volume(value), value: value)
    }
    volumeButton(qL("glass.custom"), value: 0)
   }.accessibilityElement(children: .contain).accessibilityIdentifier("glass-volume")
   if presetVolume == 0 {
    Stepper(qL("glass.volume") + " · " + B7.volume(customVolume), value: $customVolume, in: 100...1500, step: 25)
   }
  }.foregroundStyle(JuiceBar.cream)
 }

 private func volumeButton(_ label: String, value: Int) -> some View {
  Button { presetVolume = value } label: {
   Text(label).font(.subheadline.monospacedDigit().weight(.semibold))
    .minimumScaleFactor(0.8).frame(maxWidth: .infinity, minHeight: 44)
    .foregroundStyle(presetVolume == value ? JuiceBar.ink : JuiceBar.cream)
    .background(presetVolume == value ? JuiceBar.lime : JuiceBar.cream.opacity(0.10), in: .rect(cornerRadius: 7))
  }.buttonStyle(.plain).accessibilityAddTraits(presetVolume == value ? .isSelected : [])
 }

 @ViewBuilder private var swapControls: some View {
  if !swaps.isEmpty {
   VStack(alignment: .leading, spacing: 5) {
    Text(qL("swap.pick")).font(.system(.caption, design: .monospaced).weight(.bold))
     .textCase(.uppercase).tracking(1.4)
    Picker(qL("swap.pick"), selection: $swap) {
     Text(qL("swap.none")).tag(nil as IngredientSwap?)
     ForEach(swaps) { Text($0.label).tag(Optional($0)) }
    }.pickerStyle(.menu).padding(.leading, -8).tint(JuiceBar.lime).accessibilityIdentifier("swap-picker")
    if swap != nil {
     Toggle(qL("swap.compare"), isOn: $showComparison)
      .font(.subheadline.weight(.semibold)).tint(JuiceBar.coral).accessibilityIdentifier("compare-versions")
    }
   }.foregroundStyle(JuiceBar.cream)
  }
 }

 private func comparison(base: [Q4]) -> some View {
  let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) :
   AnyLayout(HStackLayout(alignment: .top, spacing: 8))
  return layout {
   version(qL("swap.before"), base, accent: JuiceBar.peach)
   version(qL("swap.after"), active, accent: JuiceBar.lime)
  }
 }

 private func version(_ title: String, _ items: [Q4], accent: Color) -> some View {
  let scaled = r.scaled(items, to: volume)
  let nutrition = W8.nutrition(for: scaled)
  let allergens = W8.allergens(for: items)
  return VStack(alignment: .leading, spacing: 8) {
   Text(title).font(.system(.headline, design: .serif)).fixedSize(horizontal: false, vertical: true)
    .accessibilityAddTraits(.isHeader)
   ForEach(scaled, id: \.ingredient) { item in
    if let ingredient = B7.ingredients[item.ingredient] {
     let stocked = m.s.fridge.contains(ingredient.id)
     ViewThatFits(in: .horizontal) {
      HStack(alignment: .firstTextBaseline, spacing: 5) {
       Label(ingredient.n, systemImage: stocked ? "checkmark.circle.fill" : "circle")
       Spacer(minLength: 2)
       amount(item, unit: ingredient.unit)
      }
      VStack(alignment: .leading, spacing: 2) {
       Label(ingredient.n, systemImage: stocked ? "checkmark.circle.fill" : "circle")
       amount(item, unit: ingredient.unit).padding(.leading, 17)
      }
     }.font(.caption.weight(.medium))
      .accessibilityHint(qL(stocked ? "stock.yes" : "stock.no"))
     Rectangle().fill(JuiceBar.rule).frame(height: 1)
    }
   }
   let metrics = zip(["kcal", "protein.label", "carbs", "fat"], nutrition)
   Text(metrics.map { "\(B7.amount($0.1)) \(qL($0.0))" }.joined(separator: " · "))
    .font(.caption2.monospacedDigit()).foregroundStyle(JuiceBar.ink.opacity(0.78))
   if !allergens.isEmpty {
    Text(qL("allergens") + " · " + allergens.map(qL).joined(separator: ", "))
     .font(.caption2.weight(.semibold))
   }
  }.padding(11).frame(maxWidth: .infinity, alignment: .leading)
   .foregroundStyle(JuiceBar.ink).background(accent, in: .rect(cornerRadius: 10))
 }

 private func amount(_ item: Q4, unit: String) -> some View {
  Text(B7.quantity(item.amount, unit: unit)).fontWeight(.semibold).monospacedDigit()
   .fixedSize().accessibilityIdentifier("amount-\(item.ingredient)")
 }

 private var method: some View {
  VStack(alignment: .leading, spacing: 14) {
   Text(qL("method")).font(.system(.title2, design: .serif).weight(.semibold))
    .accessibilityAddTraits(.isHeader)
   let steps = [qL("step.0"), BlendTechnique.forBlend(active, texture: r.texture).instruction, qL("method.serve")]
   ForEach(steps.indices, id: \.self) { index in
    HStack(alignment: .firstTextBaseline, spacing: 12) {
     Text(AppLanguage.number(index + 1)).font(.system(.headline, design: .monospaced)).foregroundStyle(JuiceBar.coral)
     Text(steps[index])
    }.padding(.vertical, 5)
   }
   Text(qL("volume.tip")).font(.footnote).foregroundStyle(.secondary)
   Text(qL("nutrition.disclaimer")).font(.footnote).foregroundStyle(.secondary)
   if active == r.items {
    Divider()
    Stepper(qL("servings.original") + " · \(AppLanguage.number(servings))", value: $servings, in: 1...8).font(.subheadline)
    Button { m.bA(r.id, servings) } label: {
     Label(qL("shopping.add"), systemImage: "basket.fill").frame(maxWidth: .infinity).padding(7)
    }.buttonStyle(.bordered).accessibilityIdentifier("add-shopping")
    Button { plan = true } label: {
     Label(qL("plan.add"), systemImage: "calendar.badge.plus").frame(maxWidth: .infinity).padding(7)
    }.buttonStyle(.bordered).accessibilityIdentifier("add-plan")
   }
  }
 }
}

private struct PourGauge: View {
 let volume: Int
 let color: Color
 let onPick: (Int) -> Void
 @Environment(\.accessibilityReduceMotion) private var reduceMotion

 private let capacity = 1500

 var body: some View {
  VStack(spacing: 0) {
   GeometryReader { geometry in
    GaugeDrawing(fill: CGFloat(volume) / CGFloat(capacity), capacity: capacity, color: color)
     .animation(reduceMotion ? nil : .easeInOut(duration: 0.32), value: volume)
     .contentShape(Rectangle())
     .gesture(SpatialTapGesture().onEnded { event in
      let level = (geometry.size.height - 14 - event.location.y) / (geometry.size.height - 29)
      let milliliters = Int((level * CGFloat(capacity) / 25).rounded()) * 25
      onPick(min(capacity, max(100, milliliters)))
     })
   }
   Text(B7.volume(volume)).font(.system(.title2, design: .monospaced).weight(.semibold))
    .contentTransition(.numericText()).padding(.bottom, 9).foregroundStyle(JuiceBar.lime)
  }.background(Color(q9: "3D2840"), in: .rect(cornerRadius: 13))
   .accessibilityElement(children: .ignore)
   .accessibilityLabel(qL("glass.volume")).accessibilityValue(B7.volume(volume))
   .accessibilityIdentifier("pour-gauge")
   .accessibilityAdjustableAction { direction in
    switch direction {
    case .increment: onPick(min(capacity, volume + 25))
    case .decrement: onPick(max(100, volume - 25))
    @unknown default: break
    }
   }
 }
}

private struct GaugeDrawing: View, Animatable {
 var fill: CGFloat
 let capacity: Int
 let color: Color
 var animatableData: CGFloat {
  get { fill }
  set { fill = newValue }
 }

 var body: some View {
  Canvas { context, size in
   let left = size.width * 0.13
   let right = size.width * 0.69
   let top: CGFloat = 15
   let bottom = size.height - 14
   let rulerHeight = bottom - top
   let lip = CGRect(x: left - 3, y: top - 4, width: right - left + 6, height: 8)
   let liquidTop = bottom - rulerHeight * max(0, min(fill, 1))

   let glass = Path { path in
    path.move(to: CGPoint(x: left, y: top))
    path.addLine(to: CGPoint(x: left + 8, y: bottom - 8))
    path.addQuadCurve(to: CGPoint(x: left + 18, y: bottom),
                     control: CGPoint(x: left + 9, y: bottom))
    path.addLine(to: CGPoint(x: right - 18, y: bottom))
    path.addQuadCurve(to: CGPoint(x: right - 8, y: bottom - 8),
                     control: CGPoint(x: right - 9, y: bottom))
    path.addLine(to: CGPoint(x: right, y: top))
    path.closeSubpath()
   }
   context.fill(glass, with: .color(JuiceBar.cream.opacity(0.08)))
   context.drawLayer { liquid in
    liquid.clip(to: glass)
    let area = CGRect(x: left, y: liquidTop, width: right - left, height: bottom - liquidTop)
    liquid.fill(Path(area), with: .linearGradient(
     Gradient(colors: [color.opacity(0.88), color, JuiceBar.coral.opacity(0.64)]),
     startPoint: CGPoint(x: left, y: liquidTop), endPoint: CGPoint(x: right, y: bottom)))
    liquid.fill(Path(ellipseIn: CGRect(x: left, y: liquidTop - 3, width: right - left, height: 7)),
                with: .color(JuiceBar.peach.opacity(0.65)))
    for index in 0..<13 {
     let position = CGFloat((index * 37 + 13) % 91) / 100
     let y = liquidTop + area.height * CGFloat((index * 19 + 10) % 89) / 100
     let x = left + (right - left) * position
     let diameter: CGFloat = index.isMultiple(of: 3) ? 4 : 2
     liquid.fill(Path(ellipseIn: CGRect(x: x, y: y, width: diameter, height: diameter)),
                 with: .color(JuiceBar.cream.opacity(0.30)))
    }
   }
   context.stroke(glass, with: .color(JuiceBar.cream.opacity(0.83)), lineWidth: 1.5)
   context.stroke(Path(ellipseIn: lip), with: .color(JuiceBar.cream.opacity(0.58)), lineWidth: 1.2)
   let minor = 50
   let major = 250
   for mark in stride(from: minor, through: capacity, by: minor) {
    let y = bottom - rulerHeight * CGFloat(mark) / CGFloat(capacity)
    let labeled = mark.isMultiple(of: major)
    let tick = Path { path in
     path.move(to: CGPoint(x: right - (labeled ? 20 : 10), y: y))
     path.addLine(to: CGPoint(x: right - 1, y: y))
    }
    context.stroke(tick, with: .color(JuiceBar.cream.opacity(labeled ? 0.94 : 0.48)), lineWidth: 1)
    if labeled {
     context.draw(Text(mark.formatted(.number.grouping(.never).locale(AppLanguage.locale)))
                   .font(.system(size: 10, weight: .medium, design: .monospaced))
                   .foregroundStyle(JuiceBar.cream),
                  at: CGPoint(x: right + 5, y: y), anchor: .leading)
    }
   }
  }
 }
}

private struct IngredientSwap: Hashable, Identifiable {
 let from: String
 let to: String
 var id: Self { self }
 var label: String { "\(B7.ingredients[from]?.n ?? from) → \(B7.ingredients[to]?.n ?? to)" }

 func applying(to items: [Q4]) -> [Q4] {
  items.map { $0.ingredient == from ? Q4(ingredient: to, amount: $0.amount) : $0 }
 }

 #if DEBUG && targetEnvironment(simulator)
 static let captureCherries = Self(from: CaptureScreen.strawberryID, to: "cherry")
 #endif
}

#if DEBUG && targetEnvironment(simulator)
extension M4 {
 func seedCapture(_ screen: CaptureScreen) {
  switch screen {
  case .recipes:
   break
  case .fridge, .workbench, .journal:
   s.fridge = ["strawberry", "mango", "yogurt", "water", "cherry"]
   s.exclusions = ["blueberry"]
   if screen == .journal,
      let recipe = B7.aV.first(where: { $0.id == CaptureScreen.strawberryID }),
      let items = recipe.pantryVersion(stock: s.fridge, excluding: s.exclusions) {
    let swapped = IngredientSwap.captureCherries.applying(to: items)
    _ = logBlend(recipe, volume: CaptureScreen.volume, items: swapped)
   }
  case .planner, .shopping:
   let week = B7.week()
   dP(CaptureScreen.strawberryID, week[0], 0, 2)
   dP("mango", week[0], 1, 1)
   if screen == .shopping {
    bA(CaptureScreen.strawberryID, 1)
    note = nil
    if let (ingredient, amount) = s.cB(week, missingOnly: false).first(where: { $0.0.id == CaptureScreen.strawberryID }) {
     s.checked.insert(S7.checkKey(week[0], ingredient, amount))
    }
   }
  }
 }
}
#endif

struct P5:View {
 @EnvironmentObject var m:M4;@Binding var selected:W8?
 @State var offset=0;@State var date=Date();@State var choose=false;@State var slot=0;@State var servings=1
 var dates:[Date]{B7.week(offset:offset)}
 var body:some View {
  ScrollView{VStack(alignment:.leading,spacing:20){
   W1(offset:$offset)
   Text(qL("planner.intro")).foregroundStyle(.secondary)
   ForEach(dates,id:\.self){d in VStack(alignment:.leading,spacing:12){Text(d.formatted(.dateTime.weekday(.wide).day().month(.abbreviated).locale(AppLanguage.locale))).font(.headline).foregroundStyle(Calendar.current.isDateInToday(d) ? Color.r9:.i9)
    ForEach(0..<2){s in
     if let (id,n)=m.s.mP(d,s),let r=B7.aV.first(where:{$0.id==id}) {
      HStack{Button{selected=r}label:{HStack{Image(r.picture).resizable().scaledToFill().frame(width:50,height:54).clipped().clipShape(RoundedRectangle(cornerRadius:9)).accessibilityHidden(true);VStack(alignment:.leading,spacing:4){Text(qL(s==0 ? "morning":"afternoon")).font(.caption).foregroundStyle(.secondary);Text(r.n).font(.subheadline.weight(.semibold));Text("\(qL("servings")): \(AppLanguage.number(n))").font(.caption).foregroundStyle(.secondary)}}.foregroundStyle(Color.i9)}.buttonStyle(.plain);Spacer();Menu{Button(qL("plan.change")){date=d;slot=s;servings=n;choose=true};Button(qL("reminders.export")){Task{await m.dR(r,d,s)}};Button(qL("remove"),role:.destructive){m.dP(nil,d,s)}}label:{Image(systemName:"ellipsis.circle").frame(width:44,height:44)}.accessibilityLabel(qL("plan.actions"))}
     } else {Button{date=d;slot=s;servings=1;choose=true}label:{HStack{Image(systemName:"plus.circle.fill");Text(qL(s==0 ? "morning":"afternoon"));Spacer();Text(qL("plan.choose")).font(.caption)}}.padding(.vertical,12).accessibilityIdentifier("plan-empty-\(B7.day(d))-\(s)")}
    }
   }.padding(16).background(.white,in:RoundedRectangle(cornerRadius:20))}
  }.padding(20).frame(maxWidth:900).frame(maxWidth:.infinity)}.background(Color.c9).navigationTitle(qL("planner"))
   .sheet(isPresented:$choose){NavigationStack{List{Section{Stepper("\(qL("servings")): \(AppLanguage.number(servings))",value:$servings,in:1...8)};ForEach(B7.aV){r in Button{m.dP(r.id,date,slot,servings);choose=false}label:{K5(r:r)}.buttonStyle(.plain)}}.navigationTitle(qL("plan.choose")).toolbar{ToolbarItem(placement:.topBarTrailing){Button(qL("cancel")){choose=false}}}}}
 }
}
struct W1:View {
 @Binding var offset:Int
 var days:[Date]{B7.week(offset:offset)}
 var body:some View {HStack{Button{offset-=1}label:{Image(systemName:"chevron.left").frame(width:44,height:44)}.disabled(offset <= -52).accessibilityLabel(qL("week.previous"));Spacer();Button{offset=0}label:{VStack(spacing:3){Text(qL(offset==0 ? "week.current":"week" )).font(.headline);Text("\(days.first!.formatted(.dateTime.month(.abbreviated).day().locale(AppLanguage.locale))) – \(days.last!.formatted(.dateTime.month(.abbreviated).day().year().locale(AppLanguage.locale)))").font(.caption).foregroundStyle(.secondary)}};Spacer();Button{offset+=1}label:{Image(systemName:"chevron.right").frame(width:44,height:44)}.disabled(offset>=52).accessibilityLabel(qL("week.next"))}.padding(6).background(.white,in:RoundedRectangle(cornerRadius:15))}
}
struct S7:View {
 @EnvironmentObject var m:M4
 @State var offset=0;@State var missing=true;@State var clear=false
 #if DEBUG && targetEnvironment(simulator)
 init() {
  if CaptureScreen.current == .shopping { _missing = State(initialValue: false) }
 }
 #endif
 var rows:[(J9,Double)]{m.s.cB(B7.week(offset:offset),missingOnly:missing)}
 static func checkKey(_ weekStart: Date, _ ingredient: J9, _ amount: Double) -> String {
  "\(B7.day(weekStart)):\(ingredient.id):\(amount)"
 }
 func cK(_ i:J9,_ n:Double)->String {Self.checkKey(B7.week(offset:offset)[0], i, n)}
 var share:String {qL("shopping")+"\n"+rows.map{ "\(m.s.checked.contains(cK($0.0,$0.1)) ? "✓":"□") \($0.0.n): \(B7.quantity($0.1, unit: $0.0.unit))"}.joined(separator:"\n")}
 var body:some View {
  ScrollView{VStack(alignment:.leading,spacing:20){W1(offset:$offset);Text(qL("shopping.intro")).font(.subheadline).foregroundStyle(.secondary);Toggle(qL("shopping.missing"),isOn:$missing).tint(.r9)
   if !m.s.basket.isEmpty {VStack(alignment:.leading,spacing:12){HStack{Text(qL("shopping.extra")).font(.headline);Spacer();Button(qL("clear")){clear=true}};ForEach(m.s.basket.keys.sorted(),id:\.self){id in if let r=B7.aV.first(where:{$0.id==id}){HStack{Text(r.n);Spacer();Stepper("\(AppLanguage.number(m.s.basket[id] ?? 0))",value:Binding(get:{m.s.basket[id] ?? 0},set:{if $0==0{m.s.basket.removeValue(forKey:id)}else{m.s.basket[id]=$0};m.s.checked=[];m.xE()}),in:0...Int.max).fixedSize()}}}}.padding(16).background(.white,in:RoundedRectangle(cornerRadius:18))}
   if rows.isEmpty {E4(symbol:"basket",title:"shopping.empty",detail:"shopping.hint")}
   VStack(spacing:0){ForEach(rows,id:\.0.id){i,n in
    Button{if m.s.checked.contains(cK(i,n)){m.s.checked.remove(cK(i,n))}else{m.s.checked.insert(cK(i,n))};m.xE()}label:{HStack(spacing:12){Image(systemName:m.s.checked.contains(cK(i,n)) ? "checkmark.circle.fill":"circle").font(.title3);Text(i.n).strikethrough(m.s.checked.contains(cK(i,n)));Spacer();Text(B7.quantity(n, unit: i.unit)).font(.subheadline).foregroundStyle(.secondary)}.foregroundStyle(m.s.checked.contains(cK(i,n)) ? Color.secondary:Color.i9).padding(16)}.buttonStyle(.plain).accessibilityIdentifier("shop-\(i.id)")
    #if DEBUG && targetEnvironment(simulator)
    .captureScrollTarget("shopping-capture-item", enabled: CaptureScreen.current == .shopping && i.id == CaptureScreen.strawberryID)
    #endif
    Divider().padding(.leading,16)
   }}.background(.white,in:RoundedRectangle(cornerRadius:20))
   if !rows.isEmpty {ShareLink(item:share){Label(qL("share"),systemImage:"square.and.arrow.up").frame(maxWidth:.infinity).padding(12)}.buttonStyle(.bordered);Button(qL("shopping.uncheck")){m.s.checked=[];m.xE()}.frame(maxWidth:.infinity)}
  }.padding(20).frame(maxWidth:900).frame(maxWidth:.infinity)}
  #if DEBUG && targetEnvironment(simulator)
  .captureScroll(to: CaptureScreen.current == .shopping ? "shopping-capture-item" : nil)
  #endif
  .background(Color.c9).navigationTitle(qL("shopping")).confirmationDialog(qL("shopping.clear"),isPresented:$clear,titleVisibility:.visible){Button(qL("clear"),role:.destructive){m.s.basket=[:];m.s.checked=[];m.xE()}}
 }
}
struct F8:View {
 @EnvironmentObject var m:M4;@Binding var selected:W8?
 var body:some View{ScrollView{VStack(alignment:.leading,spacing:18){Text(qL("favorites.intro")).foregroundStyle(.secondary);if m.s.nF.isEmpty{E4(symbol:"heart",title:"favorites.empty",detail:"favorites.hint")};LazyVGrid(columns:[GridItem(.adaptive(minimum:270))],spacing:18){ForEach(B7.aV.filter{m.s.nF.contains($0.id)}){r in Button{selected=r}label:{K5(r:r,favorite:true)}.buttonStyle(.plain)}}}.padding(20).frame(maxWidth:1100).frame(maxWidth:.infinity)}.background(Color.c9).navigationTitle(qL("favorites"))}
}
struct C6:View {
 @EnvironmentObject var m:M4;@Environment(\.dismiss) var dismiss
 @State var previews=false
 func bool(_ kp:WritableKeyPath<F6,Bool>,_ schedule:Bool=false)->Binding<Bool> {Binding(get:{m.s[keyPath:kp]},set:{m.s[keyPath:kp]=$0;m.xE(schedule)})}
 func int(_ kp:WritableKeyPath<F6,Int>)->Binding<Int>{Binding(get:{m.s[keyPath:kp]},set:{m.s[keyPath:kp]=$0;m.xE(true)})}
 var body:some View {Form{
  Section{Text(qL("notifications.intro"));Toggle(qL("daily.title"),isOn:bool(\.daily,true));Picker(qL("daily.time"),selection:int(\.dailyHour)){ForEach(6..<23){h in Text(AppLanguage.clock(h)).tag(h)}};Toggle(qL("water.title"),isOn:bool(\.water,true));if m.s.water{Picker(qL("water.interval"),selection:int(\.interval)){ForEach(1...4,id:\.self){n in Text(AppLanguage.hours(n)).tag(n)}};Picker(qL("water.start"),selection:Binding(get:{m.s.start},set:{m.s.start=$0;m.s.end=max(m.s.end,$0);m.xE(true)})){ForEach(6..<23){h in Text(AppLanguage.clock(h)).tag(h)}};Picker(qL("water.end"),selection:Binding(get:{m.s.end},set:{m.s.end=$0;m.xE(true)})){ForEach(m.s.start..<24,id:\.self){h in Text(AppLanguage.clock(h)).tag(h)}}};Text(qL(m.s.granted == true ? "notifications.on":"notifications.off")).font(.footnote).foregroundStyle(.secondary);Button(qL("notifications.enable")){Task{await m.qU(true)}};Button(qL("system.settings")){if let u=URL(string:UIApplication.openSettingsURLString){UIApplication.shared.open(u)}}}header:{Text(qL("notifications"))}footer:{Text(qL("notifications.horizon"))}
   F357d5(encode: m.prepare357d5, apply: m.accept357d5)
  Section{Button(qL("widgets.preview")){previews=true};Text(qL("widgets.help")).font(.footnote)}header:{Text(qL("widgets"))}
  Section{Text(qL("privacy.body"));Text(qL("nutrition.disclaimer"));Text(qL("reminders.privacy"));Text(JuiceBar.brand + " · 1.3.3 (17)").foregroundStyle(.secondary).accessibilityIdentifier("settings-brand")}header:{Text(qL("privacy"))}
 }.alert(qL("notice"),isPresented:Binding(get:{m.note != nil && !previews},set:{if !$0{m.note=nil}})){Button(qL("ok")){m.note=nil}}message:{Text(m.note ?? "")}.navigationTitle(qL("settings")).toolbar{ToolbarItem(placement:.topBarTrailing){Button(qL("done")){dismiss()}}}.sheet(isPresented:$previews){NavigationStack{N3().navigationTitle(qL("widgets.preview")).toolbar{ToolbarItem(placement:.topBarTrailing){Button(qL("done")){previews=false}}}}}
 }
}

import UniformTypeIdentifiers

private struct F357d5:View {
 let encode:() throws -> Data
 let apply:(Data) throws -> Void
 @State private var exporting=false
 @State private var importing=false
 @State private var document:Envelope?
 @State private var status=""
 private struct Envelope:FileDocument {
  static var readableContentTypes:[UTType]{[.json]}
  let contents:Data
  init(contents:Data){self.contents=contents}
  init(configuration:ReadConfiguration)throws{guard let data=configuration.file.regularFileContents else{throw CocoaError(.fileReadCorruptFile)};contents=data}
  func fileWrapper(configuration:WriteConfiguration)throws->FileWrapper{FileWrapper(regularFileWithContents:contents)}
 }
 var body:some View {
  VStack(alignment:.leading,spacing:12){
   Button {do {let payload=try encode();let obj=try JSONSerialization.jsonObject(with:payload,options:[.fragmentsAllowed])
    document=Envelope(contents:try JSONSerialization.data(withJSONObject:["format":"com.smoothiebook.app/1","payload":obj]));status="";exporting=true
   }catch{status=qL("file.error")}} label:{Label(qL("file.export"),systemImage:"square.and.arrow.up")}.buttonStyle(.borderless)
   Button {importing=true} label:{Label(qL("file.import"),systemImage:"square.and.arrow.down")}.buttonStyle(.borderless)
   if !status.isEmpty{Text(status).font(.footnote).foregroundStyle(.secondary)}
  }.fileExporter(isPresented:$exporting,document:document,contentType:.json,defaultFilename:JuiceBar.brand + " - " + qL("file.records")){
   if case .failure=$0{status=qL("file.error")}
  }.fileImporter(isPresented:$importing,allowedContentTypes:[.json]){
   do {let url=try $0.get();let scoped=url.startAccessingSecurityScopedResource();defer{if scoped{url.stopAccessingSecurityScopedResource()}}
    guard let size=try url.resourceValues(forKeys:[.fileSizeKey]).fileSize,size>0,size<100_000_000 else{throw CocoaError(.fileReadTooLarge)}
    let raw=try JSONSerialization.jsonObject(with:Data(contentsOf:url))
    guard let envelope=raw as? [String:Any],envelope["format"] as? String=="com.smoothiebook.app/1",let payload=envelope["payload"] else{throw CocoaError(.fileReadCorruptFile)}
    try apply(JSONSerialization.data(withJSONObject:payload,options:[.fragmentsAllowed]));status=qL("file.imported")
   }catch{status=qL("file.error")}
  }
 }
}

private struct BlendJournal: View {
 @EnvironmentObject private var model: M4
 @Environment(\.dismiss) private var dismiss
 @State private var section = 0
 #if DEBUG && targetEnvironment(simulator)
 @State private var captureExpansion: [UUID: Bool] = [:]
 #endif

 private let calendar: Calendar = {
  var calendar = Calendar(identifier: .gregorian)
  calendar.locale = AppLanguage.locale
  return calendar
 }()
 private var currentMonth: Int { calendar.component(.month, from: Date()) }
 private var year: Int { calendar.component(.year, from: Date()) }

 var body: some View {
  VStack(spacing: 0) {
   Picker(qL("journal"), selection: $section) {
    Text(qL("journal.history")).tag(0)
    Text(qL("journal.seasonal.tab")).tag(1)
    Text(qL("journal.cards.tab")).tag(2)
   }.pickerStyle(.segmented).padding()
   ScrollView {
    VStack(alignment: .leading, spacing: 18) {
     switch section {
     case 1: challenges
     case 2: cards
     default: history
     }
    }.padding(20).frame(maxWidth: 720).frame(maxWidth: .infinity, alignment: .center)
   }
   #if DEBUG && targetEnvironment(simulator)
   .captureScroll(to: CaptureScreen.current == .journal ? "journal-capture-entry" : nil)
   #endif
  }.background(JuiceBar.paper).foregroundStyle(JuiceBar.ink).navigationTitle(qL("journal")).toolbar {
   ToolbarItem(placement: .topBarTrailing) { Button(qL("done")) { dismiss() } }
  }
 }

 @ViewBuilder private var history: some View {
  VStack(alignment: .leading, spacing: 8) {
   journalHeading("journal.stock")
   if model.s.usedStock.isEmpty { Text(qL("journal.stock.empty")).foregroundStyle(.secondary) }
   ForEach(model.s.usedStock, id: \.0.id) { ingredient, amount in
    LabeledContent(ingredient.n, value: B7.quantity(amount, unit: ingredient.unit))
     .padding(.vertical, 7).accessibilityIdentifier("used-\(ingredient.id)")
    Divider()
   }
  }
  LazyVStack(alignment: .leading, spacing: 10) {
   journalHeading("journal.history")
   if model.s.blends.isEmpty { Text(qL("journal.empty")).foregroundStyle(.secondary) }
   ForEach(model.s.blends.reversed()) { record in
    disclosure(for: record)
     .padding(14).background(JuiceBar.peach.opacity(0.65), in: .rect(cornerRadius: 10))
     .accessibilityIdentifier("blend-record")
     #if DEBUG && targetEnvironment(simulator)
     .captureScrollTarget("journal-capture-entry", enabled: CaptureScreen.current == .journal && record.id == model.s.blends.last?.id)
     #endif
   }
  }
 }

 private func disclosure(for record: BlendRecord) -> some View {
  let name = B7.aV.first { $0.id == record.recipeID }?.n ?? record.recipeID
  return Group {
   #if DEBUG && targetEnvironment(simulator)
   if CaptureScreen.current == .journal {
    DisclosureGroup(isExpanded: Binding(
     get: { captureExpansion[record.id] ?? (record.id == model.s.blends.last?.id) },
     set: { captureExpansion[record.id] = $0 }
    )) { recordDetails(record) } label: { recordLabel(record, name: name) }
   } else {
    DisclosureGroup { recordDetails(record) } label: { recordLabel(record, name: name) }
   }
   #else
   DisclosureGroup { recordDetails(record) } label: { recordLabel(record, name: name) }
   #endif
  }
 }

 @ViewBuilder private func recordDetails(_ record: BlendRecord) -> some View {
  ForEach(record.amounts, id: \.ingredient) { item in
   if let ingredient = B7.ingredients[item.ingredient] {
    LabeledContent(ingredient.n, value: B7.quantity(item.amount, unit: ingredient.unit))
   }
  }
  Text(record.technique.title).font(.footnote).foregroundStyle(.secondary)
 }

 private func recordLabel(_ record: BlendRecord, name: String) -> some View {
  VStack(alignment: .leading, spacing: 4) {
   Text(name).font(.headline)
   Text("\(B7.volume(record.volume)) · \(record.date.formatted(.dateTime.year().month(.abbreviated).day().hour().minute().locale(AppLanguage.locale)))")
    .font(.subheadline).foregroundStyle(.secondary)
  }
 }

 private func journalHeading(_ key: String) -> some View {
  Text(qL(key)).font(.system(.title2, design: .serif).weight(.semibold))
   .accessibilityAddTraits(.isHeader)
 }

 @ViewBuilder private var challenges: some View {
  VStack(alignment: .leading, spacing: 12) {
   journalHeading("journal.seasonal")
   let all = SeasonalChallenge.all
   ForEach(Array(all.dropFirst(currentMonth - 1)) + Array(all.prefix(currentMonth - 1))) { challenge in
    let progress = challenge.progress(in: model.s.blends, year: year, calendar: calendar)
    VStack(alignment: .leading, spacing: 7) {
     Text(calendar.monthSymbols[challenge.month - 1]).font(.caption).foregroundStyle(.secondary)
     Text(challenge.title).font(.headline)
     Text(AppLanguage.format("challenge.rule", B7.ingredients[challenge.ingredient]?.n ?? ""))
      .font(.subheadline)
     if let texture = challenge.texture { Text(texture.label).font(.subheadline).foregroundStyle(.secondary) }
     ProgressView(value: Double(progress), total: Double(challenge.target))
     Text("\(AppLanguage.number(progress))/\(AppLanguage.number(challenge.target))").font(.caption.monospacedDigit())
    }.padding(.vertical, 4)
   }
  }
 }

 @ViewBuilder private var cards: some View {
  VStack(alignment: .leading, spacing: 12) {
   journalHeading("journal.cards")
   ForEach(BlendTechnique.allCases) { technique in
    let practiced = model.s.practiceCount(for: technique)
    let earned = practiced >= 2
    VStack(alignment: .leading, spacing: 8) {
     Label(technique.title, systemImage: earned ? technique.symbol : "lock")
      .font(.title3.bold()).foregroundStyle(earned ? Color.r9 : Color.secondary)
     Text(technique.instruction)
     Text(earned ? qL("journal.earned") : qL("journal.card.rule") + " \(AppLanguage.number(practiced))/\(AppLanguage.number(2))")
      .font(.footnote).foregroundStyle(.secondary)
    }.padding(.vertical, 10)
   }
  }
 }
}

private struct PourIntroduction: View {
 let finish: (Bool) -> Void
 @Environment(\.accessibilityReduceMotion) private var reduceMotion
 @Environment(\.dynamicTypeSize) private var typeSize
 @State private var page = 0
 @State private var drag = 0.0

 private let titles = ["intro.fruit.title", "intro.blend.title", "intro.pour.title"]
 private let details = ["intro.fruit.detail", "intro.blend.detail", "intro.pour.detail"]
 private var progress: Double { min(2, max(0, Double(page) + drag)) }

 var body: some View {
  GeometryReader { available in
   let wide = available.size.width >= 700 && available.size.height < 670 && !typeSize.isAccessibilitySize
   let artHeight = wide ? min(available.size.height * 0.67, 440) : min(available.size.height * 0.51, 470)
   ScrollView {
    VStack(spacing: 8) {
     HStack {
      Text(JuiceBar.brand).font(.system(.title3, design: .serif).weight(.semibold))
       .accessibilityIdentifier("intro-brand")
      Spacer()
      Button(qL("intro.skip")) { finish(false) }
       .font(.subheadline.weight(.semibold)).padding(.horizontal, 12).frame(minHeight: 44)
       .accessibilityIdentifier("intro-skip")
     }
     let layout = wide ? AnyLayout(HStackLayout(spacing: 26)) : AnyLayout(VStackLayout(spacing: 8))
     layout {
      FruitMorph(progress: progress)
       .frame(height: max(150, artHeight)).frame(maxWidth: 570)
       .contentShape(Rectangle())
       .gesture(carouselDrag(width: min(available.size.width, 570)))
       .accessibilityHidden(true)
      VStack(spacing: 13) {
       Text(qL(titles[page])).font(.system(.largeTitle, design: .serif).weight(.semibold))
        .accessibilityAddTraits(.isHeader).accessibilityIdentifier("intro-title")
       Text(qL(details[page])).font(.body).foregroundStyle(JuiceBar.ink.opacity(0.82))
      }.multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
       .frame(maxWidth: 490).padding(.bottom, 14)
     }
     controls
    }.padding(.horizontal, 22).padding(.vertical, 10)
     .frame(minHeight: available.size.height, alignment: .center)
     .frame(maxWidth: 1060).frame(maxWidth: .infinity)
   }.scrollBounceBehavior(.basedOnSize)
  }.foregroundStyle(JuiceBar.ink).tint(JuiceBar.ink)
   .background { IntroBackdrop(progress: progress).ignoresSafeArea() }
 }

 private var controls: some View {
  VStack(spacing: 9) {
   HStack(spacing: 0) {
    ForEach(titles.indices, id: \.self) { index in
     Button { go(to: index) } label: {
      Capsule().fill(index == page ? JuiceBar.ink : JuiceBar.ink.opacity(0.28))
       .frame(width: index == page ? 23 : 8, height: 7)
       .frame(width: 44, height: 44)
     }.buttonStyle(.plain).accessibilityLabel(qL(titles[index]))
      .accessibilityAddTraits(index == page ? .isSelected : [])
      .accessibilityIdentifier("intro-step-\(index + 1)")
    }
   }
   HStack(spacing: 12) {
    if page > 0 {
     Button(qL("intro.back")) { go(to: page - 1) }
      .font(.subheadline.weight(.semibold)).padding(.horizontal, 12).frame(minHeight: 46)
      .accessibilityIdentifier("intro-back")
    }
    Button {
     if page == 2 { finish(true) } else { go(to: page + 1) }
    } label: {
     HStack(spacing: 12) {
      Text(qL(page == 2 ? "intro.start" : "intro.next"))
      Image(systemName: "arrow.forward").accessibilityHidden(true)
     }.font(.headline).frame(maxWidth: .infinity, minHeight: 52)
      .foregroundStyle(JuiceBar.cream).background(JuiceBar.ink, in: Capsule())
    }.buttonStyle(.plain).accessibilityIdentifier(page == 2 ? "intro-start" : "intro-next")
   }.frame(maxWidth: 390)
  }
 }

 private func carouselDrag(width: CGFloat) -> some Gesture {
  DragGesture(minimumDistance: 12)
   .onChanged { value in
    guard !reduceMotion, abs(value.translation.width) > abs(value.translation.height) else { return }
    drag = -Double(value.translation.width / max(200, width * 0.69))
   }
   .onEnded { value in
    let x = value.translation.width
    guard abs(x) > abs(value.translation.height), abs(x) > 40 else {
     go(to: page)
     return
    }
    go(to: min(2, max(0, page + (x < 0 ? 1 : -1))))
   }
 }

 private func go(to index: Int) {
  withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.39)) {
   page = index
   drag = 0
  }
 }
}

private struct IntroBackdrop: View, Animatable {
 var progress: Double
 var animatableData: Double {
  get { progress }
  set { progress = newValue }
 }

 var body: some View {
  let palette = [SIMD3(1.0, 0.75, 0.57), SIMD3(1.0, 0.64, 0.70), SIMD3(0.89, 0.95, 0.62)]
  let start = min(1, max(0, Int(progress)))
  let amount = min(1, max(0, progress - Double(start)))
  let rgb = palette[start] + (palette[start + 1] - palette[start]) * amount
  LinearGradient(colors: [Color(red: rgb.x, green: rgb.y, blue: rgb.z), JuiceBar.paper],
                 startPoint: .topTrailing, endPoint: .bottomLeading)
 }
}

private struct FruitMorph: View, Animatable {
 var progress: Double
 var animatableData: Double {
  get { progress }
  set { progress = newValue }
 }

 private let segmentColors = ["FFCB6D", "FF9A57", "F96660", "FFC988", "EB546A", "FFE88A", "FC835D", "FFAD66"]
 private var mix: Double { min(1, max(0, progress)) }
 private var pour: Double { min(1, max(0, progress - 1)) }

 var body: some View {
  Canvas { context, canvas in
   let scale = min(canvas.width, canvas.height)
   let center = CGPoint(x: canvas.width / 2, y: canvas.height * 0.52)
   let outline = contour(center: center, scale: scale)
   let rim = CGRect(x: center.x - scale * 0.29, y: center.y - scale * 0.369, width: scale * 0.58, height: scale * 0.075)

   for index in 0..<3 {
    let radius = scale * (0.39 + CGFloat(index) * 0.046)
    let circle = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
    context.stroke(Path(ellipseIn: circle), with: .color(JuiceBar.ink.opacity(0.17)),
                   style: StrokeStyle(lineWidth: 1, dash: index == 1 ? [1.5, 6] : []))
   }
   let shadow = CGRect(x: center.x - scale * 0.29, y: center.y + scale * 0.35,
                       width: scale * 0.58, height: scale * 0.063)
   context.fill(Path(ellipseIn: shadow), with: .color(JuiceBar.ink.opacity(0.13)))
   context.fill(outline, with: .color(Color(q9: "FFBD68").opacity(1 - pour * 0.58)))
   context.drawLayer { layers in
    layers.clip(to: outline)
    fruitSegments(in: layers, center: center, scale: scale)
    swirl(in: layers, center: center, scale: scale)
    liquid(in: layers, center: center, scale: scale)
   }
   context.stroke(outline, with: .color(JuiceBar.ink), lineWidth: 2)
   context.stroke(Path(ellipseIn: rim), with: .color(JuiceBar.ink.opacity(pour)), lineWidth: 2)
   garnish(in: context, center: center, scale: scale)
  }
 }

 private func contour(center: CGPoint, scale: CGFloat) -> Path {
  Path { path in
   for index in 0...128 {
    let angle = Double(index) / 128 * 2 * .pi
    let x = cos(angle), y = sin(angle)
    let radius = 0.307 + 0.017 * mix * cos(3 * angle + mix * 3)
    let edge = min(0.30 / max(abs(x), 0.001), 0.33 / max(abs(y), 0.001))
    let glassX = x * edge * (0.87 - 0.15 * y)
    let glassY = y * edge
    let point = CGPoint(x: center.x + scale * (x * radius * (1 - pour) + glassX * pour),
                        y: center.y + scale * (y * radius * (1 - pour) + glassY * pour))
    if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
   }
   path.closeSubpath()
  }
 }

 private func fruitSegments(in context: GraphicsContext, center: CGPoint, scale: CGFloat) {
  let rotated = mix * 1.22
  for index in segmentColors.indices {
   let start = Double(index) / 8 * 2 * .pi + rotated
   let end = start + .pi / 4
   let midpoint = (start + end) / 2
   let offset = sin(.pi * mix) * scale * 0.102
   let core = CGPoint(x: center.x + cos(midpoint) * offset, y: center.y + sin(midpoint) * offset)
   let wedge = Path { path in
    path.move(to: core)
    path.addArc(center: core, radius: scale * 0.292, startAngle: .radians(start + 0.041),
                endAngle: .radians(end - 0.041), clockwise: false)
    path.closeSubpath()
   }
   context.fill(wedge, with: .color(Color(q9: segmentColors[index]).opacity(1 - mix)))
   let pip = CGPoint(x: core.x + scale * 0.18 * cos(midpoint), y: core.y + scale * 0.18 * sin(midpoint))
   context.fill(Path(ellipseIn: CGRect(x: pip.x - 3, y: pip.y - 3, width: 6, height: 6)),
                with: .color(JuiceBar.cream.opacity((1 - mix) * 0.8)))
  }
 }

 private func swirl(in context: GraphicsContext, center: CGPoint, scale: CGFloat) {
  for stripe in 0..<7 {
   let strand = Path { path in
    for point in 0...85 {
     let fraction = Double(point) / 85
     let angle = fraction * 6.1 + Double(stripe) * 2 * .pi / 7 + mix * 2.2 + pour * 4
     let radius = scale * fraction * (0.38 + pour * 0.13)
     let position = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
     if point == 0 { path.move(to: position) } else { path.addLine(to: position) }
    }
   }
   context.stroke(strand, with: .color(Color(q9: segmentColors[stripe]).opacity(mix * (1 - pour))),
                  style: StrokeStyle(lineWidth: scale * (0.05 + mix * 0.036), lineCap: .round))
  }
 }

 private func liquid(in context: GraphicsContext, center: CGPoint, scale: CGFloat) {
  let top = center.y + scale * (0.31 - pour * 0.53)
  let fill = CGRect(x: center.x - scale * 0.37, y: top, width: scale * 0.74, height: scale * 0.70)
  context.fill(Path(fill), with: .linearGradient(
   Gradient(colors: [Color(q9: "F7798C").opacity(pour), JuiceBar.coral.opacity(pour)]),
   startPoint: CGPoint(x: fill.midX, y: top), endPoint: CGPoint(x: fill.midX, y: fill.maxY)))
  let surface = CGRect(x: fill.minX, y: top - scale * 0.026, width: fill.width, height: scale * 0.052)
  context.fill(Path(ellipseIn: surface), with: .color(JuiceBar.peach.opacity(pour * 0.9)))
  for mark in 1...9 {
   let y = center.y + scale * (0.27 - CGFloat(mark) * 0.058)
   let edge = center.x + scale * 0.21
   let tick = Path { path in
    path.move(to: CGPoint(x: edge - scale * (mark.isMultiple(of: 3) ? 0.08 : 0.045), y: y))
    path.addLine(to: CGPoint(x: edge, y: y))
   }
   context.stroke(tick, with: .color(JuiceBar.ink.opacity(pour * 0.75)), lineWidth: 1.4)
   if mark.isMultiple(of: 3) {
    context.draw(Text(AppLanguage.number(mark / 3 * 250)).font(.system(.caption2, design: .monospaced))
     .foregroundStyle(JuiceBar.ink.opacity(pour)), at: CGPoint(x: edge + scale * 0.08, y: y))
   }
  }
 }

 private func garnish(in context: GraphicsContext, center: CGPoint, scale: CGFloat) {
  let x = center.x - scale * (0.11 + mix * 0.21)
  let y = center.y - scale * (0.26 + mix * 0.03)
  let leaf = Path { path in
   path.move(to: CGPoint(x: x, y: y))
   path.addQuadCurve(to: CGPoint(x: x - scale * 0.24, y: y - scale * 0.11),
                    control: CGPoint(x: x - scale * 0.11, y: y - scale * 0.20))
   path.addQuadCurve(to: CGPoint(x: x, y: y),
                    control: CGPoint(x: x - scale * 0.21, y: y + scale * 0.014))
  }
  context.fill(leaf, with: .color(Color(q9: "8CA941").opacity(1 - mix)))
  context.stroke(leaf, with: .color(JuiceBar.ink.opacity(1 - mix)), lineWidth: 1.5)
 }
}
