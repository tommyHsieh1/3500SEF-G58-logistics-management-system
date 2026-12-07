package tests;

import org.junit.jupiter.api.Test;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static tests.TestSupport.*;

/** T-03 .. T-10: authentication and registration. */
class AuthenticationTest {

    @Test
    void staffLoginRedirectsToDashboard() throws Exception {
        Resp r = post("/login", Map.of("account", "test acc 002", "password", "pass123"), null);
        assertEquals(302, r.status());
        assertEquals("/b/dashboard.jsp", r.location());
    }

    @Test
    void customerLoginRedirectsToSenderList() throws Exception {
        Resp r = post("/login", Map.of("account", "test acc 001", "password", "pass123"), null);
        assertEquals(302, r.status());
        assertEquals("/a/senderList.jsp", r.location());
    }

    @Test
    void wrongPasswordIsRejected() throws Exception {
        Resp r = post("/login", Map.of("account", "test acc 001", "password", "wrongpass"), null);
        assertNull(r.location(), "must not redirect into the app");
        assertTrue(r.body().contains("name=\"account\""), "should stay on the login page");
    }

    @Test
    void sqlInjectionLoginIsRejected() throws Exception {
        Resp r = post("/login", Map.of("account", "' OR '1'='1' --", "password", "x"), null);
        assertNull(r.location(), "injection must not authenticate");
        assertTrue(r.body().contains("name=\"account\""));
    }

    @Test
    void lastLoginTimestampIsUpdated() throws Exception {
        login("test acc 001", "pass123");
        String age = scalar("SELECT TIMESTAMPDIFF(SECOND, last_login_at, NOW()) FROM user WHERE UserName=?",
                "test acc 001");
        assertNotNull(age);
        assertTrue(Integer.parseInt(age) <= 10, "last_login_at should be just now, age=" + age + "s");
    }

    @Test
    void registerNewCustomerSucceeds() throws Exception {
        String acc = unique("auto_cust_");
        Resp r = post("/register", Map.of("account", acc, "password", "Test1234", "role", "supplier"), null);
        assertEquals(302, r.status());
        assertEquals("/login.jsp", r.location());
        assertEquals("supplier", scalar("SELECT user_type FROM user WHERE UserName=?", acc));
        assertNotNull(scalar("SELECT supplier_id FROM supplier s JOIN user u ON s.user_id=u.user_id WHERE u.UserName=?", acc),
                "supplier profile row should exist");
    }

    @Test
    void newlyRegisteredAccountCanLogin() throws Exception {
        String acc = unique("auto_login_");
        post("/register", Map.of("account", acc, "password", "Test1234", "role", "supplier"), null);
        Resp r = post("/login", Map.of("account", acc, "password", "Test1234"), null);
        assertEquals(302, r.status());
        assertEquals("/a/senderList.jsp", r.location());
    }

    @Test
    void duplicateRegistrationIsRejected() throws Exception {
        Resp r = post("/register", Map.of("account", "test acc 001", "password", "abc123", "role", "supplier"), null);
        assertTrue(r.body().contains("Username already exists"), "duplicate warning should be shown");
        assertEquals("1", scalar("SELECT COUNT(*) FROM user WHERE UserName=?", "test acc 001"),
                "no duplicate row may be created");
    }
}
