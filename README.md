# Coffee Bliss

Coffee shop ordering app made with Flutter and Firebase.

- **Customer:** sign up, menu, cart, checkout, live order tracking, feedback, profile
- **Admin:** menu items, orders, coupons, payments, sales, feedback, other admins

## Folders in lib
- `models` - what the data looks like
- `repositories` - all the Firebase code
- `services` - Firebase connection, starting menu, error messages
- `managers` - logged in user and cart
- `payment` - payment methods
- `screens`, `widgets` - what the user sees

## Design patterns
- **Singleton:** `FirebaseService`, `SessionManager`, `CartManager`
- **Repository:** the classes in `repositories`
- **Factory:** `fromMap` in the models, and `PaymentFactory`
- **Strategy:** `PaymentStrategy` (cash, bank transfer, card)
- **Observer:** `CartManager` (ChangeNotifier) and the live Firestore streams

## Setup
1. Put the values of your Firebase project in `lib/firebase_options.dart`.
2. Publish `firestore.rules` in Firebase > Firestore Database > Rules.
3. Sign up in the app, then set `role` to `admin` for your user in Firestore.
4. Log in as admin and put your shop details and bank account in
   Contact Us > Edit Details.

The prices are in rupees. They are also saved in `settings/prices`, and
`firestore.rules` uses that list to check the total of every order. The list is
made when an admin logs in for the first time, so do that before the first order.

Every order has a delivery charge of Rs 150. It is in
`lib/models/order_totals.dart` and in `firestore.rules`. If you change it, change
both files and publish the rules again.

The admin adds and deletes coupons in the app (Coupons). Customers see them in
Top Deals, and every customer can use a coupon only once. A coupon that is
deleted and added again counts as a new one.

For a bank transfer the customer adds a screenshot. The admin opens the order
(filter: Payment to check), looks at it and approves or rejects the payment.
The card page checks the card number, but it takes no money: real card payments
need a payment company. Only the bank name and the last 4 digits are saved.

Customers can send feedback once for every order, and general feedback any time.

Run the tests with `flutter test`.

## Order emails (free, emailjs.com)
1. Make an account on emailjs.com. In **Email Services**, connect your Gmail.
2. In **Email Templates**, make a template. **To Email** is `{{to_email}}`.
   Put your own email in **Bcc** to get a copy of every email.
   In the text you can use `{{customer_name}}`, `{{message}}`, `{{order_id}}`,
   `{{items}}`, `{{total}}`, `{{payment}}` and `{{address}}`.
3. In **Account > Security**, allow API requests from non-browser apps.
4. Put the Service ID, Template ID and Public Key in `lib/shop_info.dart`.
