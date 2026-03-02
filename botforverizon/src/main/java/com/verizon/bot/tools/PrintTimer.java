package com.verizon.bot.tools;

import com.verizon.bot.config.VerizonConfig;
import com.verizon.bot.service.WebDriverService;
import org.openqa.selenium.WebElement;

import java.util.List;

public class PrintTimer {
    public static void main(String[] args) {
        // Use default configuration loader present in the codebase
        VerizonConfig config = VerizonConfig.loadFromProperties();
        WebDriverService web = new WebDriverService(config);
        try {
            web.initialize();
            web.navigateTo(config.getSuperTicketUrl());

            // Give page a moment to settle
            Thread.sleep(2000);

            List<WebElement> timers = web.findElementsByXPath(config.getTimerElementXPath());
            if (!timers.isEmpty()) {
                String text = timers.get(0).getText();
                System.out.println("CURRENT_TIMER=" + text);
            } else {
                System.out.println("CURRENT_TIMER=NOT_FOUND");
            }
        } catch (Exception e) {
            System.out.println("CURRENT_TIMER=ERROR: " + e.getMessage());
        } finally {
            try { web.cleanup(); } catch (Exception ignored) {}
        }
    }
}


