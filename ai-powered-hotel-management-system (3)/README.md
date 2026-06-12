# AI-Powered Hotel Management System 🏨✨

A complete premium, fully integrated full-stack hotel stay and concierge reservation engine. Designed with a seamless high-contrast modern interface, rich smooth transition physics (powered by `motion`), and equipped with an resilient multi-model Gemini AI concierge assistant to offer automated checkout queries, dining reservations, transit setup, and custom suite matchmaking.

---

## 🌟 Key Application Architectural Layers

- **Executive Guest Concierge Bot**: Responsive multi-prompt assistant integrating the advanced `@google/genai` model set (`gemini-3.5-flash` with dynamic failure fallback channels).
- **Interactive Suite Suitability Predictor**: Intelligently recommends optimal accommodations (e.g., _Royale Ocean Penthouse_, _Deluxe King Suite_, _Twin Sanctuary_) based on custom-entered traveler preferences.
- **Client App Interface (SPA)**: Custom React 19 view layers styled beautifully with high-density spacing guidelines and a cohesive, modern editorial theme using custom Inter and monospace accent pairings.
- **Express Backend Proxy Engine**: Fully manages secure token configurations and proxies model generation pipelines through dedicated server channels, keeping confidential environment variables hidden from client browsers.

---

## 🛠️ The Technology Stack

- **Client Single-Page App**: React 19, TypeScript, Lucide Icons
- **Animation Kinetics**: `motion` for physics-based layout transformations and fade entrances
- **Styling Architecture**: Tailwind CSS
- **Backend Infrastructure Server**: Node.js, Express, TSX
- **Asset Bundle Compiler**: Vite
- **Server Bundle Bundler**: Esbuild (outputs clean, self-contained, high-performance CommonJS `dist/server.cjs`)

---

## 💿 Getting Started Locally

### 1. Prerequisites
Ensure you have **Node.js LTS (v18 or above)** installed on your operating configuration.

### 2. Setting Up Environment Secrets
Create a `.env` file in the root directory and define your Google Gemini key:
```env
# Server secret keys (Keep these safe, do not push to public GitHub repos)
GEMINI_API_KEY=your_gemini_api_key_here
```

### 3. Install Dependencies
Run npm install to retrieve required packages:
```bash
npm install
```

### 4. Running in Development Environment
Boot the custom backend and Vite asset middleware runner using:
```bash
npm run dev
```
The server will bind on the standard entry point at **`http://localhost:3000`** with real-time API endpoints active.

---

## 📦 Production Bundling & Build Verification

To compile the entire distribution bundle for production platforms (like Cloud Run, Railway, Render, etc.):

```bash
# Bundles client assets via Vite and compiles server TypeScript using Esbuild
npm run build
```

This compiles your final distribution files into the `dist/` directory, resulting in:
- A server bundle in `/dist/server.cjs`
- A standard client build in `/dist/index.html` and assets subdirectory.

To run the production-ready server bundle directly:
```bash
npm run start
```

---

## 🚀 How to Send This Project to GitHub

Follow these simple Terminal instructions to initialize, commit, and securely send your local repository code to GitHub:

### Step A: Initialize the Local Git Repository
If Git is not already running or configured inside your project folder, initialize a pristine workspace:
```bash
git init
```

### Step B: Stage and Commit the File Tree
Create a checkpoint commit with all non-ignored project code layouts:
```bash
# Stages all files (excluding files inside .gitignore like node_modules, dist, etc.)
git add .

# Creates the first version commit
git commit -m "feat: initial commit of AI-Powered Hotel Management System"
```

### Step C: Attach the Remote GitHub Origin
Create a **New Repository** on your GitHub account (do not initialize with a pre-configured README, license, or gitignore file to avoid structural conflicts). Copy your repository's URL, and run:
```bash
# Rename default branch representation to main
git branch -M main

# Link your local folder to GitHub
git remote add origin https://github.com/your-username/your-repository-name.git
```

### Step D: Push Your Codes Complete
Securely push your commits up to GitHub:
```bash
git push -u origin main
```
Your project repository, complete with this fully detailed custom documentation index, will now be active on GitHub!
