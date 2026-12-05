![NibbleNest poster](poster.png)

# NibbleNest

Plan a canteen week for 5 people or 300, keep every day balanced, and turn the meals into a shopping list that fits the budget. Built for school canteens and family kitchens.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?logo=firebase&logoColor=black)
![Provider](https://img.shields.io/badge/State-Provider-E3622F)
![Cloudinary](https://img.shields.io/badge/Photos-Cloudinary-3448C5?logo=cloudinary&logoColor=white)
![Android](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)

[Demo](#demo) · [Download](#download) · [Features](#features) · [Screenshots](#screenshots) · [How it is built](#how-it-is-built) · [Run it yourself](#run-it-yourself)

## Demo

[![Watch the demo](docs/demo-thumbnail.png)](https://drive.google.com/file/d/1FnJiIis7yOnoUun8Ev9So790F5Y3gg_H/view?usp=sharing)

One full journey: create an account, set up a kitchen, plan the week, check that each day is balanced, then turn the week into a shopping list and compare it with the budget.

## Download

[![Download APK](https://img.shields.io/badge/Download-APK%20v1.0.0-E3622F?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Esther-ingabire/nibblenest/releases/latest)

<img src="docs/download-qr.png" width="160" alt="QR code to the latest release">

Scan the code with your phone, download `app-release.apk`, and allow installs from your browser when Android asks.

## Features

**Kitchens and people**
- Create an account with email and password
- Create a school or family kitchen, or join one with its code
- Invite a cook, a planner or a manager

**Planning**
- Plan breakfast, lunch and dinner for the whole week
- See which days are balanced: energy, body-building and protective foods
- Filter recipes: all, energy, body-building, protective
- Add a recipe with a photo from the camera or the gallery

**Shopping and budget**
- Shopping quantities scale with the number of people
- Leftovers reduce the next list
- Compare the planned cost with the weekly budget and what you actually paid

## Screenshots

| Welcome | Week | Day |
|:---:|:---:|:---:|
| <img src="screenshots/welcome.png" width="230"> | <img src="screenshots/week.png" width="230"> | <img src="screenshots/day.png" width="230"> |

| Recipes | Shopping list | Budget |
|:---:|:---:|:---:|
| <img src="screenshots/recipes.png" width="230"> | <img src="screenshots/list.png" width="230"> | <img src="screenshots/budget.png" width="230"> |

## How it is built

| Part | Choice |
|---|---|
| App | Flutter and Dart |
| State management | Provider (`KitchenState`) |
| Accounts | Firebase Authentication (email and password) |
| Data | Cloud Firestore: kitchens, weeks, recipes, members |
| Photos | Cloudinary. Firestore stores only the link |

The app has four layers. Each layer only talks to the one below it, and screens only watch `KitchenState`.

```
lib/
├── main.dart              App start, Firebase setup, Provider
├── theme.dart             Colours and text styles
├── models/                Plain data: Recipe, Member
├── repositories/          The only code that talks to Firestore and Cloudinary
│   ├── kitchen_repository.dart
│   └── photo_repository.dart
├── state/                 KitchenState: holds the kitchen and tells screens to redraw
│   └── kitchen_state.dart
├── screens/               One file per screen (week, day, recipes, list, budget...)
├── widgets/               Shared pieces used by many screens
└── data/                  Starter recipes
```

## Run it yourself

You need Flutter 3 and an Android phone or emulator.

```bash
git clone https://github.com/Esther-ingabire/nibblenest.git
cd nibblenest
flutter pub get
```

Set up Firebase first:

1. In the Firebase console, create a project and turn on Email/Password sign-in.
2. Add an Android app with the package name `rw.auca.nibblenest`.
3. Download `google-services.json` into `android/app/`. That file stays off GitHub.
4. Open Firestore, then Rules, paste `firestore.rules`, and press Publish.
5. The Cloudinary cloud name and upload preset are in `lib/repositories/photo_repository.dart`.

Then run it, or build the APK:

```bash
flutter run
flutter build apk --release
```

Create an account with an email and a password of at least 6 characters.

## Author

**Ingabire Esther**
Student ID: 27202 · Group B
Mobile Programming, AUCA Innovation Center
[GitHub](https://github.com/Esther-ingabire)
