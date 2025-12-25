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

                // 1. Check Bearer is existing
                if (!authorization?.startsWith('Bearer ')) {
                    throw new Error("UNAUTHORIZED");
                }

                const token = authorization.split(' ')[1];

                try {
                    // 2. 🛡️ Systematic JWT Verification
                    // Verify the key (stateless), without needing to interact with the database or Better Auth API.
                    if (!authSecret) {
                        // Provide clear notifications when the server starts or when an error occurs.
                        throw new Error("❌ BETTER_AUTH_SECRET is not defined in environment variables!");
                    }

                    const secret = new TextEncoder().encode(authSecret);

                    const { payload } = await jwtVerify(token, secret);

                    // 3. Return User data from JWT
                    // (Secretly stored the email and subscriber information in the payload during JWT signing)
                    return {
                        user: {
                            id: payload.sub,
                            email: payload.email,
                            session: { id: payload.sessionId }
                        }
                    };

                } catch (err: any) {
                    // If JWT expires or the token is fake, it will be transferred here.
                    console.error("🛡️ Auth Protect Error:", err.message);
                    throw new Error("UNAUTHORIZED");
                }
            },
        },
    });