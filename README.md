# Daisy Chain Tickets

## Stripe cart checkout

The app's cart uses a Firebase HTTPS Function to create one Stripe Checkout
Session for all selected shows. Prices and product names are validated and
defined by the function; the client never sends prices or Stripe credentials.

Before deploying, configure a Stripe secret key for the Firebase project
(use a test-mode key while testing), then deploy the function:

```sh
firebase functions:secrets:set STRIPE_SECRET_KEY
firebase deploy --only functions
```

The Flutter app posts to the function in the `us-central1` region. If the
Firebase project or region changes, update the endpoint in
`lib/services/stripe_checkout_service.dart`. The function currently redirects
successful and cancelled payments to the Firebase Hosting `web.app` domain;
update its `appUrl` in `functions/index.js` if the app uses another domain.
