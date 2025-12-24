// MockAPI\src\middleware\protect.ts
import { Elysia } from "elysia";
// import { auth } from "../auth";
import { jwtVerify } from "jose";
const authSecret = process.env.BETTER_AUTH_SECRET;

export const authMiddleware = new Elysia({ name: "auth-middleware" })
    .macro({
        isProtected: {
            // Remove 'error' and just keep 'request' and 'set'
            async resolve({ headers: { authorization } }) {

                // 1. ตรวจสอบเบื้องต้น
                if (!authorization?.startsWith('Bearer ')) {
                    throw new Error("UNAUTHORIZED");
                }

                const token = authorization.split(' ')[1];

                try {
                    // 2. 🛡️ Systematic JWT Verification
                    // เราตรวจสอบกุญแจในมือเราเอง (Stateless) ไม่ต้องวิ่งไปกวน DB หรือ Better Auth API
                    if (!authSecret) {
                        // แจ้งเตือนชัดเจนตอน Start Server หรือตอน Error
                        throw new Error("❌ BETTER_AUTH_SECRET is not defined in environment variables!");
                    }

                    const secret = new TextEncoder().encode(authSecret);

                    const { payload } = await jwtVerify(token, secret);

                    // 3. คืนค่า User ข้อมูลจาก JWT
                    // (ใน Payload เราแอบเก็บ email และ sub ไว้แล้วตอน SignJWT)
                    return {
                        user: {
                            id: payload.sub,
                            email: payload.email,
                            session: { id: payload.sessionId }
                        }
                    };

                } catch (err: any) {
                    // ถ้า JWT หมดอายุ หรือ Token ปลอม จะตกมาที่นี่
                    console.error("🛡️ Auth Protect Error:", err.message);
                    throw new Error("UNAUTHORIZED");
                }

                // if (!authorization?.startsWith('Bearer ')) {
                //     return { user: null, session: null }
                // }

                // const token = authorization.split(' ')[1]

                // // 🛡️ Systematic approach: 
                // // We pass the token as a cookie header to the internal getSession API
                // const session = await auth.api.getSession({
                //     headers: new Headers({
                //         cookie: `better-auth.session_token=${token}`
                //     })
                // })

                // if (!session) {
                //     // We throw an error here to catch it in the Elysia lifecycle
                //     throw new Error("UNAUTHORIZED")
                // }

                // return {
                //     user: session.user,
                //     session: session.session
                // }
            },
        },
    });