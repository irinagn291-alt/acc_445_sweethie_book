import Foundation

#if DEBUG && targetEnvironment(simulator)
enum CaptureScreen: String, CaseIterable {
 case recipes
 case fridge = "my-fridge"
 case workbench = "recipe-workbench"
 case journal = "blend-journal"
 case planner = "weekly-plan"
 case shopping = "shopping-list"

 static let current: Self? = {
  let process = ProcessInfo.processInfo
  let arguments = process.arguments
  func value(after flag: String) -> String? {
   guard let index = arguments.firstIndex(of: flag), index + 1 < arguments.count else { return nil }
   return arguments[index + 1]
  }

  if let key = value(after: "-ReviewScreen"), let screen = Self(rawValue: key) { return screen }
  let index: String
  if arguments.contains("-AppStoreScreenshots") {
   index = value(after: "-AppStoreScreenshotScreen") ?? "0"
  } else if process.environment["APPSTORE_SCREENSHOTS"] == "1" {
   index = process.environment["APPSTORE_SCREENSHOT_SCREEN"] ?? "0"
  } else {
   return nil
  }
  guard let position = Int(index), Self.allCases.indices.contains(position) else { return nil }
  return Self.allCases[position]
 }()

 static let locale = Locale(identifier: "en_US")
 static let englishBundle = Bundle.main.path(forResource: "en", ofType: "lproj").flatMap { Bundle(path: $0) }
 static let strawberryID = "strawberry"
 static let volume = 750
}
#endif

func qL(_ x:String)->String {
 #if DEBUG && targetEnvironment(simulator)
 if CaptureScreen.current != nil, let bundle = CaptureScreen.englishBundle {
  return bundle.localizedString(forKey: x, value: nil, table: nil)
 }
 #endif
 return NSLocalizedString(x, comment: "")
}
enum AppLanguage {
 static let catalogLanguages: Set<String> = ["en", "de", "pt-BR", "fr", "es", "it", "nl", "ja", "ko", "sv", "da", "nb", "fi"]

 private static func supportedLanguage(_ tag: String) -> String? {
  guard let code = Locale.Language(identifier: tag).languageCode?.identifier else { return nil }
  switch code {
  case "no": return "nb"
  case "pt": return "pt-BR"
  default: return catalogLanguages.contains(code) ? code : nil
  }
 }

 static func catalogLanguage(for preferredLanguages: [String]) -> String {
  preferredLanguages.lazy.compactMap(supportedLanguage).first ?? "en"
 }

 static var catalogLanguage: String {
  #if DEBUG && targetEnvironment(simulator)
  if CaptureScreen.current != nil { return "en" }
  #endif
  return catalogLanguage(for: Bundle.main.preferredLocalizations)
 }

 static func formattingLocale(preferredLanguages: [String], region: Locale) -> Locale {
  guard let language = preferredLanguages.lazy.compactMap(supportedLanguage).first else {
   return Locale(identifier: "en_US")
  }
  if supportedLanguage(region.identifier) == language { return region }
  var components = Locale.Components(identifier: language)
  components.region = region.region
  return Locale(components: components)
 }

 static var locale: Locale {
  #if DEBUG && targetEnvironment(simulator)
  if CaptureScreen.current != nil { return CaptureScreen.locale }
  #endif
  return formattingLocale(preferredLanguages: Locale.preferredLanguages, region: .autoupdatingCurrent)
 }

 static func number(_ number: Int) -> String {
  number.formatted(.number.locale(locale))
 }

 static func clock(_ hour: Int) -> String {
  let midnight = Calendar.current.startOfDay(for: .now)
  let time = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: midnight) ?? midnight
  return time.formatted(.dateTime.hour().minute().locale(locale))
 }

 static func hours(_ hours: Int) -> String {
  Measurement(value: Double(hours), unit: UnitDuration.hours)
   .formatted(.measurement(width: .wide, usage: .asProvided).locale(locale))
 }

 static func format(_ key: String, _ arguments: CVarArg...) -> String {
  String(format: qL(key), locale: locale, arguments: arguments)
 }
}

let qG = "group.com.smoothiebook.app"
let qC = "iCloud.com.smoothiebook.app"

struct J9: Codable, Identifiable, Hashable {
 var id:String; var names:[String:String]; var kcal:Double; var protein:Double; var carbs:Double; var fat:Double; var unit:String; var allergen:String?
 var n:String { qN(names) }
}
func qN(_ names:[String:String])->String {
 names[AppLanguage.catalogLanguage] ?? names["en"] ?? ""
}
struct Q4: Codable, Hashable { var ingredient:String; var amount:Double }
struct W8: Codable, Identifiable, Hashable {
 var id:String; var names:[String:String]; var items:[Q4]; var tone:String; var season:String; var minutes:Int
 var texture: DrinkTexture
 var yieldML: Int
 var picture: String
 var n:String {qN(names)}
 var zN: [Double] { Self.nutrition(for: items) }
 var dairyFree: Bool { !Self.allergens(for: items).contains("allergen.milk") }

 static func nutrition(for items: [Q4]) -> [Double] {
  items.reduce([0, 0, 0, 0]) { sum, item in
   guard let ingredient = B7.ingredients[item.ingredient] else { return sum }
   return zip(sum, [ingredient.kcal, ingredient.protein, ingredient.carbs, ingredient.fat])
    .map { $0 + $1 * item.amount / 100 }
  }
 }

 static func allergens(for items: [Q4]) -> [String] {
  Set(items.compactMap { B7.ingredients[$0.ingredient]?.allergen }).sorted()
 }
}
enum DrinkTexture: String, Codable, CaseIterable, Identifiable {
 case light, creamy, thick

 var id: String { rawValue }
 var label: String { qL("texture." + rawValue) }
}

extension W8 {
 // Ingredients within each group have compatible roles and the same measurement unit.
 private static let substituteGroups = [
  ["strawberry", "cherry", "blueberry"],
  ["mango", "peach", "pineapple"],
  ["apple", "pear"], ["banana", "mango"],
  ["milk", "almond", "coconut"],
  ["water", "coconut"]
 ]

 func replacements(for ingredient: String, excluding excluded: Set<String>, occupied: Set<String>? = nil) -> [String] {
  let existing = occupied ?? Set(items.map(\.ingredient))
  var seen = existing.union(excluded).union([ingredient])
  return Self.substituteGroups.filter { $0.contains(ingredient) }.flatMap { $0 }
   .filter { seen.insert($0).inserted }
 }

 func pantryVersion(stock: Set<String>, excluding excluded: Set<String>) -> [Q4]? {
  let originalIDs = Set(items.map(\.ingredient))
  // Match all slots together so a flexible slot does not take another slot's only replacement.
  func resolve(_ index: Int, used: Set<String>) -> (items: [Q4], inStock: Int)? {
   guard index < items.count else { return ([], 0) }
   let item = items[index]
   let excludedOriginal = excluded.contains(item.ingredient)
   let hasOriginal = stock.contains(item.ingredient) && !excludedOriginal
   let options = replacements(for: item.ingredient, excluding: excluded, occupied: used)
   let candidates = hasOriginal ? [item.ingredient] :
    options.filter(stock.contains) + (excludedOriginal ? options.filter { !stock.contains($0) } : [item.ingredient])
   var best: (items: [Q4], inStock: Int)?
   for id in candidates {
    guard let remainder = resolve(index + 1, used: used.union([id])) else { continue }
    let count = remainder.inStock + (stock.contains(id) ? 1 : 0)
    if count > (best?.inStock ?? -1) {
     best = ([Q4(ingredient: id, amount: item.amount)] + remainder.items, count)
    }
   }
   return best
  }
  return resolve(0, used: originalIDs)?.items
 }

 func scaled(_ ingredients: [Q4], to ml: Int) -> [Q4] {
  let factor = Double(ml) / Double(yieldML)
  return ingredients.map { Q4(ingredient: $0.ingredient, amount: $0.amount * factor) }
 }
}

enum B7 {
 static let uZ:[J9] = load("Pantry")
 static let ingredients = Dictionary(uniqueKeysWithValues: uZ.map { ($0.id, $0) })
 static let aV:[W8] = load("Drinks")
 static func load<T:Decodable>(_ n:String)->T {
  guard let url=([Bundle.main]+Bundle.allBundles).compactMap({$0.url(forResource:n,withExtension:"json")}).first,let d=try? Data(contentsOf:url),let v=try? JSONDecoder().decode(T.self,from:d) else { fatalError("Missing bundled catalog: \(n)") }; return v
 }
 static func day(_ d:Date)->String {
  let f=DateFormatter(); f.locale=Locale(identifier:"en_US_POSIX"); f.calendar=Calendar(identifier:.gregorian); f.dateFormat="yyyy-MM-dd"; return f.string(from:d)
 }
 static func dQ(_ d:Date)->W8 {
  let c=Calendar(identifier:.gregorian); let a=c.dateComponents([.year,.month,.day],from:d)
  var v=UInt64((a.year ?? 2026)*10000+(a.month ?? 1)*100+(a.day ?? 1)); v = (v &* 1664525) &+ 1013904223
  return aV[Int(v % UInt64(aV.count))]
 }
 static func week(_ d:Date=Date(),offset:Int=0)->[Date] {
  var c=Calendar(identifier:.gregorian); c.firstWeekday=2
  let s=c.dateInterval(of:.weekOfYear,for:d)!.start
  return (0..<7).map{c.date(byAdding:.day,value:$0+offset*7,to:s)!}
 }
 static func rY(_ k:String)->String {k.hasPrefix("p:") ? String(k.dropFirst(2).prefix(4)):"favorites"}
 static func vM(_ r:W8,_ fridge:Set<String>)->Int {r.items.filter{fridge.contains($0.ingredient)}.count}
 static func amount(_ x: Double) -> String {
  x.formatted(.number.precision(.fractionLength(0...1)).locale(AppLanguage.locale))
 }
 static func quantity(_ amount: Double, unit: String) -> String {
  AppLanguage.format("quantity." + unit, Self.amount(amount))
 }
 static func volume(_ milliliters: Int) -> String {
  quantity(Double(milliliters), unit: "ml")
 }
}
struct H2:Codable,Equatable { var v:String; var t:Double; var tie:String
 static func fresh(_ v:String)->H2 { H2(v:v,t:Date().timeIntervalSince1970,tie:UUID().uuidString) }
}
struct F6:Codable {
 var cloud:[String:H2]=[:]
 var fridge:Set<String>=[]; var basket:[String:Int]=[:]; var checked:Set<String>=[]
 var water=false; var daily=false; var interval=2; var start=8; var end=20; var dailyHour=9
 var granted:Bool?=nil
 var sync=false; var reminderIDs:[String:String]=[:]
 private var blendHistory: [BlendRecord]?
 var blends: [BlendRecord] {
  get { blendHistory ?? [] }
  set { blendHistory = newValue }
 }
 private var excludedIngredients: Set<String>?
 var exclusions: Set<String> {
  get { excludedIngredients ?? [] }
  set { excludedIngredients = newValue }
 }
 var nF:[String] {cloud.filter{$0.key.hasPrefix("f:") && $0.value.v=="1"}.map{String($0.key.dropFirst(2))}.sorted()}
 func mP(_ d:Date,_ slot:Int)->(String,Int)? {
  guard let s=cloud["p:\(B7.day(d)):\(slot)"]?.v else{return nil}
  let a=s.split(separator:"|"); guard a.count==2,let n=Int(a[1]),n>0 else{return nil};return (String(a[0]),n)
 }
 mutating func sF(_ other:[String:H2]) {for (k,v) in other {if let old=cloud[k],old.t>v.t || (old.t==v.t && old.tie>=v.tie) {continue};cloud[k]=v}}
 func cB(_ dates:[Date],missingOnly:Bool)->[(J9,Double)] {
  var sums:[String:Double]=[:]
  func add(_ id:String,_ count:Int) {guard let r=B7.aV.first(where:{$0.id==id}) else{return};for p in r.items {sums[p.ingredient,default:0]+=p.amount*Double(count)}}
  for (k,n) in basket {add(k,n)}
  for d in dates {for s in 0..<2 {if let (id,n)=mP(d,s){add(id,n)}}}
  return sums.compactMap {k,v in guard let i=B7.uZ.first(where:{$0.id==k}),!missingOnly || !fridge.contains(k) else{return nil};return (i,v)}.sorted{$0.0.n.localizedStandardCompare($1.0.n) == .orderedAscending}
 }
}
enum BlendTechnique: String, Codable, Identifiable, CaseIterable {
 case liquidFirst, softenOats, frozenFruit, blendGreens

 var id: String { rawValue }
 var title: String { qL("technique." + rawValue) }
 var instruction: String { qL("method." + rawValue) }
 var symbol: String {
  switch self {
  case .liquidFirst: return "drop"
  case .softenOats: return "timer"
  case .frozenFruit: return "snowflake"
  case .blendGreens: return "leaf"
  }
 }

 static func forBlend(_ items: [Q4], texture: DrinkTexture) -> BlendTechnique {
  let ids = Set(items.map(\.ingredient))
  if ids.contains("oats") { return .softenOats }
  if ids.contains("spinach") { return .blendGreens }
  return texture == .thick ? .frozenFruit : .liquidFirst
 }
}

struct BlendRecord: Codable, Identifiable {
 var id = UUID()
 let date: Date
 let recipeID: String
 let volume: Int
 let amounts: [Q4]
 let pantryUsed: Set<String>
 let technique: BlendTechnique
 let texture: DrinkTexture
}

struct SeasonalChallenge: Identifiable {
 let month: Int
 let ingredient: String
 var texture: DrinkTexture? = nil
 var id: String { "month-\(month)" }
 var title: String { qL("challenge." + id) }
 let target = 3

 static let all: [SeasonalChallenge] = [
  .init(month: 1, ingredient: "orange"),
  .init(month: 2, ingredient: "cocoa", texture: .creamy),
  .init(month: 3, ingredient: "spinach", texture: .light),
  .init(month: 4, ingredient: "carrot"),
  .init(month: 5, ingredient: "strawberry"),
  .init(month: 6, ingredient: "cherry"),
  .init(month: 7, ingredient: "blueberry"),
  .init(month: 8, ingredient: "peach", texture: .creamy),
  .init(month: 9, ingredient: "apple"),
  .init(month: 10, ingredient: "pear"),
  .init(month: 11, ingredient: "oats", texture: .thick),
  .init(month: 12, ingredient: "ginger")
 ]

 func progress(in records: [BlendRecord], year: Int, calendar: Calendar) -> Int {
  let days = records.compactMap { record -> Date? in
   let date = calendar.dateComponents([.year, .month], from: record.date)
   guard date.year == year, date.month == month,
         texture == nil || record.texture == texture,
         record.amounts.contains(where: { $0.ingredient == ingredient }) else { return nil }
   return calendar.startOfDay(for: record.date)
  }
  return min(target, Set(days).count)
 }
}

extension F6 {
 var usedStock: [(J9, Double)] {
  var amounts: [String: Double] = [:]
  for record in blends {
   for item in record.amounts where record.pantryUsed.contains(item.ingredient) {
    amounts[item.ingredient, default: 0] += item.amount
   }
  }
  return amounts.compactMap { id, amount in B7.ingredients[id].map { ($0, amount) } }
   .sorted { $0.0.n.localizedStandardCompare($1.0.n) == .orderedAscending }
 }

 func practiceCount(for technique: BlendTechnique) -> Int {
  Set(blends.filter { $0.technique == technique }.map(\.recipeID)).count
 }
}

enum V3 {
 static var url:URL {
  let root=FileManager.default.containerURL(forSecurityApplicationGroupIdentifier:qG) ?? FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0]
  try? FileManager.default.createDirectory(at:root,withIntermediateDirectories:true)
  return root.appendingPathComponent("orchard-state-v1.json")
 }
 static func read()->F6 {guard let d=try? Data(contentsOf:url),let x=try? JSONDecoder().decode(F6.self,from:d) else{return F6()};return x}
 static func write(_ s:F6)throws {try JSONEncoder().encode(s).write(to:url,options:.atomic)}
}
