# Sweethie Book · Acceptance report

## Tier‑1 localization

Sweethie Book supports en-US, en-GB, en-CA, fr-CA, en-AU, de-DE, fr-FR, it-IT, nl-NL, ja-JP, ko-KR, sv-SE, da-DK, nb-NO and fi-FI. Spanish and Brazilian Portuguese remain available. The app follows the system’s language preferences and falls back to US English when none of the preferred languages is supported. English markets share copy and use regional formats. French markets share the recipe catalog. Canadian French has local shopping terminology.

The onboarding, recipe and pantry screens, planner, shopping list, journal, settings, widgets, local notifications, Reminders permission text and export labels use localized resources. The catalog includes localized names for 100 recipes and 24 ingredients. Preparation techniques, seasonal challenges and collection cards use the same language as the app. Numeric values, dates and times use regional formats. Gram and milliliter quantities retain their units across regions. Saved records, recipe IDs and export data remain compatible.

The compiled app and WidgetKit extension each contain 198 interface keys in 14 resource locales and the complete catalog. The bundle audit checks matching keys, stable catalog IDs, format placeholders, both Reminders descriptions, the launch storyboard and exact brand spelling. Five host tests passed, including system language negotiation for all 15 Tier‑1 markets, fallback, regional formatting and catalog parity. [Compiled bundle audit](QA/tier1-bundle-audit.json) · [Host tests](QA/host-logic-tests.log) · [Simulator build](QA/tier1-quality-build.log)

The updated simulator build passed with a two-job limit. The first US English capture shows the current catalog on an iPhone, with Strawberry sunrise selected as the featured recipe. Four silent UI tests passed on iPhone 18 Pro and iPad Pro 13″. The runs covered the first launch, forward and reverse onboarding gestures, skip and relaunch, pantry exclusions, 250 and 750 ml scaling, swaps, journal persistence, planner, shopping and favorites. Each device also ran US English, German, Japanese, Canadian French and an unsupported-language launch that returned to US English. The first iPad run exposed a test lookup tied to the phone-style tab bar. The repeated iPad test verified Canadian French on the recipe’s shopping button. [iPhone catalog before the copy review](QA/Tier1Review/iPhone-en-US-home-before-audit.png) · [English overview](QA/Tier1Review/overview.png) · [iPhone UI run](QA/iPhone-sweethie-quality-test.log) · [iPad UI run](QA/iPad-sweethie-quality-retry2-test.log)

The newly translated interface and catalog have no independent native-speaker review. There is no watchOS target.

## Copy review

The quality review corrected three directions across the supported languages. The onboarding now ties recalculation to selecting a glass volume. The empty journal state describes ingredients actually used from My fridge. The frozen-fruit technique tells readers to blend the fruit with the liquid listed in the recipe. A compiled-resource check flags copied English sentences and recipe titles in other languages. The catalogue and controls use the existing original artwork and keep the kitchen workflow silent.

## Bar counter and recipe workflow

The catalog opens on a portrait of the featured drink. The pantry matches recipes against available ingredients, selected texture and exclusions. Ingredients that were ruled out are removed from replacement options. A recipe with no safe composition is omitted from pantry matches.

The workbench puts the drink portrait next to a graduated measuring glass. Choose 250, 500 or 750 ml, or a custom amount from 100 to 1,500 ml in 25 ml increments. The fill line and ingredient quantities track the selected amount. The comparison shows two compositions with quantities, estimated nutrition and allergens. The columns stack at accessibility text sizes.

The acceptance recipe uses 80 g of strawberries at 250 ml and 240 g at 750 ml. The test removes blueberries from the available swaps, uses cherries, compares both versions and confirms the 750 ml drink remains in the journal after relaunch. The journal sums the quantities of foods marked as stocked at the time of blending. The 12 seasonal challenges use blends logged on three separate days. Four technique cards unlock after making two different recipes with the relevant technique. [Previous iPhone walkthrough](QA/iPhone-sweethie-bar-brand-retry2-test.log) · [Previous iPad walkthrough](QA/iPad-sweethie-bar-brand-test.log)

The 100 recipes have distinct compositions, estimated yields, textures and at least one substitution each. Their proportions, catalog integrity and scaling were checked in software. Yield may vary with produce and equipment. The drink images are generated editorial illustrations, and the recipes have no documented kitchen trials. [Catalog audit](QA/catalog-audit.json) · [Image provenance](QA/asset-provenance.json)

## Onboarding and product name

The SwiftUI Canvas animation follows the touch in both directions as fruit segments spiral into a drink and the outline becomes a measuring glass. Reduce Motion switches scenes without intermediate movement. The onboarding supports Skip, forward and back buttons, and direct scene selection. Finishing opens the featured recipe. Skipping opens the catalog. Both choices persist across launches. [iPhone morph video](QA/Tier1Review/iPhone-en-US-onboarding.mp4) · [iPad morph video](QA/Tier1Review/iPad-en-US-onboarding.mp4)

The native launch screen, onboarding, catalog, settings, notification, widget and export surfaces use “Sweethie Book.” [iPhone launch screen](QA/VisualReview/iPhone-launch.jpg) · [iPad launch screen](QA/VisualReview/iPad-launch.jpg) · [Settings](QA/VisualReview/iPhone-settings.png) · [Notification](QA/VisualReview/iPad-notification.png) · [Export](QA/VisualReview/iPhone-export.png) · [Installed widget](QA/VisualReview/iPad-widget.png)

## Project and distribution

The Scratch account is `acc_445` and the bundle ID is `com.smoothiebook.app`. The app targets iPhone and iPad on iOS 17.4 or later and embeds the GlassNote WidgetKit extension. Icons were outside this update. Publishing and distribution signing were outside the task. Cross-device CloudKit verification requires a signed build, a registered container and App Group, and an Apple account. The disposable simulators use local storage.

Earlier artifacts include the [full iPhone run](QA/iPhone-sweethie-bar-01-retry3-test.log), the [extended iPad run](QA/iPad-sweethie-bar-01-test.log), the [installed iPad widget check](QA/iPad-sweethie-bar-widget2-test.log), and an [unsigned device archive](Artifacts/SmoothieBook-unsigned-bounded.xcarchive). The historical source hash for the factory’s `concepts15nov/README.md` does not match the current file. This update was scoped to the Sweethie Book app directory.
