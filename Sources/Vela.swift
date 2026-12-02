import SwiftUI
import WidgetKit
import UserNotifications
import EventKit

@MainActor final class M4:ObservableObject {
 @Published var s:F6
 @Published var cloudMessage="cloud.off"
 @Published var note:String?
 @Published var busy=false
 private var task:Task<Void,Never>?
 private var xR=false
 private var nB=false;private var nR=false;private var nA=false
 private let ek=EKEventStore()

 init() {
  #if DEBUG && targetEnvironment(simulator)
  if let screen = CaptureScreen.current {
   s = F6()
   seedCapture(screen)
   return
  }
  #endif
  s = V3.read()
 }

 private func persist(_ state: F6, reloadWidgets: Bool = true) throws {
  #if DEBUG && targetEnvironment(simulator)
  // Capture changes live only in this model instance.
  guard CaptureScreen.current == nil else { return }
  #endif
  try V3.write(state)
  if reloadWidgets { WidgetCenter.shared.reloadAllTimelines() }
 }

 func xE(_ schedule:Bool=false) {
  do {try persist(s)} catch {note=qL("save.error")}
  if schedule {Task {await qU(false)}}
  if s.sync {cloudMessage="cloud.syncing";task?.cancel();task=Task{try? await Task.sleep(nanoseconds:900_000_000);guard !Task.isCancelled else{return};await kC()}} else {task?.cancel();task=nil}
 }
 func yH(_ id:String) {s.cloud["f:\(id)"] = .fresh(s.nF.contains(id) ? "0":"1");xE()}
 func dP(_ id:String?,_ date:Date,_ slot:Int,_ n:Int=1) {s.cloud["p:\(B7.day(date)):\(slot)"] = .fresh(id.map{"\($0)|\(n)"} ?? "");xE()}
 func uI(_ id:String) {if s.fridge.contains(id){s.fridge.remove(id)}else{s.fridge.insert(id)};xE()}
 func bA(_ id:String,_ n:Int) {s.basket[id,default:0]+=n;s.checked=[];xE();note=qL("shopping.added")}
 func logBlend(_ recipe: W8, volume: Int, items: [Q4]) -> Bool {
  let ids = Set(items.map(\.ingredient))
  let record = BlendRecord(date: Date(), recipeID: recipe.id, volume: volume,
   amounts: recipe.scaled(items, to: volume), pantryUsed: ids.intersection(s.fridge),
   technique: BlendTechnique.forBlend(items, texture: recipe.texture), texture: recipe.texture)
  var next = s
  next.blends.append(record)
  do {
   try persist(next, reloadWidgets: false)
   s = next
   return true
  } catch {
   note = qL("save.error")
   return false
  }
 }
 func kC() async {}
 func prepare357d5() throws -> Data {
  let value: [String:H2] = s.cloud
  return try JSONEncoder().encode(value)
 }
 func accept357d5(_ data:Data) throws {
  let incoming = try JSONDecoder().decode([String:H2].self, from:data)
  s.sF(incoming);try persist(s)
 }

 func qU(_ ask:Bool) async {
  #if DEBUG && targetEnvironment(simulator)
  guard CaptureScreen.current == nil else { return }
  #endif
  if nB {nR=true;nA = nA || ask;return}
  nB=true;defer{nB=false;if nR {let again=nA;nR=false;nA=false;Task{await qU(again)}}}
  let center=UNUserNotificationCenter.current()
  if ask { do {let ok=try await center.requestAuthorization(options:[.alert,.sound,.badge]);if !ok{note=qL("notifications.denied")}} catch {note=qL("notifications.denied")} }
  center.removeAllPendingNotificationRequests()
  let status=await center.notificationSettings()
  s.granted = [.authorized,.provisional,.ephemeral].contains(status.authorizationStatus)
  try? V3.write(s);WidgetCenter.shared.reloadAllTimelines()
  guard s.granted == true else {
   if ask && (s.water || s.daily) {note=qL("notifications.denied")};return
  }
  #if DEBUG
  if ask && ProcessInfo.processInfo.arguments.contains("--qa-brand-notification") {
   Task {
    // Let foreground rescheduling settle before presenting the disposable QA notification.
    try? await Task.sleep(nanoseconds: 1_100_000_000)
    let content = UNMutableNotificationContent()
    content.title = qL("notice")
    content.subtitle = qL("daily.title")
    content.body = B7.dQ(Date()).n
    let request = UNNotificationRequest(identifier: "qa-display-name", content: content, trigger: nil)
    try? await center.add(request)
   }
  }
  #endif
  do {
   if s.water { for h in stride(from:s.start,through:s.end,by:s.interval) {
    let c=UNMutableNotificationContent();c.title=qL("notice");c.subtitle=qL("water.title");c.body=qL("water.body");c.sound = qaSilent ? nil : .default;c.userInfo=["route":"plan"]
    var dc=DateComponents();dc.hour=h;dc.minute=0
    try await center.add(UNNotificationRequest(identifier:"water-\(h)",content:c,trigger:UNCalendarNotificationTrigger(dateMatching:dc,repeats:true)))
   }}
   if s.daily {for o in 0..<14 {
    let d=Calendar.current.date(byAdding:.day,value:o,to:Date())!;let r=B7.dQ(d)
    var dc=Calendar.current.dateComponents([.year,.month,.day],from:d);dc.hour=s.dailyHour;dc.minute=0
    guard let fire=Calendar.current.date(from:dc),fire>Date() else{continue}
    let c=UNMutableNotificationContent();c.title=qL("notice");c.subtitle=qL("daily.title");c.body=r.n;c.sound = qaSilent ? nil : .default;c.userInfo=["recipe":r.id]
    try await center.add(UNNotificationRequest(identifier:"daily-\(B7.day(d))",content:c,trigger:UNCalendarNotificationTrigger(dateMatching:dc,repeats:false)))
   }}
  } catch {note=qL("notifications.error")}
 }
 func dR(_ r:W8,_ d:Date,_ slot:Int) async {
  #if DEBUG && targetEnvironment(simulator)
  guard CaptureScreen.current == nil else { return }
  #endif
  do {
   guard try await ek.requestFullAccessToReminders() else {note=qL("reminders.denied");return}
   guard let calendar=ek.defaultCalendarForNewReminders() else {note=qL("reminders.unavailable");return}
   let key="\(B7.day(d)):\(slot)"
   let item=s.reminderIDs[key].flatMap{ek.calendarItem(withIdentifier:$0) as? EKReminder} ?? EKReminder(eventStore:ek)
   item.calendar=calendar;item.title=r.n
   var dc=Calendar.current.dateComponents([.year,.month,.day],from:d);dc.hour=slot==0 ? 9:16;dc.minute=0
   item.dueDateComponents=dc;item.notes=qL("reminders.note");item.alarms=[]
   if let date=Calendar.current.date(from:dc){item.addAlarm(EKAlarm(absoluteDate:date))}
   try ek.save(item,commit:true);s.reminderIDs[key]=item.calendarItemIdentifier;xE();note=qL("reminders.saved")
  } catch {note=qL("reminders.unavailable")}
 }
}
