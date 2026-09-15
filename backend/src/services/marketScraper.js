import YahooFinance from 'yahoo-finance2';

const yahooFinance = new YahooFinance({ suppressNotices: ['yahooSurvey'] });

export const COMPANY_BRAND_META = {
  AAPL: {
    domain: 'apple.com',
    companyName: 'Apple',
  },
  NVDA: {
    domain: 'nvidia.com',
    companyName: 'NVIDIA',
  },
  MSFT: {
    domain: 'microsoft.com',
    companyName: 'Microsoft',
  },
  GOOGL: {
    domain: 'google.com',
    companyName: 'Alphabet (Google)',
  },
  AMZN: {
    domain: 'amazon.com',
    companyName: 'Amazon',
  },
  META: {
    domain: 'meta.com',
    companyName: 'Meta Platforms',
  },
  'BRK-B': {
    domain: 'berkshirehathaway.com',
    companyName: 'Berkshire Hathaway',
  },
  TSLA: {
    domain: 'tesla.com',
    companyName: 'Tesla',
  },
  AVGO: {
    domain: 'broadcom.com',
    companyName: 'Broadcom',
  },
  JPM: {
    domain: 'jpmorganchase.com',
    companyName: 'JPMorgan Chase',
  },
  TSM: {
    domain: 'tsmc.com',
    companyName: 'TSMC',
  },
  SPCX: {
    domain: 'spacex.com',
    companyName: 'SpaceX',
  },
  '2222.SR': {
    domain: 'aramco.com',
    companyName: 'Saudi Aramco',
  },
  SSNLF: {
    domain: 'samsung.com',
    companyName: 'Samsung Electronics',
  },
  MU: {
    domain: 'micron.com',
    companyName: 'Micron Technology',
  },
  AMD: {
    domain: 'amd.com',
    companyName: 'AMD',
  },
  WMT: {
    domain: 'walmart.com',
    companyName: 'Walmart',
  },
  ASML: {
    domain: 'asml.com',
    companyName: 'ASML',
  },
  INTC: {
    domain: 'intel.com',
    companyName: 'Intel',
  },
  JNJ: {
    domain: 'jnj.com',
    companyName: 'Johnson & Johnson',
  },
  TCEHY: {
    domain: 'tencent.com',
    companyName: 'Tencent',
  },
  ORCL: {
    domain: 'oracle.com',
    companyName: 'Oracle',
  },
  KO: {
    domain: 'coca-cola.com',
    companyName: 'Coca-Cola',
  },
  LLY: {
    domain: 'lilly.com',
    companyName: 'Eli Lilly',
  },
  SKHY: {
    domain: 'skhynix.com',
    companyName: 'SK Hynix',
  },
};

/**
 * Scrapes live quote and 1D / 7D sparkline price points from Yahoo Finance.
 * @param {string} ticker e.g. 'AAPL'
 */
export async function scrapeStockData(ticker) {
  try {
    // 1. Fetch real-time market quote
    const quote = await yahooFinance.quote(ticker);
    if (!quote) return null;

    const brand = COMPANY_BRAND_META[ticker.toUpperCase()] || { domain: '' };
    const companyName = brand.companyName || quote.longName || quote.shortName || ticker;
    const currentPrice = quote.regularMarketPrice || 0;
    const dailyChange = quote.regularMarketChange || 0;
    const dailyChangePercent = quote.regularMarketChangePercent || 0;

    // 2. Fetch historical price points for 1D intraday
    const oneDayAgo = new Date();
    oneDayAgo.setDate(oneDayAgo.getDate() - 1);
    oneDayAgo.setHours(0, 0, 0, 0);

    let sparkline1D = [];

    try {
      // 1D Intraday data (5m interval)
      const chart1D = await yahooFinance.chart(ticker, {
        period1: oneDayAgo,
        interval: '5m',
      });
      if (chart1D && chart1D.quotes && chart1D.quotes.length > 0) {
        sparkline1D = chart1D.quotes
          .map((q) => q.close ?? q.open)
          .filter((val) => typeof val === 'number' && !isNaN(val));
      }
    } catch (_) {
      // Fallback if intraday is unavailable (e.g. weekend / pre-market)
    }

    // If 1D chart had too few points, fallback to current price with subtle baseline
    if (sparkline1D.length < 2) {
      const prevClose = quote.regularMarketPreviousClose ?? currentPrice;
      sparkline1D = [prevClose, currentPrice];
    }

    // 3. Fetch 5D (1-week / 5-trading-day) points and exact chartPreviousClose baseline
    let sparkline7D = [];
    let change7D = dailyChange;
    let changePercent7D = dailyChangePercent;

    try {
      // Primary: Official Yahoo Finance 5D chart endpoint matching website's 5D tab exactly
      const res5D = await fetch(
        `https://query1.finance.yahoo.com/v8/finance/chart/${ticker}?range=5d&interval=15m`,
        { headers: { 'User-Agent': 'Mozilla/5.0' } }
      );
      if (res5D.ok) {
        const data5D = await res5D.json();
        const meta5D = data5D?.chart?.result?.[0]?.meta;
        const quotes5D = data5D?.chart?.result?.[0]?.indicators?.quote?.[0]?.close;

        if (meta5D) {
          const baselinePrice =
            meta5D.chartPreviousClose || meta5D.previousClose || currentPrice;
          change7D = parseFloat((currentPrice - baselinePrice).toFixed(2));
          changePercent7D = parseFloat(
            (((currentPrice - baselinePrice) / (baselinePrice || 1)) * 100).toFixed(2)
          );

          if (Array.isArray(quotes5D) && quotes5D.length > 0) {
            const valid = quotes5D.filter((v) => typeof v === 'number' && !isNaN(v));
            if (valid.length >= 2) {
              sparkline7D = [baselinePrice, ...valid];
            }
          }
        }
      }
    } catch (err) {
      console.error(`[MarketScraper] 5D chart API error for ${ticker}:`, err.message);
    }

    // Fallback: Daily chart if intraday 5D endpoint is unreachable
    if (sparkline7D.length < 2) {
      try {
        const tenDaysAgo = new Date();
        tenDaysAgo.setDate(tenDaysAgo.getDate() - 10);
        tenDaysAgo.setHours(0, 0, 0, 0);

        const chart7D = await yahooFinance.chart(ticker, {
          period1: tenDaysAgo,
          interval: '1d',
        });

        if (chart7D && chart7D.quotes && chart7D.quotes.length > 0) {
          const validQuotes = chart7D.quotes
            .map((q) => q.close ?? q.adjclose)
            .filter((val) => typeof val === 'number' && !isNaN(val));

          if (validQuotes.length >= 2) {
            const baselinePrice =
              chart7D.meta?.chartPreviousClose || validQuotes[0];
            change7D = parseFloat((currentPrice - baselinePrice).toFixed(2));
            changePercent7D = parseFloat(
              (((currentPrice - baselinePrice) / (baselinePrice || 1)) * 100).toFixed(2)
            );
            sparkline7D = [baselinePrice, ...validQuotes];
          }
        }
      } catch (_) {}
    }

    if (sparkline7D.length < 2) {
      sparkline7D = [currentPrice - change7D, currentPrice];
    }

    // Downsample points to ~12-16 smooth points for optimal mobile chart rendering
    const sampled1D = downsamplePoints(sparkline1D, 16);
    const sampled7D = downsamplePoints(sparkline7D, 16);

    return {
      ticker: ticker.toUpperCase(),
      companyName,
      currentPrice: parseFloat(currentPrice.toFixed(2)),
      dailyChange: parseFloat(dailyChange.toFixed(2)),
      dailyChangePercent: parseFloat(dailyChangePercent.toFixed(2)),
      change5D: parseFloat(change7D.toFixed(2)),
      changePercent5D: parseFloat(changePercent7D.toFixed(2)),
      change7D: parseFloat(change7D.toFixed(2)),
      changePercent7D: parseFloat(changePercent7D.toFixed(2)),
      domain: brand.domain,
      logoUrl: `/api/v1/stocks/${ticker.toUpperCase()}/logo`,
      timeframeSparklines: {
        '1D': sampled1D,
        '5D': sampled7D,
        '7D': sampled7D,
      },
    };
  } catch (error) {
    console.error(`[MarketScraper] Error fetching data for ${ticker}:`, error.message);
    return null;
  }
}

/**
 * Helper to evenly downsample an array of numeric points
 */
function downsamplePoints(points, targetCount = 16) {
  if (!points || points.length === 0) return [100.0, 100.0];
  if (points.length <= targetCount) {
    return points.map((p) => parseFloat(p.toFixed(2)));
  }

  const result = [];
  const step = (points.length - 1) / (targetCount - 1);
  for (let i = 0; i < targetCount; i++) {
    const index = Math.round(i * step);
    result.push(parseFloat(points[index].toFixed(2)));
  }
  return result;
}
