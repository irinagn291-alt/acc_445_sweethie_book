import XCTest

final class QaK7:XCTestCase {
 func testCatalogArithmeticAndCalendar() throws {
  XCTAssertEqual(B7.aV.count,100);XCTAssertEqual(Set(B7.aV.map(\.id)).count,100)
  for i in B7.uZ { XCTAssertEqual(Set(i.names.keys), AppLanguage.catalogLanguages, i.id) };
  for r in B7.aV {XCTAssertEqual(Set(r.names.keys), AppLanguage.catalogLanguages, r.id);XCTAssertGreaterThan(r.zN[0],0);for p in r.items{XCTAssertTrue(B7.uZ.contains{$0.id==p.ingredient});XCTAssertGreaterThan(p.amount,0)}}
  let r=B7.aV.first{$0.id=="strawberry"}!
  XCTAssertEqual(r.zN[0],159.4,accuracy:0.1)
  XCTAssertEqual(B7.vM(r,["strawberry","mango"]),2)
  let date=Date(timeIntervalSince1970:1794700800);let days=B7.week(date)
  XCTAssertEqual(days.count,7);XCTAssertEqual(Calendar.current.component(.weekday,from:days[0]),2)
  XCTAssertEqual(B7.dQ(date).id,B7.dQ(date).id)
  var s=F6();s.basket=["strawberry":2];s.cloud["p:\(B7.day(date)):0"]=H2(v:"strawberry|3",t:2,tie:"b")
  let rows=s.cB([date],missingOnly:false)
  XCTAssertEqual(rows.first{$0.0.id=="strawberry"}!.1,600)
  s.fridge=["strawberry"];XCTAssertNil(s.cB([date],missingOnly:true).first{$0.0.id=="strawberry"})
  XCTAssertEqual(B7.rY("f:mango"),"favorites");XCTAssertEqual(B7.rY("p:2028-02-29:1"),"2028")
  var annual:[String:H2]=[:];let cal=Calendar(identifier:.gregorian);let start=cal.date(from:DateComponents(year:2028,month:1,day:1))!
  for day in 0..<366 {for slot in 0..<2 {let d=cal.date(byAdding:.day,value:day,to:start)!;annual["p:\(B7.day(d)):\(slot)"] = .fresh("strawberry|8")}}
  XCTAssertEqual(annual.count,732);XCTAssertTrue(annual.keys.allSatisfy{B7.rY($0)=="2028"});XCTAssertLessThan(try JSONEncoder().encode(annual).count,900_000)
  let copy=try JSONDecoder().decode(F6.self,from:JSONEncoder().encode(s));XCTAssertEqual(copy.basket,s.basket);XCTAssertEqual(copy.mP(date,0)?.1,3)
 }
 func testTier1LanguageResolutionAndRegionalFormatting() {
  let markets = [
   ("en-US", "en", "US"), ("en-GB", "en", "GB"), ("en-CA", "en", "CA"), ("en-AU", "en", "AU"),
   ("fr-CA", "fr", "CA"), ("de-DE", "de", "DE"), ("fr-FR", "fr", "FR"), ("it-IT", "it", "IT"),
   ("nl-NL", "nl", "NL"), ("ja-JP", "ja", "JP"), ("ko-KR", "ko", "KR"), ("sv-SE", "sv", "SE"),
   ("da-DK", "da", "DK"), ("nb-NO", "nb", "NO"), ("fi-FI", "fi", "FI")
  ]
  let resourceLanguages = ["en"] + (AppLanguage.catalogLanguages.subtracting(["en"]).union(["fr-CA"])).sorted()
  for (tag, language, region) in markets {
   let systemResources = Bundle.preferredLocalizations(from: resourceLanguages, forPreferences: [tag])
   XCTAssertEqual(systemResources.first, tag == "fr-CA" ? "fr-CA" : language, tag)
   XCTAssertEqual(AppLanguage.catalogLanguage(for: [tag]), language, tag)
   let locale = AppLanguage.formattingLocale(preferredLanguages: [tag], region: Locale(identifier: tag))
   XCTAssertEqual(AppLanguage.catalogLanguage(for: [locale.identifier]), language, tag)
   XCTAssertEqual(locale.region?.identifier, region, tag)
  }
  for (tag, language) in [("es-ES", "es"), ("pt-BR", "pt-BR"), ("no-NO", "nb"),
                          ("de-AT", "de"), ("fr-BE", "fr"), ("it-CH", "it")] {
   XCTAssertEqual(AppLanguage.catalogLanguage(for: [tag]), language, tag)
  }
  XCTAssertEqual(AppLanguage.catalogLanguage(for: ["ru-RU", "ja-JP", "en-US"]), "ja")
  XCTAssertEqual(AppLanguage.catalogLanguage(for: ["ru-RU"]), "en")
  XCTAssertEqual(Bundle.preferredLocalizations(from: resourceLanguages, forPreferences: ["ru-RU"]).first, "en")
  XCTAssertEqual(AppLanguage.catalogLanguage(for: []), "en")
  let regional = AppLanguage.formattingLocale(preferredLanguages: ["de-DE"], region: Locale(identifier: "en_CH"))
  XCTAssertEqual(regional.region?.identifier, "CH")
  XCTAssertEqual(regional.language.languageCode?.identifier, "de")
  let fallback = AppLanguage.formattingLocale(preferredLanguages: ["ru-RU"], region: Locale(identifier: "ru_RU"))
  XCTAssertEqual(fallback.identifier, "en_US")
  let number = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(1))
  XCTAssertEqual(25.5.formatted(number.locale(fallback)), "25.5")
  XCTAssertEqual(25.5.formatted(number.locale(Locale(identifier: "de_DE"))), "25,5")
  let date = ISO8601DateFormatter().date(from: "2026-12-02T12:00:00Z")!
  let dateFormat = Date.FormatStyle(date: .numeric, time: .omitted, timeZone: TimeZone(secondsFromGMT: 0)!)
  XCTAssertTrue(date.formatted(dateFormat.locale(Locale(identifier: "en_US"))).hasPrefix("12/2"))
  XCTAssertTrue(date.formatted(dateFormat.locale(Locale(identifier: "en_GB"))).hasPrefix("02/12"))
  let duration = Measurement(value: 2, unit: UnitDuration.hours)
  XCTAssertEqual(duration.formatted(.measurement(width: .wide, usage: .asProvided).locale(fallback)), "2 hours")
  XCTAssertEqual(duration.formatted(.measurement(width: .wide, usage: .asProvided).locale(Locale(identifier: "ja_JP"))), "2時間")
 }
 func testMergePreservesNewerEditsAndDeletion() {
  var s=F6();s.cloud["f:green"]=H2(v:"1",t:20,tie:"a")
  s.sF(["f:green":H2(v:"0",t:10,tie:"b"),"f:mango":H2(v:"1",t:15,tie:"c")]);XCTAssertEqual(Set(s.nF),["green","mango"])
  s.sF(["f:green":H2(v:"0",t:21,tie:"d")]);XCTAssertEqual(s.nF,["mango"])
  s.sF(["f:mango":H2(v:"0",t:15,tie:"z")]);XCTAssertEqual(s.nF,[])
  s.sF(["f:mango":H2(v:"1",t:15,tie:"a")]);XCTAssertEqual(s.nF,[])
 }
 func testVolumeExclusionsAndCatalog() throws {
  let recipe = try XCTUnwrap(B7.aV.first { $0.id == "strawberry" })
  let stock: Set<String> = ["blueberry", "cherry", "mango", "yogurt", "water"]
  let excluded: Set<String> = ["strawberry", "blueberry"]
  let safe = try XCTUnwrap(recipe.pantryVersion(stock: stock, excluding: excluded))
  XCTAssertEqual(safe.map(\.ingredient), ["cherry", "mango", "yogurt", "water"])
  let occupied = Set(safe.map(\.ingredient))
  XCTAssertTrue(recipe.replacements(for: "cherry", excluding: excluded, occupied: occupied).isEmpty)
  XCTAssertEqual(recipe.replacements(for: "cherry", excluding: ["blueberry"], occupied: occupied), ["strawberry"])
  XCTAssertNil(recipe.pantryVersion(stock: stock, excluding: ["yogurt"]))
  let glass = recipe.scaled(safe, to: 250)
  let pitcher = recipe.scaled(safe, to: 750)
  XCTAssertEqual(glass[0].amount, 80, accuracy: 1e-8)
  XCTAssertEqual(pitcher[0].amount, 240, accuracy: 1e-8)
  for (small, large) in zip(glass, pitcher) { XCTAssertEqual(small.amount * 3, large.amount, accuracy: 1e-8) }
  for r in B7.aV {
   XCTAssertTrue((250...450).contains(r.yieldML))
   XCTAssertTrue(r.items.contains { !r.replacements(for: $0.ingredient, excluding: []).isEmpty }, r.id)
   for item in r.items {
    let replacements = r.replacements(for: item.ingredient, excluding: [])
    XCTAssertTrue(replacements.allSatisfy { B7.ingredients[$0]?.unit == B7.ingredients[item.ingredient]?.unit }, r.id)
   }
  }
  XCTAssertEqual(Set(B7.aV.map { Set($0.items.map(\.ingredient)) }).count, 100)
 }

 func testJournalMigrationStockAndRewards() throws {
  let empty = try JSONEncoder().encode(F6())
  var legacy = try XCTUnwrap(try JSONSerialization.jsonObject(with: empty) as? [String: Any])
  legacy["fridge"] = ["apple"]
  legacy["basket"] = ["strawberry": 2]
  var state = try JSONDecoder().decode(F6.self, from: JSONSerialization.data(withJSONObject: legacy))
  XCTAssertEqual(state.fridge, ["apple"])
  XCTAssertEqual(state.basket, ["strawberry": 2])
  XCTAssertTrue(state.blends.isEmpty)
  XCTAssertTrue(state.exclusions.isEmpty)
  state.exclusions = ["cherry"]
  let calendar = Calendar(identifier: .gregorian)
  let date = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 9, day: 2)))
  for (offset, id) in [(0, "apple"), (0, "apple"), (1, "green"), (2, "apple")] {
   let day = try XCTUnwrap(calendar.date(byAdding: .day, value: offset, to: date))
   state.blends.append(BlendRecord(date: day, recipeID: id, volume: 250,
    amounts: [Q4(ingredient: "apple", amount: 75), Q4(ingredient: "water", amount: 175)],
    pantryUsed: ["apple"], technique: .liquidFirst, texture: .light))
  }
  let copy = try JSONDecoder().decode(F6.self, from: JSONEncoder().encode(state))
  XCTAssertEqual(copy.exclusions, ["cherry"])
  XCTAssertEqual(copy.blends.map(\.id), state.blends.map(\.id))
  XCTAssertEqual(copy.usedStock.map { $0.0.id }, ["apple"])
  XCTAssertEqual(copy.usedStock.first?.1, 300)
  XCTAssertEqual(copy.practiceCount(for: .liquidFirst), 2)
  XCTAssertEqual(Set(SeasonalChallenge.all.map(\.month)), Set(1...12))
  let september = SeasonalChallenge.all[8]
  XCTAssertEqual(september.progress(in: Array(copy.blends.prefix(2)), year: 2026, calendar: calendar), 1)
  XCTAssertEqual(september.progress(in: copy.blends, year: 2026, calendar: calendar), 3)
  XCTAssertEqual(september.progress(in: copy.blends, year: 2027, calendar: calendar), 0)
 }
 #if !PURE_ORCHARD
 @MainActor func zT(_ app:XCUIApplication,_ title:String){let tab=app.tabBars.buttons[title];if tab.exists{tab.tap()}else{app.buttons[title].firstMatch.tap()}}
 @MainActor func shot(_ app:XCUIApplication,_ name:String){let a=XCTAttachment(screenshot:app.screenshot());a.name=name;a.lifetime = .keepAlways;add(a)}
 @MainActor private func reveal(_ element: XCUIElement, in app: XCUIApplication, limit: Int = 10) {
  for _ in 0..<limit {
   if element.exists && element.isHittable { return }
   app.swipeUp()
  }
 }

 @MainActor private func switchOn(_ toggle: XCUIElement) {
  if toggle.value as? String != "1" { toggle.tap() }
  if toggle.value as? String != "1" {
   toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.96, dy: 0.5)).tap()
  }
  XCTAssertEqual(toggle.value as? String, "1")
 }

 @MainActor func testPantryBlendAtTwoVolumesAndJournal() throws {
  continueAfterFailure = false
  let app = XCUIApplication()
  app.launchArguments = ["--qa-clean","--qa-silent","--qa-skip-intro","--qa-featured-strawberry","-AppleLanguages","(en)","-AppleLocale","en_US"]
  app.launch()
  XCTAssertTrue(app.buttons["daily-card"].waitForExistence(timeout: 20))
  XCTAssertEqual(app.staticTexts["bar-brand"].label, "Sweethie Book")
  shot(app, "bar-entry")
  zT(app, "My fridge")
  for id in ["mango", "cherry", "yogurt", "strawberry", "water"] {
   let ingredient = app.buttons["ingredient-\(id)"]
   reveal(ingredient, in: app)
   XCTAssertTrue(ingredient.isHittable, id)
   ingredient.tap()
  }
  let exclusions = app.descendants(matching: .any)["exclusions"].firstMatch
  reveal(exclusions, in: app)
  XCTAssertTrue(exclusions.isHittable)
  exclusions.tap()
  let blueberry = app.switches["exclude-blueberry"]
  reveal(blueberry, in: app)
  XCTAssertTrue(blueberry.isHittable)
  switchOn(blueberry)
  for _ in 0..<4 {
   if exclusions.isHittable { break }
   app.swipeDown()
  }
  XCTAssertTrue(exclusions.isHittable)
  exclusions.tap()

  let texture = app.buttons["texture-filter"].firstMatch
  if !texture.isHittable { app.swipeDown() }
  XCTAssertTrue(texture.isHittable)
  texture.tap()
  app.buttons["Creamy"].firstMatch.tap()

  shot(app, "bar-pantry")
  let match = app.buttons["match-strawberry"]
  reveal(match, in: app)
  XCTAssertTrue(match.isHittable)
  match.tap()
  let gauge = app.descendants(matching: .any)["pour-gauge"].firstMatch
  XCTAssertTrue(gauge.waitForExistence(timeout: 6))
  XCTAssertEqual(gauge.value as? String, "250 ml")
  shot(app, "bar-250")
  let amount = app.staticTexts["amount-strawberry"]
  XCTAssertEqual(amount.label, "80 g")
  let large = app.buttons["750 ml"].firstMatch
  XCTAssertTrue(large.isHittable)
  large.tap()
  XCTAssertEqual(gauge.value as? String, "750 ml")
  XCTAssertEqual(amount.label, "240 g")
  shot(app, "bar-750")

  let swapPicker = app.buttons["swap-picker"].firstMatch
  reveal(swapPicker, in: app, limit: 3)
  XCTAssertTrue(swapPicker.isHittable)
  swapPicker.tap()
  XCTAssertFalse(app.buttons["Strawberries → Blueberries"].exists)
  let cherry = app.buttons["Strawberries → Pitted cherries"].firstMatch
  XCTAssertTrue(cherry.waitForExistence(timeout: 4))
  cherry.tap()
  XCTAssertFalse(amount.exists)
  XCTAssertEqual(app.staticTexts["amount-cherry"].label, "240 g")
  let compare = app.switches["compare-versions"]
  reveal(compare, in: app)
  switchOn(compare)
  XCTAssertTrue(app.staticTexts["With your swap"].exists)
  XCTAssertEqual(app.staticTexts["amount-cherry"].label, "240 g")
  XCTAssertFalse(app.staticTexts["amount-blueberry"].exists)
  let after = app.staticTexts["With your swap"]
  reveal(after, in: app, limit: 3)
  if after.frame.minY > app.frame.height * 0.50 {
   let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.50, dy: 0.74))
   let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.50, dy: 0.50))
   start.press(forDuration: 0.08, thenDragTo: end, withVelocity: XCUIGestureVelocity(rawValue: 460), thenHoldForDuration: 0.1)
  }
  shot(app, "bar-comparison")

  let save = app.buttons["log-blend"]
  reveal(save, in: app)
  XCTAssertTrue(save.isHittable)
  save.tap()
  XCTAssertFalse(save.isEnabled)

  app.terminate()
  app.launchArguments = ["--qa-silent","--qa-skip-intro","-AppleLanguages","(en)","-AppleLocale","en_US"]
  app.launch()
  let journal = app.buttons["open-journal"]
  XCTAssertTrue(journal.waitForExistence(timeout: 15))
  journal.tap()
  XCTAssertTrue(app.staticTexts["Stock used"].waitForExistence(timeout: 5))
  XCTAssertTrue(app.descendants(matching: .any)["used-cherry"].firstMatch.exists)
  XCTAssertTrue(app.staticTexts["Strawberry sunrise"].exists)
  shot(app, "bar-journal")
  app.buttons["Seasonal"].tap()
  XCTAssertTrue(app.staticTexts["Ginger for the holidays"].exists || app.progressIndicators.firstMatch.exists)
  app.buttons["Cards"].tap()
  XCTAssertTrue(app.staticTexts["Liquids first"].exists)
 }
 @MainActor func testMainJourneyAndRelaunch() throws {
  let app=XCUIApplication();app.launchArguments=["--qa-clean","--qa-silent","--qa-skip-intro","-AppleLanguages","(en)","-AppleLocale","en_US"];app.launch()
  XCTAssertTrue(app.buttons["daily-card"].waitForExistence(timeout:15));shot(app,"01-recipes")
  let card=app.buttons["recipe-strawberry"];if !card.exists || !card.isHittable{app.swipeUp()};XCTAssertTrue(card.waitForExistence(timeout:5));card.tap()
  XCTAssertTrue(app.buttons["favorite-toggle"].waitForExistence(timeout:5));app.buttons["favorite-toggle"].tap();shot(app,"02-recipe-detail")
  reveal(app.buttons["add-shopping"], in: app);XCTAssertTrue(app.buttons["add-shopping"].waitForExistence(timeout:5));app.buttons["add-shopping"].tap();app.alerts.buttons["OK"].tap()
  reveal(app.buttons["add-plan"], in: app);app.buttons["add-plan"].tap();XCTAssertTrue(app.buttons["save-plan"].waitForExistence(timeout:5));app.buttons["save-plan"].tap()
  app.buttons["Done"].firstMatch.tap();zT(app,"Weekly plan");for _ in 0..<6 {if app.staticTexts["Strawberry sunrise"].firstMatch.exists && app.staticTexts["Strawberry sunrise"].firstMatch.isHittable{break};app.swipeUp()};shot(app,"03-plan")
  XCTAssertTrue(app.staticTexts["Strawberry sunrise"].firstMatch.exists)
  zT(app,"Shopping list");XCTAssertTrue(app.buttons["shop-strawberry"].waitForExistence(timeout:5));app.buttons["shop-strawberry"].tap();shot(app,"04-shopping")
  zT(app,"My fridge");for id in ["mango","strawberry"] {let b=app.buttons["ingredient-\(id)"];for _ in 0..<5{if b.exists && b.isHittable{break};app.swipeUp()};XCTAssertTrue(b.exists);b.tap()};app.swipeUp();shot(app,"05-fridge")
  zT(app,"Favorites");XCTAssertTrue(app.staticTexts["Strawberry sunrise"].waitForExistence(timeout:5));shot(app,"06-favorites")
  app.terminate();app.launchArguments=["--qa-silent","--qa-skip-intro","-AppleLanguages","(en)","-AppleLocale","en_US"];app.launch();zT(app,"Favorites");XCTAssertTrue(app.staticTexts["Strawberry sunrise"].waitForExistence(timeout:5))
  zT(app,"Recipes");app.buttons["Preferences"].tap();XCTAssertTrue(app.buttons["Allow reminders"].waitForExistence(timeout:5));shot(app,"07-preferences")
  app.swipeUp();app.buttons["Preview widgets"].tap();XCTAssertTrue(app.staticTexts["Today’s plan"].firstMatch.waitForExistence(timeout:5));shot(app,"08-widget-previews");app.swipeUp();shot(app,"09-widget-large-lock")
 }
 @MainActor func testPermissionsDeniedAndOfflineUse() {
  let app=XCUIApplication();app.launchArguments=["--qa-clean","--qa-silent","--qa-skip-intro","-AppleLanguages","(en)","-AppleLocale","en_US"];app.launch()
  XCTAssertTrue(app.buttons["Preferences"].waitForExistence(timeout:15));app.buttons["Preferences"].tap()
  app.switches["Water break"].tap();app.buttons["Allow reminders"].tap()
  let sb=XCUIApplication(bundleIdentifier:"com.apple.springboard")
  if sb.alerts.firstMatch.waitForExistence(timeout:8){
   let names=["Don’t Allow","Don't Allow","Не разрешать","Nicht erlauben","Não Permitir","Ne pas autoriser","No permitir","Non consentire"]
   let deny=names.map{sb.buttons.matching(NSPredicate(format:"label ==[c] %@",$0)).firstMatch}.first{$0.exists}
   XCTAssertNotNil(deny);deny?.tap()
  }
  if app.alerts.buttons["OK"].waitForExistence(timeout:5){app.alerts.buttons["OK"].tap()}
  XCTAssertTrue(app.staticTexts["Notifications are not allowed yet. Your plan is saved normally."].exists)
  shot(app,"permissions-notifications-denied");app.buttons["Done"].tap()
  app.buttons["daily-card"].tap();XCTAssertTrue(app.buttons["favorite-toggle"].waitForExistence(timeout:5));app.buttons["favorite-toggle"].tap();app.buttons["Done"].tap()
  zT(app,"Favorites");XCTAssertTrue(app.staticTexts[B7.dQ(Date()).n].waitForExistence(timeout:5))
 }

 @MainActor func testIntroCarouselAndSkip() throws {
  continueAfterFailure = false
  let app = XCUIApplication()
  let args = ["--qa-silent", "--qa-featured-strawberry", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
  app.launchArguments = args + ["--qa-reset-intro", "--qa-launch-screen"]
  app.launch()
  let title = app.staticTexts["intro-title"]
  XCTAssertTrue(title.waitForExistence(timeout: 15))
  XCTAssertEqual(title.label, "Start with fruit")
  XCTAssertEqual(app.staticTexts["intro-brand"].label, "Sweethie Book")
  shot(app, "intro-fruit")

  let left = app.coordinate(withNormalizedOffset: CGVector(dx: 0.29, dy: 0.39))
  let right = app.coordinate(withNormalizedOffset: CGVector(dx: 0.71, dy: 0.39))
  right.press(forDuration: 0.14, thenDragTo: left, withVelocity: XCUIGestureVelocity(rawValue: 210), thenHoldForDuration: 0.30)
  XCTAssertEqual(title.label, "Blend your way")
  shot(app, "intro-swirl")
  left.press(forDuration: 0.14, thenDragTo: right, withVelocity: XCUIGestureVelocity(rawValue: 160), thenHoldForDuration: 0.30)
  XCTAssertEqual(title.label, "Start with fruit")
  app.buttons["intro-next"].tap()
  XCTAssertEqual(title.label, "Blend your way")
  right.press(forDuration: 0.14, thenDragTo: left, withVelocity: XCUIGestureVelocity(rawValue: 210), thenHoldForDuration: 0.24)
  XCTAssertEqual(title.label, "Pour to the line")
  shot(app, "intro-glass")
  left.press(forDuration: 0.14, thenDragTo: right, withVelocity: XCUIGestureVelocity(rawValue: 160), thenHoldForDuration: 0.28)
  XCTAssertEqual(title.label, "Blend your way")
  app.buttons["intro-next"].tap()
  XCTAssertEqual(title.label, "Pour to the line")
  app.buttons["intro-start"].tap()
  let volume = app.buttons["750 ml"]
  XCTAssertTrue(volume.waitForExistence(timeout: 8))
  volume.tap()
  XCTAssertEqual(app.staticTexts["amount-strawberry"].label, "240 g")
  shot(app, "intro-opens-working-recipe")

  app.terminate()
  app.launchArguments = args
  app.launch()
  XCTAssertTrue(app.buttons["daily-card"].waitForExistence(timeout: 8))
  XCTAssertFalse(title.exists)

  app.terminate()
  app.launchArguments = args + ["--qa-reset-intro"]
  app.launch()
  XCTAssertTrue(app.buttons["intro-skip"].waitForExistence(timeout: 8))
  app.buttons["intro-skip"].tap()
  XCTAssertTrue(app.buttons["daily-card"].waitForExistence(timeout: 8))
  app.terminate()
  app.launchArguments = args
  app.launch()
  XCTAssertTrue(app.buttons["daily-card"].waitForExistence(timeout: 8))
  XCTAssertFalse(title.exists)
 }

 @MainActor func testLandscapeAndLargeText() {
  let app=XCUIApplication();app.launchArguments=["--qa-silent","--qa-skip-intro","-AppleLanguages","(en)","-AppleLocale","en_US","-UIPreferredContentSizeCategoryName","UICTContentSizeCategoryAccessibilityXL"];app.launch()
  XCTAssertTrue(app.buttons["daily-card"].waitForExistence(timeout:15));shot(app,"accessibility-large-text")
  XCUIDevice.shared.orientation = .landscapeLeft
  XCTAssertTrue(app.buttons["daily-card"].waitForExistence(timeout:5));shot(app,"adaptive-landscape")
  XCUIDevice.shared.orientation = .portrait
 }

 @MainActor func testLocalizedLaunches() {
  let languages = [
   ("de", "Rezepte", "Mit Obst beginnen"),
   ("pt-BR", "Receitas", "Comece pelas frutas"),
   ("fr", "Recettes", "Commence par les fruits"),
   ("es", "Recetas", "Empieza por la fruta"),
   ("it", "Ricette", "Inizia dalla frutta")
  ]
  for (locale, title, firstScene) in languages {
   let app = XCUIApplication()
   app.launchArguments = ["--qa-silent", "--qa-reset-intro", "-AppleLanguages", "(\(locale))", "-AppleLocale", locale]
   app.launch()
   let intro = app.staticTexts["intro-title"]
   XCTAssertTrue(intro.waitForExistence(timeout: 15))
   XCTAssertEqual(intro.label, firstScene)
   XCTAssertEqual(app.staticTexts["intro-brand"].label, "Sweethie Book")
   app.buttons["intro-skip"].tap()
   XCTAssertTrue(app.buttons[title].firstMatch.waitForExistence(timeout: 15))
   XCTAssertEqual(app.staticTexts["bar-brand"].label, "Sweethie Book")
   shot(app, "locale-\(locale)")
   app.terminate()
  }
 }
 @MainActor func testTier1VisualLanguages() {
  continueAfterFailure = false
  let cases = [
   ("en-US", "en_US", "Start with fruit", "Strawberry sunrise", "250 ml"),
   ("de-DE", "de_DE", "Mit Obst beginnen", "Erdbeer-Sonnenaufgang", "250 ml"),
   ("ja-JP", "ja_JP", "果物から始めよう", "いちごの朝焼け", "250 mL"),
   ("fr-CA", "fr_CA", "Commence par les fruits", "Aurore de fraise", "250 ml"),
   ("ru-RU", "ru_RU", "Start with fruit", "Strawberry sunrise", "250 ml")
  ]
  let app = XCUIApplication()
  for (tag, region, firstScene, recipe, volume) in cases {
   app.launchArguments = ["--qa-silent", "--qa-reset-intro", "--qa-featured-strawberry",
                          "-AppleLanguages", "(\(tag))", "-AppleLocale", region]
   app.launch()
   let intro = app.staticTexts["intro-title"]
   XCTAssertTrue(intro.waitForExistence(timeout: 15), tag)
   XCTAssertEqual(intro.label, firstScene, tag)
   XCTAssertEqual(app.staticTexts["intro-brand"].label, "Sweethie Book", tag)
   shot(app, "tier1-\(tag)-intro")
   app.buttons["intro-skip"].tap()
   let featured = app.buttons["daily-card"]
   XCTAssertTrue(featured.waitForExistence(timeout: 15), tag)
   XCTAssertEqual(app.staticTexts["bar-brand"].label, "Sweethie Book", tag)
   shot(app, "tier1-\(tag)-catalog")
   featured.tap()
   let gauge = app.descendants(matching: .any)["pour-gauge"].firstMatch
   XCTAssertTrue(gauge.waitForExistence(timeout: 8), tag)
   XCTAssertEqual(gauge.value as? String, volume, tag)
   XCTAssertTrue(app.staticTexts[recipe].firstMatch.exists, tag)
   if tag == "de-DE" {
    XCTAssertEqual(app.staticTexts["amount-mango"].label, "53,3 g")
   }
   shot(app, "tier1-\(tag)-recipe")
   if tag == "fr-CA" {
    let shopping = app.buttons["add-shopping"]
    reveal(shopping, in: app)
    XCTAssertTrue(shopping.isHittable, tag)
    XCTAssertTrue(shopping.label.contains("liste d’épicerie"), shopping.label)
   }
   app.terminate()
  }
  app.launchArguments = ["--qa-silent", "-AppleLanguages", "(en-US)", "-AppleLocale", "en_US"]
  app.launch()
  XCTAssertTrue(app.buttons["daily-card"].waitForExistence(timeout: 12))
  XCTAssertFalse(app.staticTexts["intro-title"].exists)
 }
 @MainActor func testVisibleBrandSurfaces() {
  continueAfterFailure = false
  let app = XCUIApplication()
  app.launchArguments = ["--qa-silent", "--qa-skip-intro", "--qa-brand-notification",
                         "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
  app.launch()
  XCTAssertTrue(app.staticTexts["bar-brand"].waitForExistence(timeout: 12))
  XCTAssertEqual(app.staticTexts["bar-brand"].label, "Sweethie Book")
  app.buttons["Preferences"].tap()

  let allowReminders = app.buttons["Allow reminders"]
  XCTAssertTrue(allowReminders.waitForExistence(timeout: 6))
  let allowed = app.staticTexts["Notifications are allowed on this device."]
  let alreadyAllowed = allowed.exists
  allowReminders.tap()
  if !alreadyAllowed {
   let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
   let permissions = springboard.alerts.buttons.matching(NSPredicate(format: "label IN %@", ["Allow", "Разрешить"]))
   if permissions.firstMatch.waitForExistence(timeout: 5) { permissions.firstMatch.tap() }
  }
  XCTAssertTrue(allowed.waitForExistence(timeout: 8))
  let pause = expectation(description: "Local notification is presented")
  DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { pause.fulfill() }
  wait(for: [pause], timeout: 4)
  takeFullScreen("brand-notification")

  let brand = app.staticTexts["settings-brand"]
  reveal(brand, in: app)
  XCTAssertTrue(brand.isHittable)
  XCTAssertTrue(brand.label.hasPrefix("Sweethie Book · "))
  shot(app, "brand-settings")
  let export = app.buttons["Export file"]
  let top = app.navigationBars["Preferences"].frame.maxY
  app.swipeDown()
  for _ in 0..<4 {
   if export.exists && export.isHittable && export.frame.midY > top + 20 { break }
   if export.exists && export.frame.midY < top + 20 { app.swipeDown() }
   else { app.swipeUp() }
  }
  XCTAssertTrue(export.isHittable)
  XCTAssertGreaterThan(export.frame.midY, top + 20)
  export.tap()
  let name = app.descendants(matching: .any)
   .matching(NSPredicate(format: "label CONTAINS %@ OR value CONTAINS %@", "Sweethie Book - Records", "Sweethie Book - Records")).firstMatch
  let save = app.buttons["Save"].firstMatch
  let pickerShown = save.waitForExistence(timeout: 8) || name.exists
  takeFullScreen("brand-export")
  XCTAssertTrue(pickerShown)
  if app.buttons["Cancel"].firstMatch.exists { app.buttons["Cancel"].firstMatch.tap() }
 }

 @MainActor private func takeFullScreen(_ name: String) {
  let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
  attachment.name = name
  attachment.lifetime = .keepAlways
  add(attachment)
 }

 @MainActor func testWidgetsInHomeGallery() throws {
  executionTimeAllowance = 230
  let app=XCUIApplication();app.launchArguments=["--qa-clean","--qa-silent","--qa-skip-intro","-AppleLanguages","(en)","-AppleLocale","en_US"];app.launch()
  XCTAssertTrue(app.buttons["daily-card"].waitForExistence(timeout:15))
  let recipe=app.buttons["recipe-strawberry"]
  for _ in 0..<5 {if recipe.exists && recipe.isHittable{break};app.swipeUp()}
  XCTAssertTrue(recipe.exists);recipe.tap();app.buttons["favorite-toggle"].tap();app.swipeUp();app.swipeUp()
  reveal(app.buttons["add-plan"], in: app);app.buttons["add-plan"].tap();app.buttons["save-plan"].tap();app.buttons["Done"].firstMatch.tap()
  XCUIDevice.shared.press(.home)
  let sb=XCUIApplication(bundleIdentifier:"com.apple.springboard")
  let icons = sb.icons.matching(identifier: "Sweethie Book")
  guard icons.firstMatch.waitForExistence(timeout: 10),
        let icon = icons.allElementsBoundByIndex.filter(\.isHittable)
         .min(by: { $0.frame.midY < $1.frame.midY }) else {
   throw XCTSkip("The app icon on the Home Screen grid is unavailable.")
  }
  icon.press(forDuration:1.3)
  let tree=XCTAttachment(string:sb.debugDescription);tree.name="widget-context-accessibility";tree.lifetime = .keepAlways;add(tree)
  shot(sb,"widget-context-menu")
  let small = sb.buttons.matching(NSPredicate(format: "label ==[c] %@", "Small widget")).firstMatch
  let large = sb.buttons.matching(NSPredicate(format: "label ==[c] %@", "Large widget")).firstMatch
  var big = false
  if small.exists && small.isEnabled {
   small.tap()
  } else if large.exists && large.isEnabled {
   large.tap()
   big = true
  } else {
   let edit=sb.buttons["Edit Home Screen"].firstMatch
   guard edit.exists else {throw XCTSkip("Widget controls are not exposed by this Home Screen context menu.")}
   edit.tap()
   if sb.buttons["Edit"].firstMatch.waitForExistence(timeout:5){sb.buttons["Edit"].firstMatch.tap()}
   let addWidget=sb.buttons["Add Widget"].firstMatch
   guard addWidget.waitForExistence(timeout:5) else {throw XCTSkip("Widget gallery entry control is not exposed by this OS layout.")}
   addWidget.tap()
   let search=sb.searchFields.firstMatch.waitForExistence(timeout:5) ? sb.searchFields.firstMatch:sb.textFields.firstMatch
   guard search.waitForExistence(timeout:2) else {throw XCTSkip("Widget gallery search is not exposed by this OS layout.")}
   search.tap();search.typeText("Sweethie Book")
   let result=sb.staticTexts["Sweethie Book"].firstMatch
   XCTAssertTrue(result.waitForExistence(timeout:15));guard result.exists else{return};result.tap()
   let add = sb.buttons.matching(NSPredicate(format: "label MATCHES[c] %@", "\\s*Add Widget\\s*")).firstMatch
   XCTAssertTrue(add.waitForExistence(timeout: 8))
   guard add.exists else { return }
   shot(sb, "widget-gallery-preview")
   add.tap()
   XCTAssertFalse(add.exists)
  }
  if sb.buttons["Done"].firstMatch.exists { XCUIDevice.shared.press(.home) }
  let delay=expectation(description:"Widget timeline rendering");DispatchQueue.main.asyncAfter(deadline:.now()+3){delay.fulfill()};wait(for:[delay],timeout:5)
  if big {let name=B7.aV.first{$0.id=="strawberry"}!.n;XCTAssertTrue(sb.descendants(matching:.any).matching(NSPredicate(format:"label CONTAINS %@",name)).firstMatch.waitForExistence(timeout:20))}
  shot(sb,"installed-home-widget")
 }

 #endif
}

#if PURE_ORCHARD
@main struct QaN8 {
 static func main() {
  let suite=QaK7.defaultTestSuite
  suite.run()
  guard let run=suite.testRun,run.executionCount==5,run.totalFailureCount==0 else {exit(1)}
 }
}
#endif
