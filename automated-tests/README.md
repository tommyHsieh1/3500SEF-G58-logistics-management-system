# Automated Tests — Logistics Management System

Black-box automated test suite (JUnit 5) for the running web application.
Every write operation is verified **directly in MySQL**, not only by HTTP status,
because the application swallows most backend exceptions into blank pages.

## Scope

Only stable, working features are covered (27 tests):

| Test class | Coverage |
|---|---|
| `PageAvailabilityTest` | Login page + 9 main pages return 200 |
| `AuthenticationTest` | Staff/customer login redirects, wrong password, SQL-injection login, `last_login_at` update, registration (new/duplicate), new account login |
| `CustomerShipmentTest` | Shipment creation persisted as PENDING, list display, Chinese round-trip, per-customer data isolation, empty-list state |
| `WarehouseTest` | Inbound list, receive creates RECEIVED event, invalid number writes nothing, recent-receive display |
| `ExceptionReportTest` | `/exception` creates an OPEN exception record |
| `SigningAndTrackingTest` | Signing persists `signed_by`, tracking summary, not-found/empty handling, SQL-injection safety |

Known broken areas (status machine not advancing, sort/dispatch/forgot-password backends missing, etc.)
are intentionally **out of scope** of this suite.

## Prerequisites

1. The application is deployed and running at `http://localhost:8080`
   (start it with `deploy\start.bat` from the portable deployment).
2. MySQL is running at `127.0.0.1:3306`, database `logistics_db` seeded with `logistics_db.sql`.
3. JDK 17+ and Maven.

## Run

**Easiest (no Maven installation needed):** double-click `run-tests.bat` in this folder.
It uses the portable Maven from the deployment and sets `JAVA_HOME` automatically.

Or from a terminal (plain `mvn` only works if Maven is on your PATH):

```bat
D:\Documents\qwen-agent\t0us7kicda\default\deploy\tools\apache-maven-3.9.16\bin\mvn.cmd -f automated-tests\pom.xml test
```

Optional configuration (system properties):

```bat
mvn test -Dapp.baseUrl=http://localhost:8080 -Ddb.url=jdbc:mysql://127.0.0.1:3306/logistics_db -Ddb.user=root -Ddb.password=root
```

## Notes

- Tests create uniquely-named accounts/shipments (`auto_*` + timestamp), so the suite
  can be re-run any number of times without collisions (regression-friendly).
- Test data stays in the database; re-run `logistics_db.sql` to reset to seed data.
- Surefire reports: `automated-tests/target/surefire-reports/`.
