# 🦊 Fox Auth Engine: Systematic Elysia & Better-Auth 🟠

A production-ready, high-performance authentication boilerplate built with **Bun** and **ElysiaJS**. This project implements a sophisticated **Dual-Token Architecture**, balancing the persistence of stateful sessions with the speed of stateless JWTs.

---

## 🌟 Key Features

* **Dual-Token Architecture**: Orchestrates a seamless flow between **Stateful Session Tokens** (via Better Auth) and **Stateless JWT Access Tokens** (via Jose).
* **Auto-Healing CLI Tools**: Intelligent Bash scripts (`_status.sh`) that detect expired Access Tokens and trigger an automatic `_refresh.sh` cycle with built-in **Circuit Breaker** logic to prevent infinite loops.
* **Stateless API Protection**: High-speed `authMiddleware` that validates JWT Bearer tokens without redundant database hits, ensuring enterprise-level performance.
* **Systematic Security**: Implementation of Rate Limiting, CORS, and robust Environment Variable validation to ensure a "Fail-Fast" security posture.

---

## 🛠️ Tech Stack

* **Runtime**: [Bun](https://bun.sh/) (The fastest JavaScript runtime)
* **Framework**: [ElysiaJS](https://elysiajs.com/)
* **Authentication**: [Better Auth](https://better-auth.com/) & [Jose](https://github.com/panva/jose)
* **Database/ORM**: Drizzle ORM (PostgreSQL/SQLite)
* **Tooling**: Automated Bash Scripting for End-to-End Testing

---

## 📂 Project Architecture

* `src/auth.ts`: Centralized Better Auth configuration and database synchronization.
* `src/middleware/protect.ts`: The security shield; a macro-based middleware for JWT verification.
* `scripts/`: An automated toolkit for session management:
* `_login.sh`: Primary authentication and token acquisition.
* `_status.sh`: Real-time session health monitoring with **Auto-Refresh** capability.
* `_refresh.sh`: Cryptographic renewal of Access Tokens using persistent sessions.
* `_payload.sh`: Secure data fetching using JWT Bearer authentication.



---

## 🚀 Getting Started

### 1. Installation

```bash
bun install

```

### 2. Environment Setup

Create a `.env` file in the root directory:

```env
BETTER_AUTH_SECRET="your_secure_secret_here"
DATABASE_URL="your_database_url"

```

### 3. Development

Start the fox engine:

```bash
bun run dev

```

The server will be live at `http://localhost:4100`.

---

## 🧪 Systematic Testing Workflow

To experience the full automation flow, execute the following in your terminal:

1. **Authorize**: `sh ./scripts/_login.sh` to obtain your tokens.
2. **Monitor**: `sh ./scripts/_status.sh` to view remaining TTL.
3. **Fetch**: `sh ./scripts/_payload.sh` to access protected resources.
4. **Auto-Recovery**: If the Access Token expires, simply run `_status.sh` again and watch the system heal itself.

---

## 🛡️ Security Posture

* **Stateless Validation**: API routes utilize JWT verification for minimal latency.
* **Explicit Secrets**: Fallback keys are disabled in production; the system enforces strict environment variable compliance.
* **Rate Limiting**: Integrated protection against brute-force and credential stuffing.

---

### 🎨 Artist's Note

> "True engineering is the art of organizing complexity into elegant, predictable systems." 🦊🟠
> This repository is a milestone in a journey toward mastering the modern full-stack ecosystem.

---

**Would you like me to add a "Troubleshooting" section specifically for the `401 Unauthorized` and `500 Decrypt` errors we solved today?** 🟠✨