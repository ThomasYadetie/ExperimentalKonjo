package com.example.webapp.service;

import com.example.webapp.model.WebsiteContent;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.jsoup.select.Elements;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.util.*;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

/**
 * Service class for scanning and analyzing website content
 */
@Service
public class WebsiteScannerService {

    private static final int TIMEOUT = 10000; // 10 seconds timeout
    private static final String USER_AGENT = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36";

    /**
     * Scans a website and extracts its content
     * @param url The URL to scan
     * @return WebsiteContent object with extracted information
     */
    public WebsiteContent scanWebsite(String url) {
        WebsiteContent content = new WebsiteContent(url);
        
        try {
            // Normalize URL
            String normalizedUrl = normalizeUrl(url);
            content.setUrl(normalizedUrl);
            
            // Fetch and parse the webpage
            Document doc = Jsoup.connect(normalizedUrl)
                    .userAgent(USER_AGENT)
                    .timeout(TIMEOUT)
                    .get();
            
            // Extract basic information
            extractBasicInfo(doc, content);
            
            // Extract links
            extractLinks(doc, content);
            
            // Extract images
            extractImages(doc, content);
            
            // Analyze text content
            analyzeTextContent(doc, content);
            
            content.setScanStatus("SUCCESS");
            
        } catch (IOException e) {
            content.setScanStatus("ERROR");
            content.setErrorMessage("Failed to fetch website: " + e.getMessage());
        } catch (Exception e) {
            content.setScanStatus("ERROR");
            content.setErrorMessage("Unexpected error: " + e.getMessage());
        }
        
        return content;
    }

    /**
     * Normalizes the URL to ensure proper format
     */
    private String normalizeUrl(String url) {
        if (!url.startsWith("http://") && !url.startsWith("https://")) {
            return "https://" + url;
        }
        return url;
    }

    /**
     * Extracts basic information from the webpage
     */
    private void extractBasicInfo(Document doc, WebsiteContent content) {
        // Extract title
        Element titleElement = doc.select("title").first();
        if (titleElement != null) {
            content.setTitle(titleElement.text().trim());
        }
        
        // Extract meta description
        Element metaDesc = doc.select("meta[name=description]").first();
        if (metaDesc != null) {
            content.setDescription(metaDesc.attr("content").trim());
        }
        
        // Extract main content (body text)
        Element body = doc.body();
        if (body != null) {
            content.setContent(body.text().trim());
        }
    }

    /**
     * Extracts all links from the webpage
     */
    private void extractLinks(Document doc, WebsiteContent content) {
        Elements links = doc.select("a[href]");
        List<String> linkList = new ArrayList<>();
        
        for (Element link : links) {
            String href = link.attr("abs:href");
            if (!href.isEmpty() && !href.startsWith("#")) {
                linkList.add(href);
            }
        }
        
        content.setLinks(linkList);
        content.setLinkCount(linkList.size());
    }

    /**
     * Extracts all images from the webpage
     */
    private void extractImages(Document doc, WebsiteContent content) {
        Elements images = doc.select("img[src]");
        List<String> imageList = new ArrayList<>();
        
        for (Element img : images) {
            String src = img.attr("abs:src");
            if (!src.isEmpty()) {
                imageList.add(src);
            }
        }
        
        content.setImages(imageList);
        content.setImageCount(imageList.size());
    }

    /**
     * Analyzes the text content and creates word frequency map
     */
    private void analyzeTextContent(Document doc, WebsiteContent content) {
        // Get all text content
        String text = doc.text();
        
        // Clean and tokenize text
        String[] words = text.toLowerCase()
                .replaceAll("[^a-zA-Z\\s]", " ")
                .split("\\s+");
        
        // Filter out common stop words and short words
        Set<String> stopWords = getStopWords();
        Map<String, Integer> wordFreq = Arrays.stream(words)
                .filter(word -> word.length() > 2 && !stopWords.contains(word))
                .collect(Collectors.groupingBy(
                    word -> word,
                    Collectors.collectingAndThen(Collectors.counting(), Long::intValue)
                ));
        
        // Sort by frequency (descending)
        Map<String, Integer> sortedWordFreq = wordFreq.entrySet().stream()
                .sorted(Map.Entry.<String, Integer>comparingByValue().reversed())
                .limit(20) // Top 20 most frequent words
                .collect(Collectors.toMap(
                    Map.Entry::getKey,
                    Map.Entry::getValue,
                    (e1, e2) -> e1,
                    LinkedHashMap::new
                ));
        
        content.setWordFrequency(sortedWordFreq);
        content.setWordCount(words.length);
    }

    /**
     * Returns a set of common stop words to filter out
     */
    private Set<String> getStopWords() {
        return Set.of(
            "the", "be", "to", "of", "and", "a", "in", "that", "have", "i",
            "it", "for", "not", "on", "with", "he", "as", "you", "do", "at",
            "this", "but", "his", "by", "from", "they", "we", "say", "her",
            "she", "or", "an", "will", "my", "one", "all", "would", "there",
            "their", "what", "so", "up", "out", "if", "about", "who", "get",
            "which", "go", "me", "when", "make", "can", "like", "time", "no",
            "just", "him", "know", "take", "people", "into", "year", "your",
            "good", "some", "could", "them", "see", "other", "than", "then",
            "now", "look", "only", "come", "its", "over", "think", "also",
            "back", "after", "use", "two", "how", "our", "work", "first",
            "well", "way", "even", "new", "want", "because", "any", "these",
            "give", "day", "most", "us", "is", "are", "was", "were", "been",
            "being", "have", "has", "had", "do", "does", "did", "will", "would",
            "could", "should", "may", "might", "must", "can", "shall"
        );
    }

    /**
     * Validates if the provided URL is valid
     */
    public boolean isValidUrl(String url) {
        try {
            String normalizedUrl = normalizeUrl(url);
            return Pattern.compile("^https?://.*").matcher(normalizedUrl).matches();
        } catch (Exception e) {
            return false;
        }
    }
}
