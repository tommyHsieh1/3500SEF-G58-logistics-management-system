package tests;

import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Map;
import java.util.StringJoiner;

/**
 * Shared helpers for the automated test suite.
 *
 * HTTP: JDK HttpClient, redirects NOT followed so that 302 targets can be asserted.
 * DB:   JDBC with parameterized queries; every write test asserts the actual row.
 *
 * Configuration (system properties, all optional):
 *   app.baseUrl  default http://localhost:8080
 *   db.url       default jdbc:mysql://127.0.0.1:3306/logistics_db
 *   db.user      default root
 *   db.password  default root
 */
public final class TestSupport {

    public static final String BASE = System.getProperty("app.baseUrl", "http://localhost:8080");
    private static final String DB_URL = System.getProperty("db.url",
            "jdbc:mysql://127.0.0.1:3306/logistics_db?useSSL=false&allowPublicKeyRetrieval=true"
            + "&serverTimezone=UTC&useUnicode=true&characterEncoding=UTF-8");
    private static final String DB_USER = System.getProperty("db.user", "root");
    private static final String DB_PASSWORD = System.getProperty("db.password", "root");

    private static final HttpClient CLIENT = HttpClient.newBuilder()
            .followRedirects(HttpClient.Redirect.NEVER)
            .build();

    private TestSupport() {}

    public record Resp(int status, String body, String location, String cookie) {}

    public static Resp get(String path, String cookie) throws Exception {
        HttpRequest.Builder b = HttpRequest.newBuilder(URI.create(BASE + path)).GET();
        if (cookie != null) b.header("Cookie", cookie);
        return send(b.build());
    }

    public static Resp post(String path, Map<String, String> form, String cookie) throws Exception {
        StringJoiner sj = new StringJoiner("&");
        for (Map.Entry<String, String> e : form.entrySet()) {
            sj.add(URLEncoder.encode(e.getKey(), StandardCharsets.UTF_8) + "="
                    + URLEncoder.encode(e.getValue(), StandardCharsets.UTF_8));
        }
        HttpRequest.Builder b = HttpRequest.newBuilder(URI.create(BASE + path))
                .header("Content-Type", "application/x-www-form-urlencoded; charset=UTF-8")
                .POST(HttpRequest.BodyPublishers.ofString(sj.toString(), StandardCharsets.UTF_8));
        if (cookie != null) b.header("Cookie", cookie);
        return send(b.build());
    }

    private static Resp send(HttpRequest req) throws Exception {
        HttpResponse<String> r = CLIENT.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        String cookie = r.headers().firstValue("Set-Cookie")
                .map(v -> v.split(";", 2)[0]).orElse(null);
        String location = r.headers().firstValue("Location").orElse(null);
        return new Resp(r.statusCode(), r.body(), location, cookie);
    }

    /** Logs in and returns the session cookie. */
    public static String login(String account, String password) throws Exception {
        return post("/login", Map.of("account", account, "password", password), null).cookie();
    }

    /** Returns the first column of the first row, or null when no row matches. */
    public static String scalar(String sql, String... params) throws Exception {
        try (Connection c = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
             PreparedStatement ps = c.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) ps.setString(i + 1, params[i]);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getString(1) : null;
            }
        }
    }

    /** Unique suffix so the suite can be re-run without data collisions. */
    public static String unique(String prefix) {
        return prefix + System.currentTimeMillis();
    }

    /** Creates a shipment as the given customer and returns its tracking number (from DB). */
    public static String createShipment(String customerCookie, String receiverName) throws Exception {
        Resp r = post("/createcargo", Map.of(
                "receiverName", receiverName,
                "receiverPhone", "91234567",
                "destCity", "Mong Kok",
                "address", "Flat 1, 10/F, 1 Test Street, Mong Kok",
                "pieces", "1",
                "weightKg", "1.5",
                "note", "automated test"), customerCookie);
        if (r.status() != 302) throw new IllegalStateException("createcargo failed: HTTP " + r.status());
        String no = scalar("SELECT tracking_no FROM shipment WHERE receiver_name=?", receiverName);
        if (no == null) throw new IllegalStateException("shipment not found in DB: " + receiverName);
        return no;
    }
}
