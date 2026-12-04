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

The Node.js API is in `backend/`. It currently provides database health and
authentication endpoints; restaurant, menu, cart, order, and owner-management
data endpoints have not yet been integrated.

1. Copy `backend/.env.example` to `backend/.env` and set the TiDB Cloud
   connection values. The inspected application schema is `yo_deliver`; do not
   use the TiDB system schema `sys` for application data.
2. Set `JWT_ACCESS_SECRET` to a randomly generated secret with at least 32
   bytes. Keep `.env` local; it is ignored by Git.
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
use the API, with tokens stored in secure storage. Customer registration is
temporarily unavailable: the existing OTP screen is local-only, and no SMS
verification provider is configured, so the API refuses to create unverified
accounts. Configure and integrate server-side phone verification before
enabling registration.
