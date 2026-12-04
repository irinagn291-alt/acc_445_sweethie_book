import SwiftUI
import UserNotifications

var qaSilent: Bool {
 #if DEBUG
 ProcessInfo.processInfo.arguments.contains("--qa-silent")
 #else
 false
 #endif
}

final class L8:NSObject,UIApplicationDelegate,UNUserNotificationCenterDelegate {
 func application(_ application:UIApplication,didFinishLaunchingWithOptions options:[UIApplication.LaunchOptionsKey:Any]?=nil)->Bool {UNUserNotificationCenter.current().delegate=self;return true}
 func userNotificationCenter(_ center:UNUserNotificationCenter,didReceive response:UNNotificationResponse) async {
  #if DEBUG && targetEnvironment(simulator)
  guard CaptureScreen.current == nil else { return }
  #endif
  let info=response.notification.request.content.userInfo
  let s=(info["recipe"] as? String).map{"smoothiebook://recipe/\($0)"} ?? "smoothiebook://plan"
  if let url=URL(string:s){await MainActor.run{UIApplication.shared.open(url)}}
 }
 func userNotificationCenter(_ center:UNUserNotificationCenter,willPresent notification:UNNotification) async->UNNotificationPresentationOptions {
  #if DEBUG && targetEnvironment(simulator)
  if CaptureScreen.current != nil { return [] }
  #endif
  return qaSilent ? [.banner] : [.banner, .sound]
 }
}
@main struct X8:App {
 @UIApplicationDelegateAdaptor(L8.self) var q
 @StateObject private var m=M4()
 init(){
  #if DEBUG && targetEnvironment(simulator)
  if CaptureScreen.current != nil {
   UIView.setAnimationsEnabled(false)
   return
  }
  #endif
  #if DEBUG
  if ProcessInfo.processInfo.arguments.contains("--qa-launch-screen") { Thread.sleep(forTimeInterval: 1.4) }
  if ProcessInfo.processInfo.arguments.contains("--qa-reset-intro") { UserDefaults.standard.removeObject(forKey: "sweethie.onboarding.completed") }
  if ProcessInfo.processInfo.arguments.contains("--qa-clean"){try? FileManager.default.removeItem(at:V3.url)}
  #endif
 }
 var body:some Scene {
  WindowGroup {
   LaunchContent {
    #if DEBUG && targetEnvironment(simulator)
    if CaptureScreen.current != nil {
     T1().environmentObject(m)
      .environment(\.locale, CaptureScreen.locale)
      .environment(\.layoutDirection, .leftToRight)
      .transaction {
       $0.animation = nil
       $0.disablesAnimations = true
      }
    } else {
     T1().environmentObject(m)
    }
    #else
    T1().environmentObject(m)
    #endif
   }
  }
 }
}
