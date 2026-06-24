package fida.common.utils;

import java.io.File;
import java.io.IOException;

public class FileUtils {

    public static File resolveConfigFile(Class<?> clazz, String fileName) {
        File file;
        try {
            File jar = new File(clazz.getProtectionDomain()
                    .getCodeSource().getLocation().toURI());
            file = new File(jar.getParentFile(), fileName);
        } catch (Exception e) {
            file = new File(fileName);
        }

        if (!file.exists()) {
            try {
                file.getParentFile().mkdirs();
                file.createNewFile();
            } catch (IOException e) {
                throw new RuntimeException("Failed to create file: " + file.getAbsolutePath(), e);
            }
        }

        return file;
    }
}
