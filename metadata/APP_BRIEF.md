<!-- gf-brief source=89e2e1da9d8b4fe328ef44d6d47ddf270ae4f192bdb77f8bc6ea7093b26ae996 written=2026-12-03T00:18:51+03:00 -->
# Sweethie Book

## What it is

Sweethie Book is an offline smoothie recipe book for home blenders who want to use ingredients they already have. It lets people adjust a blend to their glass size, compare ingredient swaps, log what they make, and turn a weekly drink plan into a shopping list.

## Launch and onboarding

1. A cream launch screen shows “Sweethie Book” with no controls.
2. On first launch, the illustrated introduction shows “Sweethie Book” and “Skip” on each page. The first page is “Start with fruit” with “Pick what you have. Your fridge becomes the recipe list.” Tap “Continue” to advance.
3. “Blend your way” says “Choose the texture you like and swap what is missing.” Tap “Back” to return or “Continue” to advance.
4. “Pour to the line” says “Choose your glass size. The ingredient amounts update to match.” Tap “Back” to return or “Pour a smoothie” to open the featured recipe. Swipe horizontally on the illustration or tap any of the three page indicators to move between pages. The indicators’ accessibility labels are the page titles.
5. “Skip” opens “Recipes” directly from any page. “Pour a smoothie” opens the recipe over “Recipes,” and “Done” closes it. Either choice completes onboarding. Later ordinary cold launches open “Recipes.” Launch and onboarding request no permissions.

## Screens

Labels and copy below are the English UI. Icon-only controls are identified by their accessibility labels.

### “Recipes”

- The tab is “Recipes.” The screen masthead shows “RECIPES” above “Sweethie Book.” The “Blend journal” icon opens the journal and the “Preferences” icon opens settings.
- “Recipe of the day” shows a rotating featured recipe with its illustration, name, texture and preparation time. Tap the card to open the recipe. It appears when search is blank and “All recipes” is selected.
- “Search recipes or ingredients” searches recipe titles and the names of their original ingredients. “All recipes” clears the category filter. “Seasonal picks” includes recipes for the current Northern Hemisphere season and year-round recipes. “Dairy free” filters the original recipe by its listed milk allergen. “10 g+ protein” uses the original recipe’s protein estimate. One category filter is active at a time.
- “The recipe collection” shows the result count. Each illustrated row shows the recipe name, its texture and a heart if saved. Tap a row to open the recipe. An empty result shows “No recipes found” and “Try a different ingredient or filter.”

### “My fridge”

- “Tap the ingredients you have. Find a complete recipe or see what is missing.” Under “Ingredients,” tap an ingredient to mark or unmark it as stocked. “Clear” appears after the first selection and clears stock immediately. Stock and exclusions are independent selections.
- “Texture” offers “Any texture,” “Light,” “Creamy” and “Thick.” “Exclude ingredients” expands or collapses a set of switches named for the same ingredients. Each switch adds or removes an exclusion. “Only recipes I can make” limits matches to blends whose ingredients are all marked in stock after compatible substitutions.
- The ingredient controls are “Apple,” “Baby spinach,” “Banana,” “Blueberries,” “Carrot,” “Coconut water,” “Cucumber,” “Fresh ginger,” “Ground cinnamon,” “Lime juice,” “Mango,” “Milk,” “Orange,” “Peach,” “Peanut butter,” “Pear,” “Pineapple,” “Pitted cherries,” “Plain Greek yogurt,” “Rolled oats,” “Strawberries,” “Unsweetened almond drink,” “Unsweetened cocoa” and “Water.”
- “Your matches” ranks recipes by the proportion of ingredients in stock. Each result shows the recipe name and “In stock: [count] of [total].” Tap it to open the recipe with stock-aware substitutions. The empty heading is “What is in your fridge?” when stock is blank or “No complete recipe yet” when filters leave no results. Both show “Select ingredients above, or turn off the complete-recipe filter.”

### Recipe detail

- The title is the selected recipe’s name, with texture and preparation time above it. “Save favorite” and “Remove favorite” are the two labels of the same heart control. “Done” returns to the screen that opened the recipe. The illustration’s photo marker has the accessibility label “Catalog recipe · AI illustration.”
- “GLASS VOLUME” offers “250 ml,” “500 ml,” “750 ml” and “Custom.” The tappable glass gauge, labeled “Glass volume” for accessibility, also selects a volume and supports accessibility adjustments. The custom stepper shows “Glass volume · [volume]” and adjusts from 100 ml to 1,500 ml in 25 ml increments. The default is “250 ml.” Volume changes scale ingredient amounts and estimated nutrition.
- “INGREDIENT SWAP” appears where compatible replacements exist. “Current blend” selects the starting version. Other choices show the exact ingredient names joined by “ → ”, for example “Strawberries → Pitted cherries.” One manual swap can be selected at a time. When selected, “Compare both versions” switches between the active “Ingredients” list and a side-by-side comparison labeled “Current blend” and “With your swap.”
- Ingredient rows show quantities in “g” or “ml,” with stock markers and accessibility hints “In your fridge” or “Missing ingredient.” The nutrition line uses “kcal,” “Protein, g,” “Carbs, g” and “Fat, g.” When an allergen is listed, “Contains” precedes one or more of “Almonds,” “Milk,” “Oats (may contain gluten)” and “Peanuts.” The ingredient, nutrition and allergen displays follow the version shown.
- “Make your smoothie” starts with “Wash produce. Peel where needed, remove stones, cores and tough stems, then chop. Use the listed edible weights.” The middle step is the applicable technique instruction listed under “Blend journal.” The last step is “Blend until smooth, then pour and serve fresh.” The yield note says “Yield is estimated. Let the foam settle, then measure to the selected volume. If the blend falls short, add a little of its liquid ingredient.”
- When the active ingredients match the original recipe, “Original servings for shopping and planning · [count]” adjusts from one to eight servings. “Add ingredients to shopping” adds that many original servings to “Extra recipes” and shows “Ingredients added to your shopping list.” “Add to weekly plan” opens the scheduling sheet. Both use the original serving amounts independently of the glass volume.
- “Log this blend” records the active ingredients, scaled quantities, volume, date, technique, texture and which ingredients came from “My fridge.” On success it changes to the disabled “Blend saved.”
- If an excluded ingredient cannot be replaced, the screen shows the recipe title, illustration, “This blend needs an excluded ingredient” and “Try another recipe from My fridge.” The heart and “Done” remain available.

### “Add to weekly plan”

- “Date” picks a day from the earliest navigable week through the latest. “Meal time” offers “Morning” and “Afternoon.” A freshly opened recipe starts with today, “Morning” and one original serving. The sheet uses the original serving count selected on the recipe screen.
- “Saving replaces the drink already in this date and time.” Tap “Save to plan” to write the slot and close the sheet back to the recipe. “Cancel” closes the sheet without saving.

### “Weekly plan”

- “Two small moments for something fresh. Your plan also builds your shopping list.” Each Monday-to-Sunday week has “Morning” and “Afternoon” slots each day. The current day is highlighted. The left and right arrows are labeled “Previous week” and “Next week” for accessibility. Tap the middle date-range button, labeled “This week” on the current week and “Weekly plan” elsewhere, to return to the current week.
- An empty “Morning” or “Afternoon” slot shows “Choose a recipe.” A filled slot shows the drink and “Servings: [count].” Tap the drink to open its recipe.
- The ellipsis control, “Plan actions,” offers “Change drink or servings,” “Add to Apple Reminders” and “Remove.” The first opens the recipe chooser with the existing count. The second explicitly exports the drink to Apple Reminders, due at 9:00 a.m. for “Morning” or 4:00 p.m. for “Afternoon.” Re-exporting the same slot updates its reminder if it is still available. “Remove” clears the plan slot immediately.
- In the “Choose a recipe” sheet, “Servings: [count]” adjusts from one to eight. Each catalog row shows the recipe name, original estimated calories and time, and “Dairy free” where applicable. Tap a recipe to save it to the slot and return to the plan. “Cancel” closes the sheet without saving.

### “Shopping list”

- The week controls behave as on “Weekly plan.” “Ingredients from this week’s plan plus any recipes added here. Amounts are combined. Fridge items are treated as fully stocked.” The plan contribution comes from the displayed week. “Extra recipes” apply across weeks.
- “Hide ingredients in my fridge” starts on and hides the entire row for each ingredient marked as stocked. Tap any visible ingredient row to check or uncheck it. The row shows the ingredient name and combined amount. Checked names are struck through.
- Under “Extra recipes,” each added recipe has a numeric stepper for its serving count. Decrease to zero to remove that recipe. “Clear” opens “Remove extra recipes? Your weekly plan stays saved.” Confirm with “Clear” or dismiss with “Cancel.”
- “Share list” opens the system share sheet with the visible ingredients, amounts and check marks as text. “Uncheck all ingredients” clears shopping check marks. Both are shown only when there are visible rows.
- The empty state reads “Your basket is ready to fill” and “Plan a drink or add ingredients from a recipe. If everything is in your fridge, turn off the filter to see all quantities.”

### “Favorites”

- “The blends you come back to.” Saved recipe cards show the recipe name, original estimated calories, preparation time, and “Dairy free” where applicable. Tap a card to open the recipe. Use its “Remove favorite” heart to remove it from this list.
- The empty state reads “Your favorites live here” and “Open a recipe and tap the heart to save it.”

### “Blend journal”

- Opens from “Recipes.” “Done” returns there. The segmented control switches between “History,” “Seasonal” and “Cards.”
- “History” shows “Stock used,” which totals the quantities logged from “My fridge” without removing any stock selections. Its empty text is “Only ingredients you used from My fridge will appear here after you log a blend.” Below the “History” heading, the newest logs appear first. Tap a recipe-name row with its volume and timestamp to expand or collapse its ingredient quantities and technique. Before the first log it says “Your logged blends will appear here.”
- “Seasonal” shows “Seasonal challenges,” starting with the current month and wrapping through the year. Each card shows the month, challenge title, ingredient rule, texture if required, and progress out of three. The rule reads “Log a blend with [ingredient] on three different days this month.” Progress uses distinct days in that challenge’s month of the current year.

| Month | Challenge | Ingredient | Required texture |
| --- | --- | --- | --- |
| January | “Winter citrus basket” | “Orange” | Any |
| February | “Creamy cocoa” | “Unsweetened cocoa” | “Creamy” |
| March | “First spring greens” | “Baby spinach” | “Light” |
| April | “Carrot harvest” | “Carrot” | Any |
| May | “Strawberry basket” | “Strawberries” | Any |
| June | “Cherry days” | “Pitted cherries” | Any |
| July | “Three blueberry mornings” | “Blueberries” | Any |
| August | “Soft summer peaches” | “Peach” | “Creamy” |
| September | “Three breakfasts from one apple basket” | “Apple” | Any |
| October | “Pear season” | “Pear” | Any |
| November | “Thick oat breakfasts” | “Rolled oats” | “Thick” |
| December | “Ginger for the holidays” | “Fresh ginger” | Any |

- “Cards” shows “Technique cards.” Each card displays its instruction even while locked. It shows “Practice with two different recipes.” with a count out of two, then “Collected” when earned. Logging blends unlocks cards automatically.

| Card | Instruction |
| --- | --- |
| “Liquids first” | “Start with the listed liquid, then add fruit and blend until smooth.” |
| “Soaked oats” | “Soak the oats in the listed liquid for 5 minutes before adding the other ingredients.” |
| “Frozen fruit” | “Freeze the chopped fruit in one layer ahead of time. Blend it with the listed liquid in a blender rated for frozen fruit.” |
| “Smooth greens” | “Blend the spinach with the listed liquid before adding the fruit.” |

The app assigns “Soaked oats” when the blend contains oats, then “Smooth greens” when it contains spinach, then “Frozen fruit” for other “Thick” blends. Other blends use “Liquids first.”

### “Preferences”

- “Done” closes settings. Under “Gentle reminders,” the introduction says “Choose what helps your routine, then allow notifications. All reminders are scheduled on this device.”
- The “Recipe of the day” switch enables daily recipe notifications. “Recipe reminder time” selects an hour from 6:00 a.m. to 10:00 p.m., defaulting to 9:00 a.m. Tap a daily recipe notification to open that recipe.
- The “Water break” switch reveals “Repeat every,” with options of one to four hours, “First reminder,” with hours from 6:00 a.m. to 10:00 p.m., and “Until,” with hours from the selected start through 11:00 p.m. The defaults are every two hours from 8:00 a.m. through 8:00 p.m. The notification reads “Water break” and “A quiet moment to enjoy a glass of water.” Tap it to open “Weekly plan.” Both notification types use “Sweethie Book” as the notification title.
- “Allow reminders” requests notification permission. “Open system settings” opens the app’s system settings. The status reads either “Notifications are allowed on this device.” or “Notifications are not allowed yet. Your plan is saved normally.”
- The reminder footer says “Water reminders repeat daily during your chosen hours. Daily recipes are scheduled for the next 14 days and renewed when you open the app. Water needs vary; no intake target is prescribed.”
- “Export file” opens the system file-saving interface for favorites and weekly plan records, with the suggested name “Sweethie Book - Records.” “Import file” opens a system file picker for a compatible app export. Imported records merge with existing records by latest edit. The status is “File imported” or “Could not open or save this file.”
- Under “Widgets,” “Preview widgets” opens the preview sheet. The help text says “Add Sweethie Book from the Home Screen widget gallery. The Lock Screen gallery includes today’s plan. Widgets read saved local data and need no network.”
- “Privacy & ingredients” shows the nutrition disclaimer quoted below, “Sweethie Book · 1.3.3 (17),” and these statements:
  - “No advertising, analytics or tracking. Recipes are bundled with the app. No account is needed. Choose a file to open, or send a copy directly to someone. Changes stay on this device until you share again. The developer receives no personal data.”
  - “Reminders access is optional and used only when you export a planned drink. Exported reminders stay in Apple Reminders and are not removed when you edit the plan here.”

### “Preview widgets”

- “Done” returns to “Preferences.” The sheet says “These previews use the same views and saved data as the installed widgets. The system controls widget refresh timing.”
- The previews show “Recipe of the day,” “Today’s plan” and “This week” in different sizes. Empty plan areas say “Nothing planned,” an empty favorites area says “Your favorites live here,” and the weekly widget shows “Water reminders are off” when water alerts are off or unavailable.
- The system widget gallery lists “Sweethie Book” with “A daily recipe, today’s drinks and your week, always available offline.” The small Home Screen widget opens its featured recipe. The other installed Home Screen and Lock Screen widgets open “Weekly plan.” The Lock Screen variants can show a drink name, a count out of two, or today’s planned drinks.

## Features

- “The recipe collection” with search, “Recipe of the day,” “Seasonal picks,” “Dairy free” and “10 g+ protein.”
- “My fridge” stock selection, “Texture,” “Exclude ingredients,” “Only recipes I can make” and ranked matches.
- “Glass volume,” scaled ingredient quantities, “Ingredient swap,” “Compare both versions,” estimated nutrition, allergen markers and “Make your smoothie” instructions.
- “Favorites” and “Weekly plan” with two daily slots, original serving counts and “Add to Apple Reminders.”
- “Shopping list” with combined quantities, “Extra recipes,” fridge filtering, check marks and “Share list.”
- “Blend journal” with “History,” “Stock used,” “Seasonal challenges” and “Technique cards.”
- “Gentle reminders” for “Recipe of the day” and “Water break.”
- “Export file,” “Import file” and offline Home Screen and Lock Screen “Widgets.”

## Behaviours that can look like bugs

- “Recipe of the day” and the masthead disappear while a search or category filter is active. Clear the query and select “All recipes” to restore them. Broaden the query or change filters if “No recipes found” appears.
- “Your matches” requires at least one usable stocked ingredient. Add ingredients to get past “What is in your fridge?” If “No complete recipe yet” appears, add stock, turn off “Only recipes I can make,” select “Any texture,” or review “Exclude ingredients.” “Clear” clears stock only.
- “This blend needs an excluded ingredient” hides preparation, logging, shopping and planning controls for that recipe. Use “Done” and choose a different match or revise exclusions. A compatible replacement can keep a recipe usable while hiding “Original servings for shopping and planning,” “Add ingredients to shopping” and “Add to weekly plan.” Select “Current blend” to undo a manual swap. If the starting blend was already adapted, restore the original ingredients by adjusting stock or exclusions as needed, or open the original recipe from “Recipes.”
- “Compare both versions” only appears after choosing a swap. Returning to “Current blend” closes the comparison. “Blend saved” disables repeat logging for the current setup on that screen. Change volume or swap, or reopen the recipe, to enable “Log this blend” again.
- “Save to plan” overwrites an occupied slot and returns to the recipe. “Choose a recipe” saves as soon as a recipe is tapped and returns to “Weekly plan.” “Previous week” and “Next week” stop 52 weeks in either direction. Tap the middle date-range button to return to “This week.”
- “Add ingredients to shopping” accumulates extra servings on repeated taps. Adding, changing or clearing “Extra recipes” clears shopping check marks. Checks are tied to the week, ingredient and amount, so a change in planned quantity can make a row look unchecked. To get past “Your basket is ready to fill,” plan a drink, add a recipe, or turn off “Hide ingredients in my fridge.”
- “Your favorites live here” persists until a recipe is saved with the heart. “Your logged blends will appear here.” persists until the first log. “Stock used” requires a logged blend containing an ingredient that was marked in “My fridge” when logged. Multiple logs on the same day count once for a seasonal challenge. Repeating the same recipe does not advance “Practice with two different recipes.”
- Turning on “Recipe of the day” or “Water break” alone does not grant system permission. Use “Allow reminders” first, or “Open system settings” after denial. Raising “First reminder” beyond “Until” moves the end up to the start.
- App alerts are titled “Sweethie Book” and dismissed with “OK.” Notification failures show “Notifications are not allowed. Your recipes and plan still work. You can enable alerts in system settings.” or “The reminders could not be scheduled. Please try again.” Reminders export reports “Saved in Apple Reminders.”, “Reminders access was not granted. Your weekly plan remains available here.” or “Could not save to Apple Reminders. Check that a writable reminders list is available.” If an app save fails, the alert says “Could not save changes. Please free device storage and try again.”

## Starter content and resume

The app starts with 100 illustrated smoothie recipes, 24 selectable ingredients, a date-based “Recipe of the day,” 12 monthly “Seasonal challenges” and four “Technique cards.” Favorites, fridge stock, exclusions, weekly plans, extra shopping recipes, check marks and blend history start empty. Both notification switches start off.

Completed onboarding and saved fridge selections, exclusions, favorites, plans, extra recipes, shopping checks, notification settings and logged blends persist on this device. An unfinished onboarding sequence starts over on a cold launch. An unlogged recipe setup, an unsaved plan selection and the last open screen are not restored on a cold launch.

## Permissions

- **Notifications.** Requested when the user taps “Allow reminders” in “Preferences.” iOS supplies the system prompt. There is no custom usage-description string.
- **Apple Reminders.** Full access is requested when the user chooses “Add to Apple Reminders” for a filled plan slot. The English usage description is “Sweethie Book can add the drinks you choose to Apple Reminders. Your recipe plan works without this access.” The usage description is localized. Denying access leaves the in-app plan available.

## Absent

Login and accounts, in-app purchases, ads, analytics, public user-generated content or user-submitted recipes, an account deletion flow, and an App Tracking Transparency prompt are absent. Users can create private plan and journal records from the bundled recipes and explicitly share a shopping list or export favorites and plan records.

## Data and support

The catalog and saved app data are available offline. Changes stay on the device unless the user explicitly exports favorites and plan records, shares the shopping list, or sends a planned drink to Apple Reminders. File import and export cover favorites and plan records. Fridge stock, exclusions, shopping items and check marks, blend history and alert preferences stay local to the app. Apple Reminders entries remain in Apple Reminders after the in-app plan changes. There is no on-screen Contact or Support control.

## Scanning and health

The app scans neither barcodes nor QR codes. It displays estimated calories and macronutrients for recipes, potential ingredient allergens, food preparation instructions and optional water reminders. There are no citations or source links for the nutrition figures, and the app offers no medical guidance, product-health ratings or intake targets.

The recipe screen and “Privacy & ingredients” show “Estimated nutrition per serving, based on typical ingredients. Values vary by brand and portion. Check packaging for allergens. Seasonal picks follow Northern Hemisphere seasons.”

## Platform

iPhone and iPad, with a minimum of iOS 17.4 or iPadOS 17.4. iPhone supports portrait and both landscape orientations. iPad also supports upside-down portrait. Wider screens can show side-by-side content, with layouts that adapt to larger accessibility text.

The app has no region gate or in-app language selector. The UI follows the preferred supported language and is available in English, German, Brazilian Portuguese, French, Canadian French, Spanish, Italian, Dutch, Japanese, Korean, Swedish, Danish, Norwegian Bokmål and Finnish. Canadian French uses French catalog names. English is the fallback. Date, time and number formatting follow the supported language and regional conventions. Weeks start Monday, “Seasonal picks” follow Northern Hemisphere seasons, and quantities stay metric.

## Category

Food & Drink
