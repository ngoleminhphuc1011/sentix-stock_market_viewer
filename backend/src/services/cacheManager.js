import { scrapeStockData } from './marketScraper.js';
import { computeStockSentiment } from './sentimentScraper.js';
import { SEED_STOCKS } from './seedStocks.js';

const TRACKED_TICKERS = [
  'AAPL',
  'NVDA',
  'MSFT',
  'GOOGL',
  'AMZN',
  'META',
  'BRK-B',
  'TSLA',
  'AVGO',
  'JPM',
  'TSM',
  'SPCX',
  '2222.SR',
  'SSNLF',
  'MU',
  'AMD',
  'WMT',
  'ASML',
  'INTC',
  'JNJ',
  'TCEHY',
  'ORCL',
  'KO',
  'LLY',
  'SKHY',
];
const CACHE_TTL_MS = 15 * 60 * 1000; // 15 minutes (stable, avoids aggressive continuous scraping)

class CacheManager {
  constructor() {
    this.cachedStocks = Array.isArray(SEED_STOCKS) ? [...SEED_STOCKS] : [];
    this.lastUpdated = new Date();
    this.isRefreshing = false;
  }

  /**
   * Initializes cache and starts background auto-refresh worker
   */
  async start() {
    console.log('[CacheManager] Initializing live stock data cache...');
    await this.refreshAll();

    // Auto-refresh periodically (every 15 minutes) to maintain stable data without churn
    setInterval(() => {
      this.refreshAll().catch((err) => {
        console.error('[CacheManager] Auto-refresh error:', err.message);
      });
    }, CACHE_TTL_MS);
  }

  /**
   * Fetches fresh market & sentiment data for all tracked tickers in parallel
   */
  async refreshAll() {
    if (this.isRefreshing) return;
    this.isRefreshing = true;

    try {
      const results = await Promise.all(
        TRACKED_TICKERS.map(async (ticker) => {
          try {
            const marketData = await scrapeStockData(ticker);
            if (!marketData) return null;

            const sentimentData = await computeStockSentiment(
              ticker,
              marketData.dailyChangePercent,
              marketData.changePercent5D
            );

            return {
              ...marketData,
              ...sentimentData,
            };
          } catch (err) {
            console.error(`[CacheManager] Failed to refresh ${ticker}:`, err.message);
            return null;
          }
        })
      );

      const validStocks = results.filter((s) => s !== null);
      if (validStocks.length > 0) {
        // Arrange alphabetically by company name (A to Z)
        validStocks.sort((a, b) => a.companyName.localeCompare(b.companyName));
        this.cachedStocks = validStocks;
        this.lastUpdated = new Date();
        console.log(
          `[CacheManager] Successfully updated & sorted ${validStocks.length} stocks at ${this.lastUpdated.toLocaleTimeString()}`
        );
      }
    } finally {
      this.isRefreshing = false;
    }
  }

  /**
   * Returns all cached stocks immediately (<1ms).
   * Dynamically checks if the date has rolled over to ensure data changes every day.
   */
  getStocks() {
    if (this.lastUpdated) {
      const now = new Date();
      const isDifferentDay = this.lastUpdated.toDateString() !== now.toDateString();
      const isExpired = now.getTime() - this.lastUpdated.getTime() > CACHE_TTL_MS;
      if ((isDifferentDay || isExpired) && !this.isRefreshing) {
        this.refreshAll().catch((err) => {
          console.error('[CacheManager] Daily/periodic refresh error:', err.message);
        });
      }
    }
    return this.cachedStocks;
  }

  /**
   * Returns a single stock by ticker
   */
  getStock(ticker) {
    const symbol = ticker.toUpperCase();
    return this.cachedStocks.find((s) => s.ticker === symbol) || null;
  }
}

export const cacheManager = new CacheManager();
