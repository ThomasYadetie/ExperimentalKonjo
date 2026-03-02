import java.io.*;
import java.net.*;
import java.nio.file.*;

public class TestPdfConversion {
    public static void main(String[] args) {
        try {
            String url = "https://finance.yahoo.com/markets/stocks/gainers/";
            String pdfPath = convertWebsiteToPdf(url);
            System.out.println("PDF created at: " + pdfPath);
            
            // Read and display first 2000 characters
            String content = Files.readString(Paths.get(pdfPath));
            System.out.println("=== FIRST 2000 CHARACTERS ===");
            System.out.println(content.substring(0, Math.min(2000, content.length())));
            System.out.println("=== END CONTENT ===");
            
            // Copy to debug file
            Files.copy(Paths.get(pdfPath), Paths.get("debug_website_content.txt"), StandardCopyOption.REPLACE_EXISTING);
            System.out.println("Debug file created: debug_website_content.txt");
            
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    
    private static String convertWebsiteToPdf(String url) throws Exception {
        // Create temporary PDF file
        String tempDir = System.getProperty("java.io.tmpdir");
        String fileName = "stock_analyzer_" + System.currentTimeMillis() + ".pdf";
        String pdfPath = Paths.get(tempDir, fileName).toString();
        
        // Download the webpage content
        URL urlObj = new URL(url);
        HttpURLConnection connection = (HttpURLConnection) urlObj.openConnection();
        connection.setRequestMethod("GET");
        connection.setRequestProperty("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36");
        connection.setConnectTimeout(15000);
        connection.setReadTimeout(15000);
        
        StringBuilder content = new StringBuilder();
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(connection.getInputStream()))) {
            String line;
            while ((line = reader.readLine()) != null) {
                content.append(line).append("\n");
            }
        }
        
        // Create a simple text file that simulates PDF content
        String cleanText = cleanHtmlContent(content.toString());
        
        try (PrintWriter writer = new PrintWriter(new FileWriter(pdfPath))) {
            writer.write(cleanText);
        }
        
        return pdfPath;
    }
    
    private static String cleanHtmlContent(String htmlContent) {
        // Remove HTML tags and extract text content
        String text = htmlContent
            .replaceAll("<script[^>]*>.*?</script>", "") // Remove script tags
            .replaceAll("<style[^>]*>.*?</style>", "") // Remove style tags
            .replaceAll("<[^>]*>", " ") // Remove all HTML tags
            .replaceAll("&nbsp;", " ") // Replace HTML entities
            .replaceAll("&amp;", "&")
            .replaceAll("&lt;", "<")
            .replaceAll("&gt;", ">")
            .replaceAll("&quot;", "\"")
            .replaceAll("&#39;", "'")
            .replaceAll("\\s+", " ") // Replace multiple spaces with single space
            .trim();
        
        return text;
    }
}
