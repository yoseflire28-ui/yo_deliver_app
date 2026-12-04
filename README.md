# yo_deliver_app

A new Flutter project.

## Application Architecture

The app entry point is `lib/main.dart`; application configuration, routes, and
theme live under `lib/app/`. Feature UI and widgets are
organized under `lib/features/`, with shared UI components under `lib/shared/`.

Run the app with:

```powershell
flutter run
```

## Support Content Configuration

Support contact details and company information are supplied at build time with
Dart defines. Available values are `YO_SUPPORT_PHONE`, `YO_SUPPORT_EMAIL`,
`YO_SUPPORT_WHATSAPP`, `YO_COMPANY_NAME`, `YO_DEVELOPER_NAME`,
`YO_COMPANY_WEBSITE`, `YO_APP_VERSION`, and `YO_LEGAL_UPDATED_AT`.

Terms and privacy sections can be supplied as JSON arrays using
`YO_TERMS_JSON` and `YO_PRIVACY_JSON`. Each entry must contain string
`heading` and `body` fields. When no legal content is supplied, the app clearly
marks the document content as unconfigured rather than presenting placeholder
text as published policy.

Contact requests and complaints are stored on the device until a support
backend is connected. They are not represented as delivered to the support
team.

## Global State Configuration

The maintenance view can be enabled with `YO_MAINTENANCE_MODE=true`; an
optional `YO_MAINTENANCE_RETURN_TIME` value is displayed as provided.

Delivery-area enforcement is disabled unless all three valid values are
configured: `YO_SERVICE_AREA_LATITUDE`, `YO_SERVICE_AREA_LONGITUDE`, and
`YO_SERVICE_AREA_RADIUS_KM`. The radius is measured in kilometers. Without a
valid configured boundary, location checks do not block delivery.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Backend API (initial integration)

The Node.js API is in `backend/`. It currently provides database health,
authentication, authenticated user-profile read/update, owner profile/restaurant
reads, public restaurant/catalog reads, and owner dashboard/order workflows.
Address management, customer cart/orders, and owner menu, restaurant-management,
tables, promotions, and staff endpoints are still pending.

Implemented profile endpoints include `GET /api/users/me`,
`GET /api/users/:id` (self or admin only), `PUT /api/users/me`, and
`PATCH /api/users/me/password`. Password changes verify the current password,
store a bcrypt hash, and revoke other active sessions. Authentication accepts
Ethiopian subscriber numbers with or without the country prefix and normalizes
them to `+251` before lookup. Owner endpoints include
`POST /api/owner/auth/login`, `GET /api/owner/profile`,
`GET /api/owner/restaurant`, `GET /api/owner/dashboard`, `GET /api/owner/orders`,
`GET /api/owner/orders/:id`, and `PATCH /api/owner/orders/:id/status`. Owner
order queries are scoped to a restaurant assigned to the authenticated account;
status changes and history records are committed together. Dashboard and order
screens load from the API and show empty/error states instead of demo orders.
The current TiDB schema has no restaurant or owner assignments, so production
order-management success paths cannot yet be exercised. Public catalog endpoints
include `GET /api/restaurants`,
`GET /api/restaurants/:id`, `GET /api/restaurants/:id/categories`, and
`GET /api/restaurants/:id/food-items`. Restaurant discovery currently includes
approved, non-suspended Hossana entries based on the existing `address_text`
column; the inspected schema has no restaurant-to-service-area relation.

1. From the repository root, copy `backend/.env.example` to `backend/.env`
   with `Copy-Item backend\\.env.example backend\\.env`, then enter your
   existing TiDB Cloud credentials in that local file. Set `DB_NAME=yo_deliver`;
   the backend refuses to connect to another schema.
2. Set `JWT_SECRET` in `backend/.env` to a locally generated secret with at
   least 32 bytes. Do not paste it into chat or commit `.env`; Git ignores it.
3. From `backend/`, run `npm ci`, `npm run db:check`, then `npm start`.
4. Verify the API with `Invoke-RestMethod http://localhost:3000/api/health`.
   The health response reports API/database availability and contains no
   connection credentials.

Run Flutter against the local API with `flutter run`. Android emulators need
the host-loopback URL:

```powershell
flutter run --dart-define=YO_API_BASE_URL=http://10.0.2.2:3000/api
```

Use an HTTPS API URL for deployed builds. Customer and restaurant-owner login
use the API, with tokens stored in secure storage. Customer registration is temporarily unavailable: no SMS verification
provider is configured, so the API refuses to create unverified accounts.
Forgot-password and phone-change OTP workflows are disabled until an SMS
provider is configured; the app does not simulate verification success.
Waiter, rider, and administrator screens and management APIs are not
implemented. Telebirr payment attempts are blocked and no success is reported.
Customer order placement and account deletion are also blocked until their
backend workflows exist. Configure the relevant providers and workflows before
enabling these features.
