package fida.common.utils;

import java.io.File;
import java.io.IOException;
import java.util.logging.FileHandler;
import java.util.logging.Level;
import java.util.logging.SimpleFormatter;

public class Logger {

    private final java.util.logging.Logger delegate;

    private Logger(java.util.logging.Logger delegate) {
        this.delegate = delegate;
    }

    public static Logger getLogger(Class<?> clazz, String fileName) {
        java.util.logging.Logger jul = java.util.logging.Logger.getLogger(clazz.getName());
        if (jul.getHandlers().length == 0) {
            try {
                File logFile = FileUtils.resolveConfigFile(clazz, fileName);
                FileHandler fh = new FileHandler(logFile.getAbsolutePath(), true);
                fh.setFormatter(new SimpleFormatter());
                jul.addHandler(fh);
                jul.setUseParentHandlers(true);
            } catch (IOException e) {
                jul.warning("Failed to attach file handler: " + e.getMessage());
            }
        }
        return new Logger(jul);
    }

    public void info(String message) {
        delegate.info(message);
    }

    public void warn(String message) {
        delegate.warning(message);
    }

    public void error(String message) {
        delegate.severe(message);
    }

    public void error(String message, Throwable t) {
        delegate.log(Level.SEVERE, message, t);
    }
}
