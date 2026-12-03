# NibbleNest

Ingabire Esther · 27202 · Group B

Plan a canteen week for 5 people or 300, keep every day balanced,
and turn the meals into a shopping list that fits the budget.

## Download
The Android file is built with `flutter build apk --release --split-per-abi`.
After it is published, the phone download is
[the latest release](https://github.com/Esther-ingabire/nibblenest/releases/latest).

## Features
- Create a school or family kitchen, or join one with its code
- Plan breakfast, lunch and dinner for the week
- See which days are balanced: energy, body-building and protective
- Filter recipes: all, energy, body-building, protective
- Add a recipe with a photo from the camera or the gallery
- Shopping quantities scale with the number of people
- Leftovers reduce the next list
- Compare the planned cost with the weekly budget and what you actually paid
- Invite a cook, a planner or a manager

## How it's built
- Flutter, with Provider for state management
- Four layers: models, repositories, state, screens
- Accounts are Firebase Authentication
- The kitchen, the week, and the recipes are Cloud Firestore
- Photos upload to Cloudinary. Firestore stores only the link
- Screens only watch KitchenState

## Run it yourself
1. Clone the repository and run `flutter pub get`.
2. In the Firebase console, create a project and turn on Email/Password sign-in.
3. Add an Android app with the package name `rw.auca.nibblenest`.
4. Download `google-services.json` into `android/app/`. That file stays off GitHub.
5. Open Firestore, then Rules, paste `firestore.rules`, and press Publish.
6. The Cloudinary cloud name and upload preset are in `lib/repositories/photo_repository.dart`.
7. `flutter run`
8. Create an account with an email and a password of at least 6 characters.

## Author
Ingabire Esther: [GitHub](https://github.com/Esther-ingabire)
