# land-scope (Land scope)

[![Version](https://img.shields.io/badge/version-0.0.1-blue.svg)](https://github.com/your-org/land-scope/releases) [![Build Status](https://img.shields.io/github/actions/workflow/status/your-org/land-scope/ci.yml?branch=master)](#) [![License](https://img.shields.io/badge/license-MIT-green.svg)](#license)

## Project Description

land-scope (Land scope) is an AI-powered, responsive web application that automates the acquisition, analysis, and personalized evaluation of building plots. It aggregates data from multiple public sources—geoportals, land registers, local zoning plans, media availability, and nearby services—to deliver comprehensive insights tailored to each user’s preferences. The MVP focuses exclusively on the Pomeranian Voivodeship, offering a time-saving, simplified plot-analysis experience for first-time or repeat buyers of single-family-home lots.

## Table of Contents

1. [Tech Stack](#tech-stack)  
2. [Getting Started](#getting-started)  
3. [Available Scripts](#available-scripts)  
4. [Project Scope](#project-scope)  
5. [Project Status](#project-status)  
6. [License](#license)  

## Tech Stack

- **Frontend**  
  - Astro 5  
  - React 19  
  - TypeScript 5  
  - Tailwind 4  
  - Shadcn/ui  

- **Backend**  
  - Supabase (PostgreSQL, SDK, built-in authentication)  

- **AI Integration**  
  - Openrouter.ai (multi-model access, cost limits)  

- **CI/CD & Hosting**  
  - GitHub Actions  
  - DigitalOcean (Docker)  

## Getting Started

### Prerequisites

- Node.js 22.14.0  
- npm or yarn  
- A Supabase project (to store user data and analyses)

### Installation

```bash
# Clone the repository
git clone https://github.com/your-org/land-scope.git
cd land-scope

# Install dependencies
npm install
```

### Environment Variables

Create a `.env` file in the project root with the following variables:

```env
SUPABASE_URL=https://your-supabase-url.supabase.co
SUPABASE_ANON_KEY=your-anon-public-key
```

### Running Locally

```bash
npm run dev
```

Your application will be available at `http://localhost:3000`.

## Available Scripts

| Script           | Description                                     |
| ---------------- | ----------------------------------------------- |
| `npm run dev`    | Start the development server (`astro dev`)       |
| `npm run build`  | Build the production site (`astro build`)        |
| `npm run preview`| Preview the production build (`astro preview`)   |
| `npm run astro`  | Run any Astro CLI command                       |
| `npm run lint`   | Run ESLint on all files                         |
| `npm run lint:fix`| Run ESLint and auto-fix issues                 |
| `npm run format` | Format code with Prettier                       |

## Project Scope

**MVP Features**  
- User registration and login (email/password)  
- User preferences (location size, soil type, media access, plot size, surroundings)  
- Plot search by ewidencyjny number, obręb, city (optional address autocomplete)  
- Real-time data fetching (no cache) from:
  - Geoportal (geodetic data)  
  - Land registers  
  - Local zoning plans (MPZP)  
  - Media availability  
  - Nearby services (shops, schools, transport, etc.)  
- AI-driven aggregation and personalized categorical ratings (Excellent/Good/Poor)  
- Multi-stage progress bar for data fetching & analysis  
- Saving & deleting plot analyses (dashboard view)  
- Responsive design; mobile-friendly  

**Limitations**  
- Geographic scope: Pomeranian Voivodeship only  
- No mobile apps, map visualizations, PDF export, or caching  
- No side-by-side plot comparison, notes, tagging, or filtering  
- Fully free; no usage limits in MVP  

## Project Status

- **Version:** 0.0.1 (MVP)  
- **Document version:** 1.0 MVP  
- **Created:** 13 October 2025  
- **Status:** Active development; features and metrics tracking in place  

## License

This project is released under the [MIT License](LICENSE).

---
