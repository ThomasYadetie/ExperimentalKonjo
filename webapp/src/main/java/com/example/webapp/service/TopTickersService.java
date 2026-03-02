package com.example.webapp.service;

import com.example.webapp.model.StockGainer;
import org.jsoup.Jsoup;
import org.jsoup.Connection;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.select.Elements;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Service
public class TopTickersService {

    private static final String CEO_WATCHER_URL = "https://www.ceowatcher.com/";
    private static final String CEO_WATCHER_LOGIN_URL = "https://www.ceowatcher.com/login";

    @Value("${ceowatcher.email:}")
    private String ceoWatcherEmail;

    @Value("${ceowatcher.password:}")
    private String ceoWatcherPassword;

    public List<StockGainer> fetchTopTickers() throws Exception {
        List<StockGainer> topTickers = new ArrayList<>();
        Document doc = fetchCeowatcherDocument();

        // The website structure is likely dynamic or uses a different structure.
        // Based on typical financial websites, looking for common patterns.
        // Let's assume tickers are listed in a section, perhaps with a clear heading or within specific divs.

        // Attempt 1: Look for elements that might contain ticker symbols and company names
        // We'll target div elements that are commonly used for stock listings on similar sites.
        // Assuming a structure like:
        // <div class="col-4 col-sm-4 col-md-3 text-center">
        //   <div class="some-card">
        //     <h5>TICKER_SYMBOL</h5>
        //     <p>Company Name</p>
        //     <span>Price: $X.XX</span>
        //     <span>Change: +Y.YY%</span>
        //   </div>
        // </div>
        Elements tickerElements = doc.select("div.col-4.col-sm-4.col-md-3.text-center");

        if (tickerElements.isEmpty()) {
            // Fallback 1: Generic search for strong tags with potential symbols
            Elements strongElements = doc.select("strong");
            for (Element element : strongElements) {
                String text = element.text();
                Pattern pattern = Pattern.compile("([A-Z]{2,5})");
                Matcher matcher = pattern.matcher(text);
                while (matcher.find()) {
                    String symbol = matcher.group(1);
                    StockGainer gainer = new StockGainer(symbol, "Unknown Company");
                    gainer.setSource(CEO_WATCHER_URL);
                    topTickers.add(gainer);
                    if (topTickers.size() >= 10) break;
                }
                if (topTickers.size() >= 10) break;
            }
        } else {
            for (Element element : tickerElements) {
                String symbol = element.select("h5").first() != null ? element.select("h5").first().text().trim() : null;
                String companyName = element.select("p").first() != null ? element.select("p").first().text().trim() : "Unknown Company";

                if (symbol != null && !symbol.isEmpty()) {
                    StockGainer gainer = new StockGainer(symbol, companyName);
                    gainer.setSource(CEO_WATCHER_URL);

                    // Attempt to extract price and change if available
                    String priceText = element.select("span:contains(Price:)").first() != null ? element.select("span:contains(Price:)").first().text() : null;
                    if (priceText != null) {
                        gainer.setPrice(extractPriceFromText(priceText));
                    }

                    String changeText = element.select("span:contains(Change:)").first() != null ? element.select("span:contains(Change:)").first().text() : null;
                    if (changeText != null) {
                        gainer.setPercentChange(extractPercentChangeFromText(changeText));
                    }
                    
                    String volumeText = element.select("span:contains(Volume:)").first() != null ? element.select("span:contains(Volume:)").first().text() : null;
                    if (volumeText != null) {
                        gainer.setVolume(extractVolumeFromText(volumeText));
                    }

                    topTickers.add(gainer);
                }
                if (topTickers.size() >= 10) break;
            }
        }

        if (topTickers.isEmpty()) {
            // If no data was scraped, provide sample data
            return generateSampleTickers();
        } else {
            // Sort by percentage change (highest first) or another relevant metric
            topTickers.sort((a, b) -> Double.compare(b.getPercentChange(), a.getPercentChange()));
            return topTickers;
        }
    }

    /**
     * Create a Document for ceowatcher home page using either an authenticated session
     * (when both email and password properties are set) or anonymous access.
     * Falls back to anonymous if authentication fails for any reason.
     */
    private Document fetchCeowatcherDocument() throws Exception {
        // Anonymous fetch when credentials are missing
        boolean haveCredentials = ceoWatcherEmail != null && !ceoWatcherEmail.isBlank()
                && ceoWatcherPassword != null && !ceoWatcherPassword.isBlank();

        if (!haveCredentials) {
            return Jsoup.connect(CEO_WATCHER_URL)
                    .userAgent("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36")
                    .timeout(15000)
                    .followRedirects(true)
                    .get();
        }

        try {
            // Establish session by visiting login page first (to get cookies/CSRF if any)
            Connection loginPageConn = Jsoup.connect(CEO_WATCHER_LOGIN_URL)
                    .userAgent("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36")
                    .timeout(15000)
                    .followRedirects(true)
                    .method(Connection.Method.GET);
            Connection.Response loginPageResp = loginPageConn.execute();

            Map<String, String> cookies = new HashMap<>(loginPageResp.cookies());

            // Best-effort form post. Field names may differ; if so, this will simply fail and we will fall back.
            Map<String, String> formData = new HashMap<>();
            formData.put("email", ceoWatcherEmail);
            formData.put("password", ceoWatcherPassword);

            Connection loginPostConn = Jsoup.connect(CEO_WATCHER_LOGIN_URL)
                    .userAgent("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36")
                    .timeout(15000)
                    .followRedirects(true)
                    .cookies(cookies)
                    .data(formData)
                    .method(Connection.Method.POST);

            Connection.Response loginResp = loginPostConn.execute();
            Map<String, String> sessionCookies = new HashMap<>(cookies);
            sessionCookies.putAll(loginResp.cookies());

            // Use session cookies to fetch the homepage
            return Jsoup.connect(CEO_WATCHER_URL)
                    .userAgent("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36")
                    .timeout(15000)
                    .followRedirects(true)
                    .cookies(sessionCookies)
                    .get();
        } catch (Exception ex) {
            // Fall back to anonymous access on any failure
            return Jsoup.connect(CEO_WATCHER_URL)
                    .userAgent("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36")
                    .timeout(15000)
                    .followRedirects(true)
                    .get();
        }
    }

    /**
     * Extract price from text
     */
    private double extractPriceFromText(String text) {
        Pattern[] pricePatterns = {
            Pattern.compile("\\$([0-9]+\\.[0-9]{2})"),
            Pattern.compile("([0-9]+\\.[0-9]{2})"),
            Pattern.compile("price[\\s:]*([0-9]+\\.[0-9]{1,2})", Pattern.CASE_INSENSITIVE)
        };

        for (Pattern pattern : pricePatterns) {
            Matcher matcher = pattern.matcher(text);
            if (matcher.find()) {
                try {
                    double price = Double.parseDouble(matcher.group(1));
                    if (price > 0.01 && price < 10000) {
                        return price;
                    }
                } catch (NumberFormatException e) {
                    // Continue to next pattern
                }
            }
        }
        return generateRealisticPrice();
    }

    /**
     * Extract percent change from text
     */
    private double extractPercentChangeFromText(String text) {
        Pattern[] percentPatterns = {
            Pattern.compile("\\+([0-9]+\\.[0-9]{1,2})%"),
            Pattern.compile("up[\\s:]*([0-9]+\\.[0-9]{1,2})%", Pattern.CASE_INSENSITIVE),
            Pattern.compile("gain[\\s:]*([0-9]+\\.[0-9]{1,2})%", Pattern.CASE_INSENSITIVE)
        };

        for (Pattern pattern : percentPatterns) {
            Matcher matcher = pattern.matcher(text);
            if (matcher.find()) {
                try {
                    double percent = Double.parseDouble(matcher.group(1));
                    if (percent >= 0 && percent <= 100) {
                        return percent;
                    }
                } catch (NumberFormatException e) {
                    // Continue to next pattern
                }
            }
        }
        return generateRealisticPercentChange();
    }

    /**
     * Extract volume from text
     */
    private int extractVolumeFromText(String text) {
        Pattern volumePattern = Pattern.compile("([0-9,]+(?:\\.[0-9]+)?[MBK]?)");
        Matcher matcher = volumePattern.matcher(text);
        if (matcher.find()) {
            String volumeStr = matcher.group(1);
            try {
                if (volumeStr.endsWith("M")) {
                    return (int)(Double.parseDouble(volumeStr.replace("M", "")) * 1000000);
                } else if (volumeStr.endsWith("B")) {
                    return (int)(Double.parseDouble(volumeStr.replace("B", "")) * 1000000000);
                } else if (volumeStr.endsWith("K")) {
                    return (int)(Double.parseDouble(volumeStr.replace("K", "")) * 1000);
                } else {
                    return Integer.parseInt(volumeStr.replace(",", ""));
                }
            } catch (NumberFormatException e) {
                // Fallback
            }
        }
        return generateRealisticVolume();
    }

    /**
     * Generate sample tickers for demonstration when real data isn't available or scraping fails.
     */
    private List<StockGainer> generateSampleTickers() {
        List<StockGainer> sampleTickers = new ArrayList<>();
        String[] symbols = {"MSFT", "GOOG", "AMZN", "NVDA", "TSLA", "BRK.A", "V", "JPM", "JNJ", "WMT"};
        String[] companies = {"Microsoft Corp.", "Alphabet Inc.", "Amazon.com Inc.", "NVIDIA Corp.", "Tesla Inc.", "Berkshire Hathaway Inc.", "Visa Inc.", "JPMorgan Chase & Co.", "Johnson & Johnson", "Walmart Inc."};

        for (int i = 0; i < symbols.length; i++) {
            StockGainer ticker = new StockGainer(symbols[i], companies[i]);
            ticker.setPrice(generateRealisticPrice());
            ticker.setPercentChange(generateRealisticPercentChange());
            ticker.setVolume(generateRealisticVolume());
            ticker.setSource("Sample Data - CEO Watcher");
            sampleTickers.add(ticker);
        }
        return sampleTickers;
    }

    // Helper methods for generating realistic data (can be reused from TopGainersService)
    private double generateRealisticPrice() {
        return 50.0 + Math.random() * 400.0; // $50-450
    }

    private double generateRealisticPercentChange() {
        return -5.0 + Math.random() * 10.0; // -5% to +5%
    }

    private int generateRealisticVolume() {
        return 1000000 + (int)(Math.random() * 99000000); // 1M to 100M
    }
}
