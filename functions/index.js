const {onRequest} = require("firebase-functions/v2/https");
const {defineSecret} = require("firebase-functions/params");
const Stripe = require("stripe");

const stripeSecretKey = defineSecret("STRIPE_SECRET_KEY");
const shows = {
  1: {name: "Magic Night", unitAmount: 2500},
  2: {name: "Comedy Live", unitAmount: 3000},
  3: {name: "Rock Festival", unitAmount: 4500},
};

const appUrl = "https://eventsappfinalproj.web.app";

exports.createCheckoutSession = onRequest(
  {cors: true, secrets: [stripeSecretKey]},
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).json({error: "Use POST to create a checkout session."});
      return;
    }

    const requestedItems = req.body && req.body.items;
    if (!Array.isArray(requestedItems) || requestedItems.length === 0 ||
        requestedItems.length > 50) {
      res.status(400).json({error: "The cart must contain between 1 and 50 items."});
      return;
    }

    const quantities = new Map();
    for (const item of requestedItems) {
      const showId = item && Number.isInteger(item.showId) ? item.showId : null;
      const show = showId === null ? null : shows[showId];
      if (!show || !Number.isInteger(item.quantity) || item.quantity < 1 ||
          item.quantity > 99) {
        res.status(400).json({error: "The cart contains an invalid show or quantity."});
        return;
      }
      quantities.set(showId, (quantities.get(showId) || 0) + item.quantity);
    }

    if ([...quantities.values()].some((quantity) => quantity > 99)) {
      res.status(400).json({error: "A ticket quantity cannot exceed 99."});
      return;
    }

    try {
      const stripe = new Stripe(stripeSecretKey.value());
      const session = await stripe.checkout.sessions.create({
        mode: "payment",
        line_items: [...quantities.entries()].map(([showId, quantity]) => {
          const show = shows[showId];
          return {
            quantity,
            price_data: {
              currency: "usd",
              unit_amount: show.unitAmount,
              product_data: {name: show.name},
            },
          };
        }),
        success_url: `${appUrl}/?checkout=success`,
        cancel_url: `${appUrl}/?checkout=cancelled`,
        expires_at: Math.floor(Date.now() / 1000) + 30 * 60,
      });

      res.status(200).json({url: session.url});
    } catch (error) {
      console.error("Unable to create Stripe checkout session.", error);
      res.status(500).json({error: "Unable to create Stripe checkout."});
    }
  },
);
