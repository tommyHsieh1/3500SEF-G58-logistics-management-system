package tests;

import org.junit.jupiter.api.Test;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static tests.TestSupport.*;

/** T-22 .. T-27: signing and public tracking. */
class SigningAndTrackingTest {

    @Test
    void signingSavesReceiverInfoInDb() throws Exception {
        String receiver = unique("Auto Signer ");
        Resp r = post("/signed", Map.of(
                "trackingNo", "HK202611170002",
                "receiver", receiver,
                "note", "automated signing"), null);
        assertEquals(302, r.status());
        assertEquals(receiver, scalar("SELECT signed_by FROM shipment WHERE tracking_no=?", "HK202611170002"));
    }

    @Test
    void trackShowsSignerAfterSigning() throws Exception {
        String receiver = unique("Auto TrackSigner ");
        post("/signed", Map.of("trackingNo", "HK202611170002", "receiver", receiver, "note", "x"), null);
        Resp r = get("/track?no=HK202611170002", null);
        assertEquals(200, r.status());
        assertTrue(r.body().contains(receiver), "tracking page should show the signer");
    }

    @Test
    void trackValidShipmentShowsDeliveredSummary() throws Exception {
        Resp r = get("/track?no=HK202611170001", null);
        assertEquals(200, r.status());
        assertTrue(r.body().contains("DELIVERED"));
        assertTrue(r.body().contains("Tai Man Chan"));
    }

    @Test
    void trackUnknownNumberShowsNotFoundMessage() throws Exception {
        Resp r = get("/track?no=HK999999999999", null);
        assertEquals(200, r.status());
        assertTrue(r.body().contains("Tracking Number Not Found"));
    }

    @Test
    void trackEmptyNumberIsHandledGracefully() throws Exception {
        Resp r = get("/track?no=", null);
        assertEquals(200, r.status());
        assertTrue(r.body().contains("Tracking Number Not Found"));
    }

    @Test
    void trackSqlInjectionIsSafe() throws Exception {
        String payload = URLEncoder.encode("' OR 1=1--", StandardCharsets.UTF_8);
        Resp r = get("/track?no=" + payload, null);
        assertEquals(200, r.status());
        assertTrue(r.body().contains("Tracking Number Not Found"),
                "injection must be treated as a plain (unknown) number");
    }
}
