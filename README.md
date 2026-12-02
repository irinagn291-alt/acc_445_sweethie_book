# Sweethie Book

Universal SwiftUI recipe book for iPhone and iPad, iOS 17.4 or later. Free, without ads, purchases, accounts, third-party libraries or a backend.

Open `SmoothieBook.xcodeproj`, select the shared **SmoothieBook** scheme. The app target is **OrchardLeaf**; **GlassNote** is its WidgetKit extension; **OrchardChecks** is the UI/logic test bundle. Five product Swift files and one test Swift file are used.

## Product

- One hundred bundled recipes, twenty-four ingredients, individual AI-generated illustrations and the original icon. Search includes recipe names and ingredients. Filters cover seasonal collections, dairy-free recipes and recipes with at least 10 g of protein per serving.
- Recipe details include edible ingredient quantities sized to the glass, estimated energy and macronutrients, allergen notes and preparation steps. The original 1–8 serving sizes are available when planning or shopping. Nutrition is an estimate from typical ingredient values, not a lab analysis. Seasonal collections use Northern Hemisphere seasons and say so in the interface.
- Fridge selection ranks matches by ingredient coverage and can restrict results to complete recipes. Ingredient inventory is a presence check, not a quantity inventory.
- A dated Monday–Sunday planner supports two drinks per day, replacing/removing entries and changing portions. Weeks can be browsed a year in either direction.
- Shopping combines the chosen week's plan with extra recipe portions, sums compatible gram/milliliter quantities, optionally omits stocked ingredients, saves checks by week/item/quantity and exports through the system share sheet.
- Favorites, fridge, plan, shopping quantities and preferences persist atomically on the device. No sample favorites or plan entries are created.
- Preferences can export and import favorites and planned drinks as a file. The journal and fridge are saved locally.
- Local recipe notifications are scheduled for fourteen days and renewed at launch/foreground. Water notifications repeat during configured hours at 1–4 hour intervals. Permission is requested only from preferences. No intake target or medical recommendation is given.
- A planned drink can be exported to Apple Reminders. Re-exporting the same dated entry updates its exported reminder. Changes to the app's plan do not remove previously exported system reminders; the interface explains this.
- Widgets: small daily recipe with photo; medium daily recipe and today's two planned drinks; large week plan, water reminder preference and favorites; inline, circular and rectangular Lock Screen layouts. Local App Group storage, no widget network calls, deep links into recipes and the planner. Preferences include previews of the exact widget views.
- EN, DE, PT-BR, FR, ES and IT cover UI, recipe/ingredient names, notifications, permission explanations and ASO keywords.

## Pantry blends and journal

My fridge filters 100 offline recipes by stock, texture and ingredient exclusions. Recipe quantities scale to 250, 500 or 750 ml or a custom volume between 100 and 1,500 ml using the estimated yield. The detail screen compares two permitted ingredient sets and recalculates both nutrition panels. The shopping and planner controls use the original recipe and serving size.

The journal opens from the Recipes toolbar. It records the actual blend and totals ingredients marked in My fridge when each blend was logged. Seasonal tasks count separate days in the listed month. Technique cards unlock after two distinct recipes using the technique. All these records live in the app’s local state file. Recipe images are AI illustrations.

## Visual presentation

The daily portrait opens the recipe workbench. SwiftUI Canvas draws the measuring glass from the selected volume. The scale and presets feed the same calculation as the ingredient quantities. The first-launch introduction uses a finger-driven fruit-to-glass morph, tap navigation, Skip, and the system Reduce Motion setting.

## Build and QA

`Tools/build.sh RUN` builds a generic Simulator app using the factory build queue. `Tools/archive.sh RUN` creates an unsigned device archive. The project builds from the bundled Resources files. Tools/prepare.py was the generator for the original twelve-recipe prototype. Set a development team in Xcode to make a signed device build.

Simulator QA must be invoked through the factory pool, never by running `Tools/qa.sh` directly:

```sh
python3 <factory-root>/gf/genesis/simulator_pool.py TEMPLATE_UDID bash Tools/qa.sh RUN
```

To exercise the pantry scenario on one template, pass the optional test identifier OrchardChecks/QaK7/testPantryBlendAtTwoVolumesAndJournal after the run name. An iPhone run follows with the iPad template after it saves iPhone evidence. An iPad run can also be started separately. Use a new run name for a fresh result. The tests use the app’s silent QA mode. Set GF_RECORD_INTRO=1 to record the onboarding test from the disposable simulator. A comma-separated argument selects multiple tests for the same run.

The entire QA script uses `GF_SIMULATOR_UDID`, disables parallel testing, and exports results, attachments and screenshots before its disposable simulator exits. See `QA/` for evidence and `REPORT.md` for final observed results.

`Tools/host-checks.sh` executes the five shared Foundation model tests on the host, without starting a simulator or testing the iOS interface. The same test methods are also included in the simulator test bundle. Use `Tools/audit.py --bundle <path-to-OrchardLeaf.app>` to verify compiled interface, catalog and permission resource parity in the app and widget.

`Tools/audit.py` checks source hashes, localization parity, source-file budget, UI vocabulary, machine-path absence and fresh project object IDs against the other available projects. It reads those projects but never changes them. `StoreMetadata.json` contains localized store text.

## SDK decisions and configuration

A separate WidgetKit extension is required by Apple, despite the source brief's one-target shorthand. There is exactly one application target. [Apple: creating a widget extension](https://developer.apple.com/documentation/widgetkit/creating-a-widget-extension).

The specific Smoothie Book brief explicitly excludes Live Activities because it has no timed process. `NSSupportsLiveActivities` is false; no artificial activity or background timer is provided.

Both `NSRemindersUsageDescription` and the modern `NSRemindersFullAccessUsageDescription` are localized through `InfoPlist.xcstrings`. iOS 17+ requests reminders with `requestFullAccessToReminders`. No calendar, camera, microphone, location or HealthKit permission is included. [Apple: accessing the event store](https://developer.apple.com/documentation/eventkit/accessing-the-event-store).

The app declares the requested APNs entitlement and `remote-notification` background mode. It has no push server, does not request remote device tokens and promises no remotely triggered delivery. All visible notifications are local.

The app uses SwiftUI `App` / `WindowGroup`, an explicit single-scene manifest and scene-phase callbacks for foreground work. This follows the modern scene lifecycle requirement. [Apple: scene-based lifecycle](https://developer.apple.com/documentation/uikit/transitioning-to-the-uikit-scene-based-life-cycle).

No external recipe or nutrition API is needed. The developer does not receive personal data. A privacy explanation is available in preferences; a public privacy-policy URL and support contact must be supplied by the owner for a future App Store submission.

Generated food images are editorial illustrations of ingredients and serving style, not photographs documenting a tested cooking result. Source prompts and preparation details are in `QA/asset-provenance.json`.
