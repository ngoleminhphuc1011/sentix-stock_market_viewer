import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import express from 'express';
import cors from 'cors';
import { cacheManager } from './src/services/cacheManager.js';
import { COMPANY_BRAND_META } from './src/services/marketScraper.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const webBuildPath = path.join(__dirname, '../build/web');

const app = express();
const PORT = process.env.PORT || 8000;

// Enable CORS so Flutter (Web / Android / iOS / Desktop) can communicate with this API
app.use(cors());
app.use(express.json());

// 1. Health-check root route
app.get('/', (req, res) => {
  res.json({
    status: 'online',
    service: 'SENTIX Market & Sentiment API',
    trackedStocks: cacheManager.getStocks().length,
    lastUpdated: cacheManager.lastUpdated?.toISOString() || null,
    timestamp: new Date().toISOString(),
  });
});

// 2. Live stocks endpoint (returns array of real-time market numbers & sentiment)
app.get('/api/v1/stocks', async (req, res) => {
  if (req.query.refresh === 'true') {
    await cacheManager.refreshAll(false);
  }
  const stocks = cacheManager.getStocks();
  res.json(stocks);
});

// 3. Single stock detail endpoint
app.get('/api/v1/stocks/:ticker', (req, res) => {
  const stock = cacheManager.getStock(req.params.ticker);
  if (!stock) {
    return res.status(404).json({ error: 'Stock ticker not found' });
  }
  res.json(stock);
});

// In-memory cache for company logo image buffers
const logoCache = new Map();

async function fetchLogoBuffer(ticker) {
  if (logoCache.has(ticker)) {
    return logoCache.get(ticker);
  }

  const stock = cacheManager.getStock(ticker);
  const domain = stock?.domain || COMPANY_BRAND_META[ticker]?.domain;
  const logoDevToken = process.env.LOGO_DEV_TOKEN;

  // Build candidate logo URLs in priority order:
  const candidateUrls = [];

  // 1. logo.dev if token is configured
  if (logoDevToken && domain) {
    candidateUrls.push(
      `https://img.logo.dev/${domain}?token=${logoDevToken}&size=128&format=png`
    );
  }

  // 2. Verified authentic corporate stock logo CDN
  candidateUrls.push(
    `https://financialmodelingprep.com/image-stock/${ticker}.png`
  );
  if (ticker === 'BRK-B') {
    candidateUrls.push(
      'https://financialmodelingprep.com/image-stock/BRK.B.png'
    );
  }

  // 3. Fallback to high-res domain favicon
  if (domain) {
    candidateUrls.push(
      `https://t2.gstatic.com/faviconV2?client=SOCIAL&type=FAVICON&fallback_opts=TYPE,SIZE,URL&url=https://${domain}&size=128`
    );
  }

  for (const targetUrl of candidateUrls) {
    try {
      const response = await fetch(targetUrl);
      if (response.ok) {
        const contentType = response.headers.get('content-type') || 'image/png';
        const arrayBuffer = await response.arrayBuffer();
        const buffer = Buffer.from(arrayBuffer);
        const entry = { buffer, contentType };
        logoCache.set(ticker, entry);
        return entry;
      }
    } catch (_) {
      // Continue to next candidate
    }
  }

  return null;
}

// Pre-warm all 25 logos in background so first-time rendering is instant (<1ms)
function prewarmLogos() {
  const tickers = Object.keys(COMPANY_BRAND_META);
  Promise.all(tickers.map((t) => fetchLogoBuffer(t))).catch(() => {});
}
prewarmLogos();

// 4. Dedicated CORS-compliant logo proxy endpoint with logo.dev support
app.get('/api/v1/stocks/:ticker/logo', async (req, res) => {
  const ticker = req.params.ticker.toUpperCase();
  const logo = await fetchLogoBuffer(ticker);
  if (logo) {
    res.set('Content-Type', logo.contentType);
    res.set('Cache-Control', 'public, max-age=86400');
    return res.send(logo.buffer);
  }
  res.status(404).send('No logo found');
});

// Serve production Flutter Web build if present (Unified full-stack deployment)
if (fs.existsSync(webBuildPath)) {
  app.use(express.static(webBuildPath));
  app.get('*', (req, res, next) => {
    if (req.path.startsWith('/api/')) return next();
    res.sendFile(path.join(webBuildPath, 'index.html'));
  });
}

// Open server port immediately so Flutter client connects without delay
app.listen(PORT, '0.0.0.0', () => {
  console.log(`\n=================================================`);
  console.log(`  SENTIX Live Backend API is online!`);
  console.log(`  Port: ${PORT}`);
  console.log(`  Local URL: http://localhost:${PORT}`);
  console.log(`  Stocks API: http://localhost:${PORT}/api/v1/stocks`);
  console.log(`=================================================\n`);
});

// Warm up and refresh live market data in background
cacheManager.start();
