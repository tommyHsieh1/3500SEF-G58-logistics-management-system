package tests;

import org.junit.jupiter.api.Test;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static tests.TestSupport.*;

/** T-21: exception reporting (new /exception backend). */
class ExceptionReportTest {

    @Test
    void exceptionReportCreatesOpenRecord() throws Exception {
        String staff = login("test acc 002", "pass123");
        String desc = unique("Auto damage report ");
        Resp r = post("/exception", Map.of(
                "trackingNo", "HK202611170003",
                "type", "DAMAGED",
                "stage", "RECEIVE",
                "description", desc,
                "resolution", "REPACK"), staff);
        assertEquals(302, r.status());
        assertEquals("/b/exception.jsp", r.location());
        assertEquals("OPEN", scalar("SELECT status FROM exception_record WHERE description=?", desc));
        assertEquals("DAMAGED", scalar("SELECT type FROM exception_record WHERE description=?", desc));
    }
}
