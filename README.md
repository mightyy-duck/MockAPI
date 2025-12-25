This is a great addition! Adding specific database management commands makes the project much more **systematic** and easy for others (like your friends) to get started without confusion. 🦊✨

Here is the updated **Getting Started** and **Database Management** sections for your `README.md`:

---

## 🚀 Getting Started

### 1. Installation

```bash
bun install

```

### 2. Environment Setup

Create a `.env` file in the root directory:

```env
BETTER_AUTH_SECRET="your_256-bits_secure_secret_here"
DATABASE_URL="file:./dev.db" # Example for SQLite

```

### 3. Database Initialization 🗄️

Before running the engine for the first time, or whenever you need a **clean slate**, run the following command. It will remove the existing database, re-generate migrations, and push the schema to a fresh file:

```bash
bun run init-db

```

### 4. Development

Start the fox engine:

```bash
bun run dev

```

The server will be live at `http://localhost:4100`.

---

## 🛠️ Database Management

To inspect your data or manage tables through a GUI (Visual Arts style 🎨), use the Drizzle Studio:

```bash
# Run this in a separate terminal
bun run db

```

---

## 📂 Project Architecture

*(Added the new scripts to the documentation list)*

* `package.json` Scripts:
* `init-db`: **The "Nuke & Rebuild" command.** Deletes `src/db/assets/dev.db`, generates fresh metadata, and syncs the schema. Perfect for a clean start.
* `db`: Launches **Drizzle Studio** for visual database exploration.



---

### 🎨 Artist's Note: "The Power of the Clean Slate"

In the journey of a developer, being able to reset your environment to a known "zero state" is essential. The `init-db` command is your **Eraser** ✏️—it ensures that every time you start, you are working on a fresh canvas, free from the "ghosts" of previous debugging sessions. 🟠✨