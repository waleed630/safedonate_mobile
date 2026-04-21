SafeDonate Flutter client (static demo)
======================================

Prerequisites: Flutter SDK 3.2+ on PATH.

1) From this folder run:
   flutter pub get

2) If platform folders are missing (first checkout), run:
   flutter create . --project-name safedonate_mobile

3) Run:
   flutter run

   This build has no backend. Campaigns, donations, and users come from in-memory
   data aligned with the web mock files:
   - Frontend/src/data/campaigns.ts
   - Frontend/src/data/mockData.ts

4) Demo login (password for all seeded accounts: "password"):
   - john@example.com (donor)
   - fundraiser@example.com (fundraiser)
   - admin@example.com (admin)

5) Donations are simulated on-device only (no Stripe).

6) Firebase messaging is OFF by default. After flutterfire configure:
   flutter run --dart-define=ENABLE_FCM=true
