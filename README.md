# HelloFit — Instructor App

Flutter app for HelloFit trainers: manage the profile and service areas, accept and deliver bookings, and track earnings and payouts.

**Stack:** Flutter · Dart · Riverpod 3 · go_router · Dio · flutter_secure_storage · Firebase · Google Fonts

## Overview

The trainer-side mobile client for HelloFit. Instructors complete their profile and experience, declare the areas they serve, receive and deliver bookings, and follow their earnings and payouts.

## Features

- OTP sign-in and trainer onboarding with experience and qualifications
- Service-location management defining where the trainer works
- Booking queue with accept, deliver and complete flows
- Earnings and payout visibility
- Push notifications via Firebase Cloud Messaging
- Profile photo capture and upload

## Technical highlights

- Riverpod 3 state management, go_router navigation and a shared Dio API layer
- Tokens stored in flutter_secure_storage rather than plain preferences
- Split out of the original combined customer/instructor codebase into its own app once the two roles diverged
- Runs against the same NestJS REST contract as the customer app, admin panel and website

## Related repositories

- [`hello_fit_backend`](https://github.com/riteshlahabar/hello_fit_backend) — NestJS 12 + Prisma + PostgreSQL API
- [`customer_hello_fit_app`](https://github.com/riteshlahabar/customer_hello_fit_app) — Flutter customer app

---

Built with **Claude Code (Claude Max)** as the primary development workflow — agent-driven feature delivery, specification and documentation-first development, AI code review and automated test generation.

**Ritesh Lahabar** — Flutter & Laravel developer, Amravati, India  
[GitHub](https://github.com/riteshlahabar) · [LinkedIn](https://www.linkedin.com/in/ritesh-lahabar-0a674b170)
