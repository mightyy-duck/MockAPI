import { Elysia, t } from "elysia";
import { rateLimit } from 'elysia-rate-limit' // Corrected import
import { SignJWT, jwtVerify } from 'jose';
import { eq, desc } from "drizzle-orm";
import { parse } from 'cookie';

import { auth } from "../../auth";
import { authMiddleware } from "../../middleware/protect"; // 🛡️ Import our shield
import { db } from "../../db"; // Assuming your drizzle instance is here
import * as schema from "../../db/schema";

const authSecret = process.env.BETTER_AUTH_SECRET;

export const authController = new Elysia({ prefix: '/auth' })
    /**
     * Professional Signup Endpoint
     */
    .use(authMiddleware) // 🦊 Attach the auth logic to this controller
    .use(rateLimit({
        duration: 60000, // 30 seconds window
        max: 5,          // Max 5 attempts
        // Pass the Response object directly, not as a function
        errorResponse: new Response(
            JSON.stringify({
                success: false,
                message: "Too many login attempts. The fox needs a break! 🦊💤"
            }),
            {
                status: 429,
                headers: {
                    'Content-Type': 'application/json'
                }
            }
        )
    }))
    .post("/signup", async ({ body, set }) => {
        try {
            const res = await auth.api.signUpEmail({
                body: {
                    email: body.email,
                    password: body.password,
                    name: body.name,
                }
            });

            return {
                success: true,
                message: "Welcome to the den! 🦊",
                data: res.user
            };
        } catch (error: any) {
            set.status = 400;
            return {
                success: false,
                message: error.message || "Registration failed 🟠"
            };
        }
    }, {
        body: t.Object({
            name: t.String(),
            email: t.String({ format: 'email' }),
            password: t.String({ minLength: 8 })
        })
    })
    .post("/login", async ({ status, body, request, set }) => {
        try {
            // 1. Check if session exists using Direct DB Query (Avoiding JWKS error)
            const cookieHeader = request.headers.get("cookie") || "";
            const cookies = parse(cookieHeader); // ใช้ bun add cookie หรือ split เอาเอง
            const sessionToken = cookies["better-auth.session_token"];

            if (sessionToken) {
                const existingSession = await db.select()
                    .from(schema.session)
                    .innerJoin(schema.user, eq(schema.session.userId, schema.user.id))
                    .where(eq(schema.session.token, sessionToken))
                    .limit(1);

                if (existingSession.length > 0) {
                    set.status = 400;
                    return {
                        success: false,
                        message: `Already logged in as ${existingSession[0].user.email} 🦊`
                    };
                }
            }

            // 2. Perform the sign-in (Better Auth)
            const res = await auth.api.signInEmail({
                body: { email: body.email, password: body.password },
                asResponse: true
            });

            if (!res.ok) {
                const errorData = await res.json();
                set.status = res.status;
                return {
                    success: false,
                    message: "Invalid email or password. 🦊🚫",
                    error: errorData
                };
            }

            // 3. Bridge the cookie
            const setCookie = res.headers.get("set-cookie");
            if (setCookie) set.headers["set-cookie"] = setCookie;

            const authData = await res.json();

            // ดึง Session ล่าสุดมาปั้น JWT
            const userSessions = await db.select()
                .from(schema.session)
                .where(eq(schema.session.userId, authData.user.id))
                .orderBy(desc(schema.session.createdAt))
                .limit(1);

            const currentSession = userSessions[0];

            if (!authSecret) {
                // แจ้งเตือนชัดเจนตอน Start Server หรือตอน Error
                throw new Error("❌ BETTER_AUTH_SECRET is not defined in environment variables!");
            }

            const secret = new TextEncoder().encode(authSecret);

            const accessToken = await new SignJWT({
                sub: authData.user.id,
                sessionId: currentSession.id,
                email: authData.user.email
            })
                .setProtectedHeader({ alg: 'HS256' })
                .setIssuedAt()
                .setExpirationTime('10m') // 🟠 Access Token 10 นาที
                .sign(secret);

            return {
                success: true,
                message: "Login successful! 🦊✨",
                data: {
                    user: authData.user,
                    accessToken,
                    refreshToken: currentSession?.token
                }
            };

        } catch (error: any) {
            console.error("🔥 Login Crash:", error.message);
            set.status = 500; // เปลี่ยนเป็น 500 เพื่อให้รู้ว่าโค้ดพัง ไม่ใช่รหัสผิด
            return {
                success: false,
                message: "Server Error during login process",
                error: error.message
            };
        }
    }, {
        body: t.Object({
            email: t.String(),
            password: t.String()
        })
    })
    .post("/logout", async ({ request, set }) => {
        try {
            const cookieHeader = request.headers.get("cookie") || "";
            const cookies = parse(cookieHeader);
            const rawToken = cookies["better-auth.session_token"];

            if (!rawToken) {
                set.status = 400;
                return { success: false, message: "already logged out" };
            }

            // 🟠 หัวใจสำคัญ: Better Auth เก็บแค่ prefix ก่อนจุดไว้ใน DB column 'token'
            const sessionToken = rawToken.split('.')[0];

            const existingSession = await db.select()
                .from(schema.session)
                .where(eq(schema.session.token, sessionToken)) // คราวนี้จะ Match กันแล้ว!
                .limit(1);

            if (existingSession.length === 0) {
                set.status = 400;
                return { success: false, message: "already logged out: No match in DB" };
            }

            // 2. Perform Sign Out
            const res = await auth.api.signOut({
                headers: request.headers,
                asResponse: true
            });

            const setCookie = res.headers.get("set-cookie");
            if (setCookie) set.headers["set-cookie"] = setCookie;

            return {
                success: true,
                message: "Logged out successfully. 🦊👋"
            };

        } catch (error: any) {
            set.status = 500;
            return { success: false, message: error.message };
        }
    })
    .get("/status", async ({ request, set }) => {
        try {
            const authHeader = request.headers.get("Authorization");

            // 1. ถ้ามี Bearer Token (กุญแจ 10 นาทีของเรา)
            if (authHeader?.startsWith("Bearer ")) {
                const token = authHeader.split(" ")[1];
                const secret = new TextEncoder().encode(process.env.BETTER_AUTH_SECRET);

                try {
                    const { payload } = await jwtVerify(token, secret);
                    // ✅ ถ้าผ่าน แสดงว่า JWT ยังไม่หมดอายุ (ยังไม่เกิน 10 นาที)
                    return {
                        success: true,
                        method: "JWT",
                        email: payload.email,
                        expiresAt: new Date(Number(payload.exp) * 1000).toISOString()
                    };
                } catch (e) {
                    // ❌ JWT หมดอายุ หรือ Signature ผิด
                    set.status = 401;
                    return { success: false, message: "Access Token Expired" };
                }
            }

            // 2. ถ้าไม่มี Bearer ให้ลองเช็ค Session จาก Cookie (เผื่อเป็น Refresh Flow)
            const session = await auth.api.getSession({ headers: request.headers });
            if (session) {
                return {
                    success: true,
                    method: "Session",
                    user: session.user,
                    expiresAt: session.session.expiresAt
                };
            }

            set.status = 401;
            return { success: false, message: "Unauthorized" };

        } catch (error) {
            set.status = 500;
            return { success: false, message: "Internal Server Error" };
        }
    })
    .post("/refresh", async ({ request, set }) => {
        const cookieHeader = request.headers.get("cookie") || "";
        const cookies = parse(cookieHeader);
        const rawToken = cookies["better-auth.session_token"];

        if (!rawToken) {
            set.status = 401;
            return { success: false, message: "No session cookie found" };
        }

        // 🟠 สำคัญมาก: ต้องตัดจุดออกก่อนไปเทียบใน DB
        const sessionToken = rawToken.split('.')[0];

        const sessionData = await db.select()
            .from(schema.session)
            .innerJoin(schema.user, eq(schema.session.userId, schema.user.id))
            .where(eq(schema.session.token, sessionToken))
            .limit(1);

        if (sessionData.length === 0) {
            set.status = 401;
            return { success: false, message: "Session expired in Database" };
        }

        const record = sessionData[0];

        // 🟠 ตรวจสอบเวลาหมดอายุใน DB
        if (new Date() > new Date(record.session.expiresAt)) {
            set.status = 401;
            return { success: false, message: "Session truly expired" };
        }

        // 🟠 ออก Access Token (JWT) ใบใหม่
        const secret = new TextEncoder().encode(process.env.BETTER_AUTH_SECRET);
        const accessToken = await new SignJWT({
            sub: record.user.id,
            sessionId: record.session.id,
            email: record.user.email
        })
            .setProtectedHeader({ alg: 'HS256' })
            .setIssuedAt()
            .setExpirationTime('10m') // ต่ออายุไปอีก 10 นาที
            .sign(secret);

        return {
            success: true,
            accessToken: accessToken // 🔑 ต้องส่งชื่อนี้กลับไปให้ตรงกับที่ Script รอรับ
        };
    })