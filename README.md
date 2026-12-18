# GameZone • Gaming marketplace

## Start with your existing Firebase project

Your project ID is **gamezone-238da**. Keep your old local project as a backup. Extract the new ZIP into a separate folder and open the gamezone directory containing pubspec.yaml in VS Code. Use this folder for the following commands.

1. In Firebase Console, open GameZone → Authentication → Sign-in method. Enable Email/Password if needed.
2. In Firestore Database, select the existing (default) database. The included firestore.rules is unchanged from the first GameZone ZIP. If already published, keep it. Otherwise open Rules, review the contents of firestore.rules and publish them in this class project. This replaces the current rules, so preserve any custom edits.
3. In VS Code, open Terminal → New Terminal. Use Flutter stable, an Android SDK and an emulator or phone. The widget checks used Flutter 3.50.3. Android needs API 24 or higher. The iOS project needs a Mac, Xcode and iOS 15 or higher.
4. Use the FlutterFire CLI from the Firebase lecture. If you already have the Firebase CLI and FlutterFire CLI, skip the installation commands. The npm command requires Node.js. It installs a developer tool only.

```powershell
flutter doctor
flutter pub get
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --project=gamezone-238da --platforms=android --out=lib/firebase_options.dart
```

Sign in with the Google account that owns GameZone. Accept replacement of the placeholder lib/firebase_options.dart. The existing Android package name is com.gamezone.gamezone. If prompted, reuse a matching registered app. If PowerShell cannot find flutterfire, run the same configure command with dart pub global run flutterfire_cli:flutterfire in place of flutterfire. For Android and iOS on macOS use --platforms=android,ios. Do not enter a private key in the app.

## Enter products by hand

Open [GameZone Firestore](https://console.firebase.google.com/project/gamezone-238da/firestore). Under Data, choose Start collection. Enter **products** in lowercase and click Next. Set the document ID to **nova**. Do not choose Auto-ID. Add the six fields in the first table and save. For each remaining table choose Add document inside products. If you already entered a product, check its existing fields instead of creating a duplicate.

The document ID goes at the top, outside the six fields. Type price and image as whole numbers with no currency signs. All other values are strings. The image number selects one picture in the bundled assets/gear.png sheet. Keep the file. No Storage upload is required.

### 1. Document ID `nova`

| Field | Type | Value |
|---|---|---|
| name | string | Nova G1 |
| category | string | Controllers |
| price | number | 2399 |
| platform | string | PC • Bluetooth |
| description | string | Dual analog sticks, textured grips and responsive triggers for racing nights and co-op campaigns. |
| image | number | 0 |

### 2. Document ID `frost`

| Field | Type | Value |
|---|---|---|
| name | string | Frost 68 |
| category | string | Keyboards |
| price | number | 3199 |
| platform | string | PC / Mac • USB-C |
| description | string | A compact mechanical layout with quiet linear switches and dedicated arrow keys. Leaves extra room for mouse movement. |
| image | number | 1 |

### 3. Document ID `echo`

| Field | Type | Value |
|---|---|---|
| name | string | Echo Pro |
| category | string | Headsets |
| price | number | 1999 |
| platform | string | PC / Console • 3.5 mm |
| description | string | Closed ear cups isolate game audio. Position the flexible boom mic close for clear team chat. |
| image | number | 2 |

### 4. Document ID `drift`

| Field | Type | Value |
|---|---|---|
| name | string | Drift Air |
| category | string | Mice |
| price | number | 1299 |
| platform | string | PC • 2.4 GHz |
| description | string | A lightweight honeycomb shell and smooth feet for quick flicks. Includes a wireless USB receiver. |
| image | number | 3 |

### 5. Document ID `pulse`

| Field | Type | Value |
|---|---|---|
| name | string | Pulse TKL |
| category | string | Keyboards |
| price | number | 2599 |
| platform | string | PC • USB-C |
| description | string | Tactile switches, programmable RGB lighting and a full function row in a tenkeyless frame. |
| image | number | 4 |

### 6. Document ID `prism`

| Field | Type | Value |
|---|---|---|
| name | string | Prism Duo |
| category | string | Controllers |
| price | number | 1799 |
| platform | string | PC / Android • Bluetooth |
| description | string | A translucent shell with dual vibration motors and low-profile buttons. Pair it with your phone or laptop. |
| image | number | 5 |

### 7. Document ID `cloud`

| Field | Type | Value |
|---|---|---|
| name | string | Cloud Lite |
| category | string | Headsets |
| price | number | 1499 |
| platform | string | PC / Mobile • Bluetooth |
| description | string | Soft cushions, a padded headband and a built-in microphone for casual play and voice calls. |
| image | number | 6 |

### 8. Document ID `ember`

| Field | Type | Value |
|---|---|---|
| name | string | Ember X |
| category | string | Mice |
| price | number | 999 |
| platform | string | PC • Wireless USB |
| description | string | A sculpted right-hand grip with two thumb buttons and adjustable sensitivity for work and play. |
| image | number | 7 |

### 9. Document ID `cast`

| Field | Type | Value |
|---|---|---|
| name | string | Cast One |
| category | string | Streaming |
| price | number | 2899 |
| platform | string | PC / Mac • USB-C |
| description | string | A directional desktop microphone with a tilting stand and front gain control for streams and podcasts. |
| image | number | 8 |



## Run the app and practice your demonstration

Start an emulator or connect your phone with USB debugging enabled. In the same terminal run the commands below.

```powershell
flutter devices
flutter run
```

1. Try an invalid email and mismatched passwords. Create an account with at least six password characters. Use your own email for password reset.
2. Open Profile → Delivery details. Save a name, phone number with 8 to 15 digits and a fictional street address for the demo.
3. Search for Bluetooth, select Controllers and use the price filter up to EGP 2000. Prism Duo should match. Save it, open Wishlist, and return to Shop. Clear the filters.
4. Add two Nova G1 controllers and one Ember X mouse. Explain the EGP 5797 total as 2 × 2399 + 999. Try removing and re-adding an item.
5. Review the cart and place a cash-on-delivery order. Open order history. Verify that the cart cleared and the receipt retained the item prices.
6. Log out and sign in again. Check the saved wishlist and order. Use a second account to demonstrate that the two accounts have separate data.

## Read the code in this order

All paths below start in lib/. Each screen is a separate Dart file. Shared widgets are reused so changes to the product card or delivery form apply everywhere.

| File | What to explain |
|---|---|
| main.dart | Firebase initialization and the listener that chooses login or shop |
| login_screen.dart | Form validation, password visibility, sign-in and reset email |
| signup_screen.dart | Check password confirmation and register with Firebase Authentication |
| market.dart | Wait for the profile, listen for changes, combine it with the catalog |
| store_tabs.dart | Change tabs with setState and keep their scroll and search state |
| home_screen.dart | Use a loop to match each product against search, category and price |
| product_grid.dart | GridView.builder creates one card for each matching product |
| product_widgets.dart | Product picture and reusable heart button |
| product_details_screen.dart | Show the selected product and add it to the cart |
| favorites_screen.dart | Match saved product IDs to the current catalog |
| cart_screen.dart | Change quantity, remove products and calculate total |
| profile_screen.dart | Show account, delivery information, order history and logout |
| edit_profile_screen.dart | Save edits to the current user’s document |
| delivery_fields.dart | Validate name, phone and address in both delivery forms |
| checkout_screen.dart | Review items and place an order once |
| orders_screen.dart | List receipts with their original prices, newest first |
| store.dart | Product and Basket classes, totals and Firestore reads and writes |
| app_theme.dart | Shared Material theme, colors and typography |
| helpers.dart | Validation, navigation and feedback messages |
| firebase_options.dart | Project-specific settings generated by FlutterFire |

## What goes beyond the lectures

The app uses StatefulWidget, StatelessWidget, controllers, dispose, setState, lists, maps, loops, Navigator and ThemeData. The Firebase work requires some additional concepts.

- A Future represents a result that arrives later. FutureBuilder waits for profile setup.
- A stream can deliver many results. StreamBuilder refreshes the shop after a database update. Local search and tab choices only need setState.
- A transaction reads the latest data and commits related changes together. If a price changes during checkout, the app asks the shopper to review the cart again. If checkout fails, the order is not stored and the cart stays available.
- Security rules check who may read and write documents. They also verify each order against the product prices. Product changes are made in the Firebase console by an authorized project member.

## Firestore layout and limits

- products/{id} holds the six fields above.
- users/{uid} holds name, email, phone, address, favorites (a list of IDs) and cart (a map of IDs to quantities). Authentication handles passwords. The app creates profiles automatically.
- users/{uid}/orders/{orderId} holds the purchased items, total, delivery details, payment, status and creation time. The app creates orders automatically.

This version supports nine distinct products per order, up to 99 units of each, whole Egyptian pounds, free shipping and cash on delivery. No online payment, stock reservation or actual delivery service is connected. Internet access is required for transactions. The sample names, descriptions and prices are fictional.

If the catalog is empty, check that you selected gamezone-238da and spelled products and image correctly. If an item is missing, verify its image field. If the app reports a permissions error, check the deployed rules and signed-in account. If you see the setup message, complete FlutterFire configuration and restart the app.

Before submitting, test both user accounts on your own device. Local widget checks cannot confirm the live Firebase connection.
