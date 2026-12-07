package tests;

import org.junit.jupiter.api.Test;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static tests.TestSupport.*;

/** T-11 .. T-16: customer shipment creation, listing and data isolation. */
class CustomerShipmentTest {

    @Test
    void createShipmentSucceedsAndIsPersisted() throws Exception {
        String cookie = login("test acc 001", "pass123");
        String receiver = unique("AutoRecv");
        String no = createShipment(cookie, receiver);
        assertNotNull(no);
        assertEquals("PENDING", scalar("SELECT status FROM shipment WHERE tracking_no=?", no));
    }

    @Test
    void newShipmentAppearsInMyList() throws Exception {
        String cookie = login("test acc 001", "pass123");
        String no = createShipment(cookie, unique("AutoList"));
        Resp r = get("/a/senderList.jsp", cookie);
        assertEquals(200, r.status());
        assertTrue(r.body().contains(no), "new shipment should be listed");
    }

    @Test
    void chineseContentRoundTripWithoutMojibake() throws Exception {
        String cookie = login("test acc 001", "pass123");
        String receiver = "陳大文" + System.currentTimeMillis();
        Resp r = post("/createcargo", Map.of(
                "receiverName", receiver,
                "receiverPhone", "98765432",
                "destCity", "Sha Tin",
                "address", "沙田測試地址一號",
                "pieces", "1",
                "weightKg", "1.2",
                "note", "中文備註測試"), cookie);
        assertEquals(302, r.status());
        assertEquals("中文備註測試", scalar("SELECT note FROM shipment WHERE receiver_name=?", receiver),
                "DB must store Chinese correctly");
        assertTrue(get("/a/senderList.jsp", cookie).body().contains(receiver),
                "list must display Chinese correctly");
    }

    @Test
    void customer001SeesOnlyOwnShipments() throws Exception {
        String cookie = login("test acc 001", "pass123");
        String body = get("/a/senderList.jsp", cookie).body();
        assertTrue(body.contains("HK202611170002"), "own seed shipment visible");
        assertFalse(body.contains("HK202611170001"), "other customer's shipment must not be visible");
    }

    @Test
    void cus0001SeesOnlyOwnShipments() throws Exception {
        String cookie = login("CUS0001", "cus123");
        String body = get("/a/senderList.jsp", cookie).body();
        assertTrue(body.contains("HK202611170001"), "own seed shipment visible");
        assertFalse(body.contains("HK202611170002"), "other customer's shipment must not be visible");
    }

    @Test
    void newCustomerSeesEmptyList() throws Exception {
        String acc = unique("auto_empty_");
        post("/register", Map.of("account", acc, "password", "Test1234", "role", "supplier"), null);
        String cookie = login(acc, "Test1234");
        Resp r = get("/a/senderList.jsp", cookie);
        assertEquals(200, r.status());
        assertTrue(r.body().contains("No data yet"), "empty state should render");
    }
}
