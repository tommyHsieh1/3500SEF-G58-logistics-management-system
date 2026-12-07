package tests;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;
import static tests.TestSupport.*;

/** T-01 / T-02: page availability. */
class PageAvailabilityTest {

    @Test
    void loginPageLoads() throws Exception {
        Resp r = get("/login.jsp", null);
        assertEquals(200, r.status());
        assertTrue(r.body().contains("name=\"account\""), "login form should render");
    }

    @Test
    void allMainPagesAreReachable() throws Exception {
        String[] pages = {
                "/register.jsp", "/track.jsp", "/forgot-password.jsp",
                "/b/dashboard.jsp", "/b/receive.jsp", "/b/inbound.jsp",
                "/b/sort.jsp", "/b/batch.jsp", "/b/exception.jsp"
        };
        for (String p : pages) {
            assertEquals(200, get(p, null).status(), "page should return 200: " + p);
        }
    }
}
