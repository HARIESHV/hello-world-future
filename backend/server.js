import express from 'express';
import cors from 'cors';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const app = express();
const PORT = Number(process.env.PORT) || 5001;

app.use(cors());
app.use(express.json());

// Optional MongoDB connection — enabled only when MONGODB_URI is provided.
if (process.env.MONGODB_URI) {
  try {
    const { MongoClient } = await import('mongodb');
    const client = new MongoClient(process.env.MONGODB_URI);
    await client.connect();
    app.locals.mongo = client;
    console.log('[api] MongoDB connected');
  } catch (error) {
    console.warn('[api] MongoDB unavailable, continuing without it:', error.message);
  }
}

// The single API endpoint required by the application.
app.get('/api/hello', (_req, res) => {
  res.json({ message: 'Hello World!' });
});

// Serve the production web build when available so `npm start` runs the whole app.
const webDist = path.resolve(__dirname, '..', 'web', 'dist');
app.use(express.static(webDist));
app.get('*', (req, res, next) => {
  if (req.path.startsWith('/api/')) return next();
  res.sendFile(path.join(webDist, 'index.html'), (err) => {
    if (err) res.status(404).send('Build the web app first: npm run build');
  });
});

app.listen(PORT, () => {
  console.log(`[api] Hello World API listening on http://localhost:${PORT}`);
  console.log(`[api] GET http://localhost:${PORT}/api/hello`);
});

process.on('SIGINT', async () => {
  await app.locals.mongo?.close?.();
  process.exit(0);
});
