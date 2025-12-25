import { defineConfig } from "drizzle-kit";

export default defineConfig({
  // 1. Where your schema lives (Systematic path)
  schema: "./src/db/schema.ts",
  
  // 2. Where the migration files will be generated
  out: "./drizzle",
  
  // 3. Database driver and connection info
  dialect: "sqlite",
  dbCredentials: {
    url: "./src/db/assets/dev.db", // This matches your src/db/index.ts filename
  },
  
  // 4. Force a clean structure
  verbose: true,
  strict: true,
});