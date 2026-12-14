# Monetization Principles

## Model
The current direction is a free core experience with an optional subscription. Pricing, regions, payment providers, and benefits are not decided.

## Free-core requirements
- The foundational curriculum must remain useful without payment.
- Core assessments and essential debugging feedback must not be paywalled.
- Players must be able to complete meaningful projects without buying progression.
- No paid advantage in competitive or learning assessments.
- Clearly disclose optional features and what happens when a subscription ends.

## Possible subscription benefits
Subject to validation and operating-cost analysis:
- Additional cosmetic customization and world decoration.
- Optional advanced project tracks or supplementary practice packs.
- Portfolio presentation enhancements or convenience features.
- Expanded non-essential personalization.

A subscription must not promise employment, guaranteed outcomes, or instant mastery.

## Ethical economy
No loot boxes or randomized paid rewards; no pay-to-win or paid answers; no urgency manipulation or punishment for breaks. Purchases must be transparent, reversible where legally required, and understandable. Apply age-appropriate purchase controls and parental consent where required.

## Payment architecture
Use a payment provider that handles sensitive payment details. Store only references, entitlement status, and minimal transaction metadata. Verify payment events server-side and make entitlement updates idempotent.

Never trust a success redirect or client claim as proof of payment.

## Cost and sustainability
Estimate costs per active learner, especially code execution, storage, bandwidth, moderation, support, and payment fees. Add quotas and abuse controls that preserve a fair free learning experience.

## Decisions before launch
Subscription tiers and benefits; regional pricing, taxes, currencies, and refunds; payment provider and supported methods; parent/guardian purchase journey; cancellation, renewal, chargeback, and deletion behavior; financial, consumer, privacy, and child-safety legal review.
