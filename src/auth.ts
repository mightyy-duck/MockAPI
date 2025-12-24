import { betterAuth } from "better-auth";
import { jwt, bearer } from "better-auth/plugins";
import { drizzleAdapter } from "better-auth/adapters/drizzle";
import { db } from "./db"; // Assuming your drizzle instance is here
import * as schema from "./db/schema";

// src/auth.ts
export const auth = betterAuth({
    baseURL: "http://127.0.0.1:4100",
    database: drizzleAdapter(db, {
        provider: "sqlite",
        schema: schema,
    }),
    advanced: {
        useSecureCookies: false, // 🟠 Disable HTTPS-only
    },
    plugins: [
        bearer(),
        jwt({
            jwt: {
                expirationTime: "10m", // Access Token (JWT) ตายใน 20 นาที
            }
        })
    ],
    session: {
        expiresIn: 60 * 60 * 24 * 7,
        updateAge: 60 * 60 * 24,

        // 3. Performance Optimization: Cookie Cache
        // Stores session data in memory for 5 minutes to avoid 
        // hitting the SQLite database on every single request.
        cookieCache: {
            enabled: false,
            maxAge: 5 * 60
        },
        // 🟠 เพิ่มตรงนี้: บังคับให้มัน "ต้อง" เขียนลง DB ทุกครั้งที่เรียก
        freshAge: 0
    },
    // 🦊 Add this to force cookies to be sent even for local scripts
    cookie: {
        namePrefix: "better-auth",
        attributes: {
            sameSite: "Lax",
            secure: false,
            httpOnly: false // Allows tools like curl to see it easier
        }
    },
    emailAndPassword: { enabled: true },
});