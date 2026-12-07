package tests;

import org.junit.jupiter.api.Test;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static tests.TestSupport.*;

/** T-17 .. T-20: staff inbound list and receiving. */
class WarehouseTest {

    @Test
    void inboundListShowsSeedShipments() throws Exception {
        String staff = login("test acc 002", "pass123");
        String body = get("/b/inbound.jsp", staff).body();
        assertTrue(body.contains("HK202611170001"));
        assertTrue(body.contains("HK202611170005"));
    }

    @Test
    void receiveCreatesReceivedEventInDb() throws Exception {
        String customer = login("test acc 001", "pass123");
        String no = createShipment(customer, unique("AutoRcv"));
        String staff = login("test acc 002", "pass123");
        Resp r = post("/receive", Map.of("trackingNo", no, "note", "automated receive"), staff);
        assertEquals(302, r.status());
        assertEquals("/b/receive.jsp", r.location());
        assertEquals("RECEIVED", scalar(
                "SELECT status FROM shipment_event WHERE tracking_no=? ORDER BY event_id DESC LIMIT 1", no));
    }

    @Test
    void invalidTrackingNumberCreatesNoEvent() throws Exception {
        String staff = login("test acc 002", "pass123");
        post("/receive", Map.of("trackingNo", "HK000000000000", "note", "x"), staff);
        assertEquals("0", scalar("SELECT COUNT(*) FROM shipment_event WHERE tracking_no=?", "HK000000000000"),
                "no dirty event row may be written");
    }

    @Test
    void receiveListShowsRecentEvent() throws Exception {
        String customer = login("test acc 001", "pass123");
        String no = createShipment(customer, unique("AutoRcvList"));
        String staff = login("test acc 002", "pass123");
        String remark = unique("auto-recv-");
        post("/receive", Map.of("trackingNo", no, "note", remark), staff);
        assertTrue(get("/b/receive.jsp", staff).body().contains(remark),
                "recently-received table should show the new event");
    }
}
