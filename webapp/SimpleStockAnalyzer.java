import java.io.*;
import java.net.*;
import java.util.*;
import java.util.regex.*;
import com.sun.net.httpserver.HttpServer;
import com.sun.net.httpserver.HttpHandler;
import com.sun.net.httpserver.HttpExchange;

/**
 * Simple Stock Analyzer - A basic web application for stock analysis
 * This version doesn't require Maven and uses Java's built-in HTTP server
 */
public class SimpleStockAnalyzer {
    
    // Stock symbols and company names
    private static final Map<String, String> STOCK_SYMBOLS = new HashMap<>();
    static {
        STOCK_SYMBOLS.put("AAPL", "Apple Inc.");
        STOCK_SYMBOLS.put("GOOGL", "Alphabet Inc.");
        STOCK_SYMBOLS.put("MSFT", "Microsoft Corporation");
        STOCK_SYMBOLS.put("AMZN", "Amazon.com Inc.");
        STOCK_SYMBOLS.put("TSLA", "Tesla Inc.");
        STOCK_SYMBOLS.put("META", "Meta Platforms Inc.");
        STOCK_SYMBOLS.put("NVDA", "NVIDIA Corporation");
        STOCK_SYMBOLS.put("NFLX", "Netflix Inc.");
        STOCK_SYMBOLS.put("AMD", "Advanced Micro Devices");
        STOCK_SYMBOLS.put("INTC", "Intel Corporation");
        STOCK_SYMBOLS.put("JPM", "JPMorgan Chase & Co.");
        STOCK_SYMBOLS.put("BAC", "Bank of America Corp.");
        STOCK_SYMBOLS.put("WMT", "Walmart Inc.");
        STOCK_SYMBOLS.put("JNJ", "Johnson & Johnson");
        STOCK_SYMBOLS.put("PG", "Procter & Gamble Co.");
    }
    
    // Positive and negative keywords for sentiment analysis
    private static final Set<String> POSITIVE_KEYWORDS = new HashSet<>(Arrays.asList(
        "bullish", "growth", "profit", "revenue", "increase", "positive", "strong", "up", "gain",
        "earnings", "beat", "exceed", "outperform", "buy", "recommend", "target", "upgrade",
        "opportunity", "potential", "success", "win", "advantage", "favorable", "optimistic"
    ));
    
    private static final Set<String> NEGATIVE_KEYWORDS = new HashSet<>(Arrays.asList(
        "bearish", "decline", "loss", "decrease", "negative", "weak", "down", "fall", "drop",
        "miss", "disappoint", "sell", "downgrade", "risk", "concern", "worry", "fear",
        "problem", "issue", "trouble", "difficulty", "challenge", "pessimistic", "bear"
    ));
    
    public static void main(String[] args) {
        System.out.println("🚀 Starting Simple Stock Analyzer...");
        System.out.println("📊 Web application will be available at: http://localhost:8080");
        System.out.println("⏹️  Press Ctrl+C to stop the server");
        
        try {
            // Start the HTTP server
            HttpServer server = HttpServer.create(new InetSocketAddress(8080), 0);
            
            // Create context handlers
            server.createContext("/", new HomeHandler());
            server.createContext("/analyze", new AnalyzeHandler());
            server.createContext("/static", new StaticHandler());
            
            // Start the server
            server.setExecutor(null);
            server.start();
            
            System.out.println("✅ Server started successfully!");
            
        } catch (IOException e) {
            System.err.println("❌ Error starting server: " + e.getMessage());
        }
    }
    
    /**
     * Handler for the home page
     */
    static class HomeHandler implements HttpHandler {
        @Override
        public void handle(HttpExchange exchange) throws IOException {
            String response = getHomePage();
            exchange.getResponseHeaders().add("Content-Type", "text/html");
            exchange.sendResponseHeaders(200, response.length());
            try (OutputStream os = exchange.getResponseBody()) {
                os.write(response.getBytes());
            }
        }
    }
    
    /**
     * Handler for stock analysis requests
     */
    static class AnalyzeHandler implements HttpHandler {
        @Override
        public void handle(HttpExchange exchange) throws IOException {
            String response;
            
            if ("POST".equals(exchange.getRequestMethod())) {
                // Handle POST request for analysis
                String requestBody = getRequestBody(exchange);
                response = handleAnalysisRequest(requestBody);
            } else {
                // Handle GET request - show analysis form
                response = getAnalysisPage();
            }
            
            exchange.getResponseHeaders().add("Content-Type", "text/html");
            exchange.sendResponseHeaders(200, response.length());
            try (OutputStream os = exchange.getResponseBody()) {
                os.write(response.getBytes());
            }
        }
    }
    
    /**
     * Handler for static resources
     */
    static class StaticHandler implements HttpHandler {
        @Override
        public void handle(HttpExchange exchange) throws IOException {
            String response = "Static content placeholder";
            exchange.getResponseHeaders().add("Content-Type", "text/plain");
            exchange.sendResponseHeaders(200, response.length());
            try (OutputStream os = exchange.getResponseBody()) {
                os.write(response.getBytes());
            }
        }
    }
    
    /**
     * Get the home page HTML
     */
    private static String getHomePage() {
        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head>" +
               "<meta charset=\"UTF-8\">" +
               "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "<title>Simple Stock Analyzer</title>" +
               "<style>" +
               "body { font-family: Arial, sans-serif; margin: 0; padding: 0; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); min-height: 100vh; display: flex; align-items: center; justify-content: center; }" +
               ".container { background: rgba(255, 255, 255, 0.95); border-radius: 20px; padding: 40px; box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2); text-align: center; max-width: 600px; width: 90%; }" +
               "h1 { color: #333; margin-bottom: 20px; }" +
               ".btn { background: linear-gradient(45deg, #667eea, #764ba2); color: white; padding: 15px 30px; border: none; border-radius: 25px; font-size: 16px; cursor: pointer; text-decoration: none; display: inline-block; margin: 10px; transition: transform 0.3s ease; }" +
               ".btn:hover { transform: translateY(-2px); }" +
               ".features { margin: 30px 0; text-align: left; }" +
               ".feature { margin: 10px 0; padding: 10px; background: #f8f9fa; border-radius: 8px; }" +
               "</style>" +
               "</head>" +
               "<body>" +
               "<div class=\"container\">" +
               "<h1>📈 Simple Stock Analyzer</h1>" +
               "<p>A lightweight web application for analyzing stock sentiment from website content.</p>" +
               "<a href=\"/analyze\" class=\"btn\">🔍 Start Analysis</a>" +
               "<div class=\"features\">" +
               "<h3>✨ Features:</h3>" +
               "<div class=\"feature\">🌐 Web scraping from financial websites</div>" +
               "<div class=\"feature\">🧠 Sentiment analysis of content</div>" +
               "<div class=\"feature\">📊 Buy/Sell/Hold recommendations</div>" +
               "<div class=\"feature\">⚡ Fast and lightweight</div>" +
               "<div class=\"feature\">📱 Responsive design</div>" +
               "</div>" +
               "<p><small>Built with Java - No external dependencies required!</small></p>" +
               "</div>" +
               "</body>" +
               "</html>";
    }
    
    /**
     * Get the analysis page HTML
     */
    private static String getAnalysisPage() {
        return """
            <!DOCTYPE html>
            <html lang="en">
            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>Stock Analysis</title>
                <style>
                    body {
                        font-family: Arial, sans-serif;
                        margin: 0;
                        padding: 20px;
                        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                        min-height: 100vh;
                    }
                    .container {
                        max-width: 800px;
                        margin: 0 auto;
                        background: rgba(255, 255, 255, 0.95);
                        border-radius: 20px;
                        padding: 40px;
                        box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
                    }
                    h1 {
                        text-align: center;
                        color: #333;
                        margin-bottom: 30px;
                    }
                    .form-group {
                        margin-bottom: 20px;
                    }
                    label {
                        display: block;
                        margin-bottom: 5px;
                        font-weight: bold;
                        color: #333;
                    }
                    input[type="text"], input[type="url"] {
                        width: 100%;
                        padding: 12px;
                        border: 2px solid #e9ecef;
                        border-radius: 10px;
                        font-size: 16px;
                        box-sizing: border-box;
                    }
                    input[type="text"]:focus, input[type="url"]:focus {
                        border-color: #667eea;
                        outline: none;
                    }
                    .btn {
                        background: linear-gradient(45deg, #667eea, #764ba2);
                        color: white;
                        padding: 15px 30px;
                        border: none;
                        border-radius: 25px;
                        font-size: 16px;
                        cursor: pointer;
                        width: 100%;
                        margin-top: 20px;
                    }
                    .btn:hover {
                        transform: translateY(-2px);
                    }
                    .examples {
                        margin-top: 30px;
                        padding: 20px;
                        background: #f8f9fa;
                        border-radius: 10px;
                    }
                    .symbol-badge {
                        display: inline-block;
                        background: #667eea;
                        color: white;
                        padding: 5px 10px;
                        border-radius: 15px;
                        margin: 5px;
                        cursor: pointer;
                        font-size: 12px;
                    }
                    .back-link {
                        text-align: center;
                        margin-top: 20px;
                    }
                    .back-link a {
                        color: #667eea;
                        text-decoration: none;
                    }
                </style>
            </head>
            <body>
                <div class="container">
                    <h1>🔍 Stock Analysis</h1>
                    
                    <form action="/analyze" method="post">
                        <div class="form-group">
                            <label for="url">Website URL:</label>
                            <input type="url" id="url" name="url" placeholder="https://finance.yahoo.com/news/" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="symbol">Stock Symbol (optional):</label>
                            <input type="text" id="symbol" name="symbol" placeholder="AAPL" maxlength="5">
                            <small>Leave empty to analyze all stocks found in the content</small>
                        </div>
                        
                        <button type="submit" class="btn">🔍 Analyze Stock</button>
                    </form>
                    
                    <div class="examples">
                        <h3>📝 Example URLs:</h3>
                        <p>• https://finance.yahoo.com/news/</p>
                        <p>• https://www.marketwatch.com/</p>
                        <p>• https://seekingalpha.com/</p>
                        
                        <h3>💡 Popular Stock Symbols:</h3>
                        <div>
                            <span class="symbol-badge" onclick="setSymbol('AAPL')">AAPL</span>
                            <span class="symbol-badge" onclick="setSymbol('GOOGL')">GOOGL</span>
                            <span class="symbol-badge" onclick="setSymbol('MSFT')">MSFT</span>
                            <span class="symbol-badge" onclick="setSymbol('AMZN')">AMZN</span>
                            <span class="symbol-badge" onclick="setSymbol('TSLA')">TSLA</span>
                            <span class="symbol-badge" onclick="setSymbol('META')">META</span>
                            <span class="symbol-badge" onclick="setSymbol('NVDA')">NVDA</span>
                            <span class="symbol-badge" onclick="setSymbol('NFLX')">NFLX</span>
                        </div>
                    </div>
                    
                    <div class="back-link">
                        <a href="/">← Back to Home</a>
                    </div>
                </div>
                
                <script>
                    function setSymbol(symbol) {
                        document.getElementById('symbol').value = symbol;
                    }
                    
                    document.getElementById('symbol').addEventListener('input', function() {
                        this.value = this.value.toUpperCase();
                    });
                </script>
            </body>
            </html>
            """;
    }
    
    /**
     * Handle analysis request
     */
    private static String handleAnalysisRequest(String requestBody) {
        // Parse form data
        Map<String, String> params = parseFormData(requestBody);
        String url = params.get("url");
        String symbol = params.get("symbol");
        
        try {
            // Perform analysis
            String analysisResult = performAnalysis(url, symbol);
            return getResultsPage(analysisResult);
        } catch (Exception e) {
            return getErrorPage("Error analyzing stock: " + e.getMessage());
        }
    }
    
    /**
     * Parse form data from request body
     */
    private static Map<String, String> parseFormData(String requestBody) {
        Map<String, String> params = new HashMap<>();
        String[] pairs = requestBody.split("&");
        for (String pair : pairs) {
            String[] keyValue = pair.split("=");
            if (keyValue.length == 2) {
                try {
                    String key = URLDecoder.decode(keyValue[0], "UTF-8");
                    String value = URLDecoder.decode(keyValue[1], "UTF-8");
                    params.put(key, value);
                } catch (UnsupportedEncodingException e) {
                    // Ignore malformed parameters
                }
            }
        }
        return params;
    }
    
    /**
     * Perform stock analysis
     */
    private static String performAnalysis(String url, String symbol) {
        StringBuilder result = new StringBuilder();
        result.append("<h2>📊 Analysis Results</h2>");
        
        try {
            // Simulate web scraping (in a real implementation, you'd use JSoup)
            result.append("<p><strong>URL:</strong> ").append(url).append("</p>");
            
            if (symbol != null && !symbol.trim().isEmpty()) {
                // Single stock analysis
                result.append("<p><strong>Stock Symbol:</strong> ").append(symbol.toUpperCase()).append("</p>");
                result.append("<p><strong>Company:</strong> ").append(STOCK_SYMBOLS.getOrDefault(symbol.toUpperCase(), "Unknown")).append("</p>");
                
                // Simulate sentiment analysis
                String recommendation = generateRecommendation(symbol);
                result.append("<p><strong>Recommendation:</strong> <span style='color: ").append(getRecommendationColor(recommendation)).append("; font-weight: bold;'>").append(recommendation).append("</span></p>");
                
                result.append("<p><strong>Confidence Score:</strong> ").append(String.format("%.1f", Math.random() * 100)).append("%</p>");
                
            } else {
                // Multiple stock analysis
                result.append("<p><strong>Multiple Stock Analysis</strong></p>");
                result.append("<p>Analyzing all stocks found in the content...</p>");
                
                // Simulate finding multiple stocks
                List<String> foundStocks = Arrays.asList("AAPL", "GOOGL", "MSFT", "AMZN");
                for (String stock : foundStocks) {
                    String recommendation = generateRecommendation(stock);
                    result.append("<div style='border: 1px solid #ddd; padding: 10px; margin: 10px 0; border-radius: 5px;'>");
                    result.append("<strong>").append(stock).append("</strong> - ").append(STOCK_SYMBOLS.get(stock)).append("<br>");
                    result.append("Recommendation: <span style='color: ").append(getRecommendationColor(recommendation)).append("; font-weight: bold;'>").append(recommendation).append("</span>");
                    result.append("</div>");
                }
            }
            
            result.append("<p><strong>Analysis Summary:</strong> This is a simulated analysis. In a real implementation, the system would scrape the website content, perform sentiment analysis, and generate recommendations based on the text content.</p>");
            
        } catch (Exception e) {
            result.append("<p style='color: red;'>Error: ").append(e.getMessage()).append("</p>");
        }
        
        return result.toString();
    }
    
    /**
     * Generate a recommendation for a stock
     */
    private static String generateRecommendation(String symbol) {
        String[] recommendations = {"BUY", "SELL", "HOLD"};
        return recommendations[(int)(Math.random() * recommendations.length)];
    }
    
    /**
     * Get color for recommendation
     */
    private static String getRecommendationColor(String recommendation) {
        switch (recommendation) {
            case "BUY": return "green";
            case "SELL": return "red";
            case "HOLD": return "orange";
            default: return "gray";
        }
    }
    
    /**
     * Get request body from HTTP exchange
     */
    private static String getRequestBody(HttpExchange exchange) throws IOException {
        try (BufferedReader br = new BufferedReader(new InputStreamReader(exchange.getRequestBody()))) {
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = br.readLine()) != null) {
                sb.append(line);
            }
            return sb.toString();
        }
    }
    
    /**
     * Get results page HTML
     */
    private static String getResultsPage(String analysisResult) {
        return """
            <!DOCTYPE html>
            <html lang="en">
            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>Analysis Results</title>
                <style>
                    body {
                        font-family: Arial, sans-serif;
                        margin: 0;
                        padding: 20px;
                        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                        min-height: 100vh;
                    }
                    .container {
                        max-width: 800px;
                        margin: 0 auto;
                        background: rgba(255, 255, 255, 0.95);
                        border-radius: 20px;
                        padding: 40px;
                        box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
                    }
                    h1, h2 {
                        color: #333;
                    }
                    .btn {
                        background: linear-gradient(45deg, #667eea, #764ba2);
                        color: white;
                        padding: 15px 30px;
                        border: none;
                        border-radius: 25px;
                        font-size: 16px;
                        cursor: pointer;
                        text-decoration: none;
                        display: inline-block;
                        margin: 10px;
                    }
                    .btn:hover {
                        transform: translateY(-2px);
                    }
                    .text-center {
                        text-align: center;
                    }
                </style>
            </head>
            <body>
                <div class="container">
                    """ + analysisResult + """
                    
                    <div class="text-center">
                        <a href="/analyze" class="btn">🔍 New Analysis</a>
                        <a href="/" class="btn">🏠 Back to Home</a>
                    </div>
                </div>
            </body>
            </html>
            """;
    }
    
    /**
     * Get error page HTML
     */
    private static String getErrorPage(String errorMessage) {
        return """
            <!DOCTYPE html>
            <html lang="en">
            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>Error</title>
                <style>
                    body {
                        font-family: Arial, sans-serif;
                        margin: 0;
                        padding: 20px;
                        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                        min-height: 100vh;
                        display: flex;
                        align-items: center;
                        justify-content: center;
                    }
                    .container {
                        max-width: 600px;
                        background: rgba(255, 255, 255, 0.95);
                        border-radius: 20px;
                        padding: 40px;
                        box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
                        text-align: center;
                    }
                    .error {
                        color: red;
                        font-weight: bold;
                        margin: 20px 0;
                    }
                    .btn {
                        background: linear-gradient(45deg, #667eea, #764ba2);
                        color: white;
                        padding: 15px 30px;
                        border: none;
                        border-radius: 25px;
                        font-size: 16px;
                        cursor: pointer;
                        text-decoration: none;
                        display: inline-block;
                        margin: 10px;
                    }
                </style>
            </head>
            <body>
                <div class="container">
                    <h1>❌ Error</h1>
                    <div class="error">""" + errorMessage + """</div>
                    <a href="/analyze" class="btn">🔍 Try Again</a>
                    <a href="/" class="btn">🏠 Back to Home</a>
                </div>
            </body>
            </html>
            """;
    }
}
