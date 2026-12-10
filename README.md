# Daisy Chain Tickets

## Run the web app

With Flutter, the Firebase CLI, and the FlutterFire CLI installed, sign in with
a Firebase account that can access the project. Generate the local Firebase
configuration before running the app.

```sh
firebase login
flutterfire configure --project=eventsappfinalproj --platforms=web
flutter pub get
flutter run -d web-server --web-port=8080
```

Open [the local app](http://127.0.0.1:8080/) in a browser.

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


## Cart and Stripe

The active cart uses Firestore for signed-in users and memory for visitors.
The cart's checkout button displays a placeholder. Individual events can
offer Instant Buy when they have a Stripe Payment Link.

The existing Firebase function in `functions/index.js` supports the original
numeric sample-show IDs. It remains available for future integration with the
Firestore catalog. It resolves names and prices on the server and reads the
`STRIPE_SECRET_KEY` from Firebase Secret Manager.
