import { drizzle } from "drizzle-orm/bun-sqlite";
import { Database } from "bun:sqlite";
import * as schema from "./schema";

const sqlite = new Database("./src/db/assets/dev.db");
export const db = drizzle(sqlite, { schema });

console.log("🗄️ SQLite Database initialized systematically 🦊");