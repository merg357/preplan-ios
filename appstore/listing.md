# Pre-Incident Planner — App Store Connect listing pack (PREPARED, not submitted)

Copy mirrors the live Google Play listing for the same app (source:
`/home/hatch/workspace/google-play-apps/pre-incident-planner/release/listing/listing-text.md`),
with store wording adapted for the App Store. Pricing parity verified
2026-12-13 from the shipped core + BUILD-RECORD.md (v1.0.1 section):
FREE (up to 3 complete plans, full editor, full plan view incl. Quick
Initial Reference and fire-flow math, the worked example, JSON
backup/restore — safety data is never paywalled) + $0.99 `pro_unlock`
IAP (unlimited plans, PDF export, duplicate-a-plan), one-time, no
subscription.

## Identity
- **Name:** `Pre-Incident Planner` (20 — exact Play title parity)
- **Subtitle:** `Preplans, fire flow, hydrants` (29)
- **Bundle ID:** com.mergifystudios.preplan
- **SKU:** preplan-ios
- **Categories:** Utilities (primary) — Play: Tools (alt: Productivity)
- **Price:** Free app + one $0.99 non-consumable IAP `pro_unlock` (StoreKit product `preplan_pro_unlock`, submitted with the version; paywall screenshot in the review pack). No subscriptions.
- **Age rating:** expected 4+ (questionnaire at submission; no objectionable content).

## Promotional text (170 chars)
Know the building before you roll up. Build real fire-service preplans on your phone — fire flow, hydrants, shutoffs, hazmat — fully offline, no account, no cloud.

## Description
Know the building before you roll up.

Pre-Incident Planner builds real pre-incident plans (preplans) right on your phone — the homework a fire department does on a building before it ever catches fire. No account, no cloud, no subscription. It works completely offline, and every plan stays on your phone.

BUILD THE PLAN FROM THE WALK-THROUGH
• Business information: name, address, phones, occupancy type and hazard group, key holder and their number
• Building construction: type, roof, dimensions, floors, sprinkler protection, main fire load, roof access
• Access points, Knox Box location, staging area
• Utility shutoffs — electrical, gas and water, with locations plain enough to act on in the dark
• Hazardous materials, one row per material: quantity, location, ERG Guide #, water reactivity, UN/DOT number
• Hydrants: label, location, and flow in GPM

THE MATH, DONE FOR YOU
Enter the building's length, width, floors and construction factor, and the app works out the required fire flow with the NFA formula (C = 18 × F × A ÷ 100) plus the 25 / 50 / 75 / 100% involvement table — the same worked math as the standard preplan document. Every plan opens with a Quick Initial Reference: construction, sprinkler, Knox Box, key holder, required fire flow, strongest hydrant, staging, and the top hazard — the thirty-second brief for the officer in the front seat.

FREE vs PRO — HONESTLY
Free, forever: up to 3 complete plans with the full editor (every section, every hazmat and hydrant row), the full plan view with Quick Initial Reference, the automatic fire-flow calculation, a complete worked example plan, and JSON backup/restore of everything. Your safety data is never held hostage — backup and restore are free, always.

Pro — $0.99, once, no subscription: unlimited plans, PDF export of any plan in the standard preplan document layout (with your department's name at the top, ready for the binder or your records system), and duplicate-a-plan as the template for the next occupancy.

BUILT FOR THE FIRE SERVICE
Engine crews are led by a lieutenant; the captain serves as the safety officer. Pre-Incident Planner supports your department's preplan program (NFPA 1620 is the standard behind it). It does not replace your SOPs or the walk-through itself — verify shutoffs, Knox Boxes and hydrants in person, and keep plans current.

PRIVATE BY DESIGN
Your plans live only on this phone. The app has no network access, shows no ads, and has no account, analytics or tracking of any kind.

## Keywords (100 chars)
preplan,fire flow,hydrant,NFPA 1620,pre-incident plan,fire department,fire service,preplanning

## URLs
- **Privacy Policy URL:** https://mergifystudios.com/preplan/privacy.html
- **Support URL:** https://mergifystudios.com/ (fleet site; app page where published)

## App Privacy label
Data Not Collected — the app is fully on-device (localStorage only),
no accounts, no analytics, no tracking, no network access of any kind;
the plans a user types (building details, shutoff and hazmat locations)
never leave the device through the app — they move only in files the
user themselves exports (PDF / JSON backup via the share sheet).
Declare "Data Not Collected" at submission. This mirrors the Play
data-safety record for the same app ("Data collected: None").

## App Review Information
- **Sign-in required:** No.
- **Notes:** see the app's BUILD-RECORD-IOS.md for the bridge surface and
  the iOS cuts applied to the core (promo-code entry removed on iOS per
  the fleet ruling; backup/restore is never paywalled; Pro is the $0.99
  non-consumable `preplan_pro_unlock`). The app is a documentation tool:
  it does not replace department SOPs or the in-person walk-through.
