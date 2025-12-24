import { Elysia } from "elysia";
import { rateLimit } from 'elysia-rate-limit' // Corrected import
import { MockService } from "./mock.service";
import { authMiddleware } from "../../middleware/protect"; // 🛡️ Import our shield

export const mockController = new Elysia({ prefix: '/api' })
    .use(authMiddleware) // 🦊 Attach the auth logic to this controller
      .use(rateLimit({
        duration: 60000, // 60 seconds window
        max: 30,          // Max 30 attempts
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
    .get("/data", async () => {
        const latency = await MockService.simulateDelay();
        const data = MockService.generateData();

        return {
            success: true,
            metadata: {
                latency: `${latency}ms`,
                tone: "fox-orange 🦊🟠",
                key_count: 60
            },
            payload: data
        };
    }, {
        isProtected: true // 🛡️ This triggers the check in protect.ts
    });