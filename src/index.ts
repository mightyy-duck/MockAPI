import { Elysia } from "elysia";
import { cors } from '@elysiajs/cors';
import { auth } from "./auth"; // 🟠 Import the Better Auth instance you created
import { authController } from "./modules/auth/auth.controller";
import { mockController } from "./modules/mock/mock.controller";

const app = new Elysia()
  .use(cors({
    origin: true,
    credentials: true, 
    allowedHeaders: ['Content-Type', 'Authorization'],
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS']
  }))
  // 🟠 MOUNT: Better Auth handles internal stuff (session management, etc.)
  .all("/api/auth/*", ({ request }) => auth.handler(request))
  
  // 🦊 YOUR CONTROLLERS: Handle your custom logic and "Already logged in" checks
  .use(authController)
  .use(mockController)
  
  .onStart(({ server }) => {
    console.log(`🦊 Fox Server is howling at ${server?.hostname}:${server?.port}`);
  })
  .listen(4100);

// 🔍 Systematic Route Map
app.routes.forEach(route => {
  console.log(`[${route.method}] http://localhost:4100${route.path}`);
});