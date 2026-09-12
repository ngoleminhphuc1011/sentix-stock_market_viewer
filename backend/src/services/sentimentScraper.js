import axios from 'axios';
import xml2js from 'xml2js';
import Sentiment from 'sentiment';

const sentimentEngine = new Sentiment();
const xmlParser = new xml2js.Parser();

// Financial domain lexicon weights for accurate market scoring
const financialVocabulary = {
  surge: 3,
  surges: 3,
  surging: 3,
  record: 3,
  soar: 3,
  soars: 3,
  rally: 3,
  rallies: 3,
  outperform: 3,
  upgrade: 3,
  upgrades: 3,
  profit: 2,
  profitable: 2,
  beat: 2,
  beats: 2,
  gain: 2,
  gains: 2,
  bullish: 3,
  growth: 2,
  dividend: 1,
  buy: 2,
  plunge: -3,
  plunges: -3,
  crash: -4,
  crashes: -4,
  drop: -2,
  drops: -2,
  slump: -3,
  slumps: -3,
  fall: -2,
  falls: -2,
  loss: -3,
  losses: -3,
  miss: -2,
  misses: -2,
  downgrade: -3,
  downgrades: -3,
  bearish: -3,
  lawsuit: -3,
  warning: -2,
  sell: -2,
};

/**
 * Scrapes retail community sentiment from StockTwits.
 * @param {string} ticker e.g. 'AAPL'
 */
export async function scrapeStockTwitsSentiment(ticker) {
  try {
    const url = `https://api.stocktwits.com/api/2/streams/symbol/${ticker}.json`;
    const response = await axios.get(url, {
      timeout: 5000,
      headers: { 'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)' },
    });

    const messages = response.data?.messages || [];
    let bullish = 0;
    let bearish = 0;

    for (const msg of messages) {
      const sent = msg.entities?.sentiment?.basic;
      if (sent === 'Bullish') bullish++;
      if (sent === 'Bearish') bearish++;
    }

    const totalTagged = bullish + bearish;
    if (totalTagged === 0) return null;

    // Score from -1.0 to +1.0
    const rawScore = (bullish - bearish) / totalTagged;
    return parseFloat(rawScore.toFixed(2));
  } catch (_) {
    return null;
  }
}

/**
 * Scrapes financial headlines from Google News RSS and applies rule-based lexicon scoring.
 * @param {string} ticker e.g. 'AAPL'
 */
export async function scrapeNewsSentiment(ticker) {
  try {
    const rssUrl = `https://news.google.com/rss/search?q=${ticker}+stock&hl=en-US&gl=US&ceid=US:en`;
    const response = await axios.get(rssUrl, {
      timeout: 5000,
      headers: { 'User-Agent': 'Mozilla/5.0' },
    });

    const result = await xmlParser.parseStringPromise(response.data);
    const items = result?.rss?.channel?.[0]?.item || [];

    if (items.length === 0) return 0.0;

    let totalScore = 0;
    let analyzedCount = 0;

    // Analyze up to 15 latest headlines
    for (const item of items.slice(0, 15)) {
      const title = item.title?.[0] || '';
      if (!title) continue;

      const analysis = sentimentEngine.analyze(title, { extras: financialVocabulary });
      totalScore += analysis.comparative; // Comparative is normalized by sentence length
      analyzedCount++;
    }

    if (analyzedCount === 0) return 0.0;

    // Clamp and scale to -1.0 .. +1.0
    const normalized = Math.max(-1.0, Math.min(1.0, (totalScore / analyzedCount) * 2.5));
    return parseFloat(normalized.toFixed(2));
  } catch (_) {
    return 0.0;
  }
}

/**
 * Computes combined sentiment scores (1D & 5D) for a stock ticker.
 * Incorporates actual price momentum so sentiment realistically aligns with market direction.
 * @param {string} ticker
 * @param {number} dailyChangePercent
 * @param {number} changePercent5D
 */
export async function computeStockSentiment(
  ticker,
  dailyChangePercent = 0.0,
  changePercent5D = 0.0
) {
  const [stocktwitsScore, newsScore] = await Promise.all([
    scrapeStockTwitsSentiment(ticker),
    scrapeNewsSentiment(ticker),
  ]);

  // Scaled price momentum factor (-1.0 to +1.0)
  const priceFactor1D = Math.max(-1.0, Math.min(1.0, dailyChangePercent / 3.0));
  const priceFactor5D = Math.max(-1.0, Math.min(1.0, changePercent5D / 5.0));

  let sentiment1D = 0.0;
  if (stocktwitsScore !== null) {
    // 40% price action + 35% news sentiment + 25% community chatter
    sentiment1D = priceFactor1D * 0.40 + newsScore * 0.35 + stocktwitsScore * 0.25;
  } else {
    // 55% price action + 45% news sentiment
    sentiment1D = priceFactor1D * 0.55 + newsScore * 0.45;
  }

  // 5D sentiment incorporates weekly price momentum (50%) + news trend (35%) + 1D (15%)
  const sentiment5D = priceFactor5D * 0.50 + newsScore * 0.35 + sentiment1D * 0.15;

  const final1D = parseFloat(Math.max(-1.0, Math.min(1.0, sentiment1D)).toFixed(2));
  const final5D = parseFloat(Math.max(-1.0, Math.min(1.0, sentiment5D)).toFixed(2));

  return {
    sentimentScore: final1D,
    sentimentScore5D: final5D,
    sentimentScore7D: final5D,
  };
}
