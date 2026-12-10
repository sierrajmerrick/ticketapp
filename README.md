# eventsapp

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Firestore event catalog

The homepage and calendar subscribe to the public `shows` collection in
Firestore. Use a stable document ID for each event. Existing cart entries for
the original sample shows use IDs `1`, `2`, and `3`.

Each document needs `title` (string), `date` (a string like `2026-12-18` in
the event's local calendar), and `price` (number, in dollars). The optional
string fields are `time`, `city`, `postalCode`, `venue`, `artist`,
`description`, `imagePath` (a bundled asset path), and `stripeLink`. If
using a Firestore Timestamp for `date`, store the intended date at midnight
UTC. Only publish documents intended to be visible to all visitors.

The `firestore.rules` file allows signed-in and signed-out visitors to read
the catalog. Manage event documents through the Firebase console or a trusted
admin backend. Deploy rules independently of the website with
`firebase deploy --only firestore:rules --project eventsappfinalproj`.
