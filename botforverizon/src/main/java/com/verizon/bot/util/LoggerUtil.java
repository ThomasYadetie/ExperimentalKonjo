package com.verizon.bot.util;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Utility class for logger management
 */
public class LoggerUtil {
    
    /**
     * Get logger for a class
     */
    public static Logger getLogger(Class<?> clazz) {
        return LoggerFactory.getLogger(clazz);
    }
    
    /**
     * Get logger for a class name
     */
    public static Logger getLogger(String className) {
        return LoggerFactory.getLogger(className);
    }
}
