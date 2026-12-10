import 'dotenv/config'; // Load environment variables first
import app from './app';
import prisma from './config/prisma';
import validateEnv from './utils/validateEnv'; // Import the validator

// 1. Validate Environment Variables (Fail Fast Strategy)
validateEnv();

const PORT = process.env.PORT || 3000;
const API_BASE_URL = process.env.API_URL || 'http://localhost';

// 2. Start the server
const server = app.listen(PORT, () => {
  console.log(`=================================`);
  console.log(`🚀 Server running on port ${PORT}\n`);
  console.log(`📄 Swagger: ${API_BASE_URL}/api-docs\n`);
  console.log(`⚙️  Environment: ${process.env.NODE_ENV || 'development'}`);
  console.log(`=================================`);
});

// Graceful shutdown: without disconnecting Prisma and closing the listener,
// open handles keep the process alive and Ctrl+C hangs (tsx then force-kills
// after 5s). This makes SIGINT/SIGTERM exit immediately.
function shutdown(signal: string) {
  console.log(`\n${signal} received. Shutting down...`);
  // Force exit if connections do not drain fast enough (e.g. keep-alive sockets)
  const forceExit = setTimeout(() => process.exit(0), 2000);
  forceExit.unref();
  server.close(() => {
    prisma
      .$disconnect()
      .catch(() => undefined)
      .finally(() => {
        clearTimeout(forceExit);
        process.exit(0);
      });
  });
}

process.once('SIGINT', () => shutdown('SIGINT'));
process.once('SIGTERM', () => shutdown('SIGTERM'));
