package fida.sub.stock.collector;

import java.io.IOException;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.UUID;

public class StockCollector {

    private static final String JDBC_URL  = "jdbc:postgresql://localhost:5432/fida";
    private static final String JDBC_USER = "fida_user";
    private static final String JDBC_PASS = "fida_pass";

    private static final String CALL_SAVE =
            "{call FIDA_SAVE_STOCK_MARKET_CAP_DAILY_TRACKING(?,?,?,?,?,?,?,?)}";

    private static final String TARGET_LABEL = "total market cap:";

    public void collect(String apiUrl, String source, String agentName)
            throws IOException, InterruptedException, SQLException {

        StockApiClient client = new StockApiClient();
        String html = client.fetchJson(apiUrl);

        String marketCap = extractTotalMarketCap(html);
        if (marketCap == null) {
            throw new IOException("Could not find '" + TARGET_LABEL + "' in response from " + apiUrl);
        }

        String now  = LocalDateTime.now().toString();
        String uuid = UUID.randomUUID().toString();

        saveStockMarketCapDaily(uuid, source, agentName, now, now, "", "SUCCESS", marketCap);
    }

    private String extractTotalMarketCap(String html) {
        int idx = html.toLowerCase().indexOf(TARGET_LABEL);
        if (idx == -1) return null;

        String chunk = html.substring(idx + TARGET_LABEL.length(),
                Math.min(idx + TARGET_LABEL.length() + 300, html.length()));

        String text = chunk
                .replaceAll("<[^>]+>", "")
                .replace("&nbsp;", " ")
                .replace("&amp;", "&")
                .trim();

        String line = text.split("\\r?\\n")[0].trim();
        return line.isEmpty() ? null : line;
    }

    public void saveStockMarketCapDaily(
            String uuid,
            String source,
            String agentName,
            String createTime,
            String updateTime,
            String customState,
            String status,
            String marketCap) throws SQLException {

        try (Connection conn = DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASS);
             CallableStatement cs = conn.prepareCall(CALL_SAVE)) {

            cs.setString(1, uuid);
            cs.setString(2, source);
            cs.setString(3, agentName);
            cs.setString(4, createTime);
            cs.setString(5, updateTime);
            cs.setString(6, customState);
            cs.setString(7, status);
            cs.setString(8, marketCap);

            cs.execute();
        }
    }
}
