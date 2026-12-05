# Logistics system · front-end shell (roles A / B + public customer tracking)

A plain HTML + CSS shell, one folder per role. Only two JavaScript files:

- `js/layout.js` — draws the sidebar (and the mobile toggle).
- `js/login.js` — redirects to the workspace that matches the selected role.

Every form submission, lookup, data rendering and status change belongs to the backend.

Open `index.html` in a browser (it redirects to `login.html`), or double-click any `.html`.

---

## 1. Folder layout

```
logisticshtml/
├── index.html            entry point (meta refresh -> login.html)
├── login.html            shared sign-in (role A / B) + customer lookup without sign-in
├── forgot-password.html  shared password reset (three steps, one page)
├── track.html            public tracking + online signature (no sign-in, no sidebar)
├── css/
│   └── app.css           every style (single palette)
├── js/
│   ├── layout.js         sidebar (menu chosen by data-role)
│   └── login.js          redirect after sign-in by role
├── a/                    supplier (role A)
│   ├── senderList.html   my shipments
│   └── createCargo.html  create shipment
└── b/                    transporter (role B)
    ├── dashboard.html    operations dashboard
    ├── inbound.html      inbound list
    ├── receive.html      receive shipment
    ├── sort.html         sorting
    ├── batch.html        batches / dispatch
    └── exception.html    report exception
```

Pages inside `a/` and `b/` carry two attributes on `<body>`: `data-base="../"` (one level up, used to build the shared-page links) and `data-role="A"|"B"` (which menu the sidebar shows).

---

## 2. Pages and roles

| Page | Role | Purpose |
|---|---|---|
| `index.html` | — | Entry point, meta refresh to `login.html` |
| `login.html` | shared | Pick a role (Supplier A / Transporter B) + credentials; below it the **customer lookup without sign-in** |
| `forgot-password.html` | shared | Password reset (all three steps on one page; the backend decides which step to show) |
| `track.html` | customer (no sign-in) | Track by number + signature area |
| `a/senderList.html` | A | My shipments (tab filter, search, paging) |
| `a/createCargo.html` | A | Create shipment form |
| `b/dashboard.html` | B | Dashboard (counts per status, today's workload, open exceptions, active batches) |
| `b/inbound.html` | B | Inbound list (bulk receive) |
| `b/receive.html` | B | Receive shipment (scan / enter number -> confirm) |
| `b/sort.html` | B | Sorting (select shipments -> create batch) |
| `b/batch.html` | B | Batches / dispatch |
| `b/exception.html` | B | Report exception |

The sidebar swaps menus from `<body data-role="A">` (defaults to B); `<body data-page="...">` decides which item is highlighted.
To change the brand, the account shown at the bottom, or the login page name, edit the constants at the top of `js/layout.js` (`BRAND` / `BRAND_SUB` / `ACCOUNT_A` / `ACCOUNT_B` / `LOGIN_PAGE` / `SETTINGS_PAGE`).

---

## 3. Redirect after sign-in

The form in `login.html` is `POST /login` with `role` (`A` / `B`), `account` and `password`.

For now `js/login.js` performs the demo redirect:

| Role | Redirect target |
|---|---|
| Supplier (A) | `a/senderList.html` |
| Transporter (B) | `b/dashboard.html` |

Demo accounts (they only feed the account placeholder, nothing is validated):

| Role | Account |
|---|---|
| Supplier (A) | `test acc 001` |
| Transporter (B) | `test acc 002` |

To hand the redirect to the backend, either delete the `<script src="js/login.js">` line or add `data-demo-redirect="off"` to the form — then the POST reaches `/login` and the backend answers with a 302.

---

## 4. Screenshots

Everything below is captured from this folder as-is (empty states, no fake data):

| File | Page |
|---|---|
| `docs/screenshots/01-login.png` | `login.html` |
| `docs/screenshots/02-dashboard.png` | `b/dashboard.html` |
| `docs/screenshots/03-inbound.png` | `b/inbound.html` |
| `docs/screenshots/04-sort.png` | `b/sort.html` |
| `docs/screenshots/05-track.png` | `track.html` |
| `docs/screenshots/06-my-shipments.png` | `a/senderList.html` |
| `docs/screenshots/07-create-shipment.png` | `a/createCargo.html` |
| `docs/screenshots/08-batches.png` | `b/batch.html` |
| `docs/screenshots/09-exception.png` | `b/exception.html` |
| `docs/screenshots/10-forgot-password.png` | `forgot-password.html` |
| `docs/screenshots/11-mobile-dashboard.png` | mobile drawer (390 px) |

---

## 5. Theme colours

| Purpose | Variable | Value |
|---|---|---|
| Primary (buttons, links, accents) | `--brand` | `#1b4677` |
| Primary dark (hover) | `--brand-600` | `#14375f` |
| Primary tint | `--brand-soft` | `#e8eff8` |
| Sidebar background | `--sidebar` | `#0f2c52` |
| Workspace background | `--bg` | `#eef2f7` |
| Card header | — | `#f2f6fb` |

---

## 6. Tracking number format

- Format: `HK + 10 digits` (e.g. `HK202611170001`); the rule is described as "HK + date + sequence".
- Delivery area dropdown: Hong Kong Island (Central, Causeway Bay, North Point, Aberdeen) / Kowloon (Tsim Sha Tsui, Mong Kok, Sham Shui Po, Kwun Tong, Kowloon City) / New Territories (Tsuen Wan, Sha Tin, Tuen Mun, Yuen Long, Tai Po, Tseung Kwan O) / Outlying Islands (Tung Chung, other).

---

## 7. Form contract (if needed)

| Page | Method | Action | Fields |
|---|---|---|---|
| login | POST | `/login` | `role` (`A` / `B`), `account`, `password` |
| login (customer lookup) | GET | `track.html` | `no` |
| track lookup | GET | `/track` | `no` |
| track signature | POST | `/track/receive` | `trackingNo`, `receiver`, `note` |
| forgot-password | POST | `/forgot-password` | `step` (`request` / `verify` / `reset`), `account`, `smsCode`, `code`, `newPassword`, `confirmPassword` |
| senderList search | GET | `/cargo` | `status`, `keyword` |
| createCargo | POST | `/cargo/create` | `receiverName`, `receiverPhone`, `destCity`, `address`, `pieces`, `weightKg`, `note` |
| inbound search | GET | `inbound.html` -> change to `/b/inbound` | `status`, `keyword` |
| inbound bulk receive | POST | `/b/receive` | `action=BULK_RECEIVE`, `trackingNos[]` |
| receive scan | GET | `receive.html` -> change to `/b/receive` | `no` |
| receive confirm | POST | `/b/receive` | `action=RECEIVE_ONE`, `trackingNo`, `packageOk`, `note` |
| sort create batch | POST | `/b/sort` | `action=CREATE_BATCH`, `batchNo`, `area`, `driverName`, `vehicleNo`, `plannedDepartAt`, `note`, `trackingNos[]` |
| batch dispatch | POST | `/b/batch/dispatch` | `batchNo` |
| exception | POST | `/b/exception` (multipart) | `action=CREATE`, `trackingNo`, `type`, `stage`, `receiver`, `description`, `resolution`, `photo` |

The search / scan forms on the list pages currently point at their own file name (`inbound.html`, `receive.html`) so they still work when opened locally; **when wiring the backend, change those two actions to `/b/inbound` and `/b/receive`**.

---

## 8. Left for the backend

1. Sign-in validation and redirect (see section 3; to hand it over completely, disable `js/login.js`).
2. Table rows: `tbody` holds a single "No data" row for now; the backend renders one `<tr>` per record.
3. Status badge classes: `badge-pending` / `badge-received` / `badge-sorted` / `badge-transit` / `badge-delivered` / `badge-exception` / `badge-closed`.
4. The dispatch form on the batch page lives inside a table row (`b/batch.html` has a commented example); the sorting page's checkboxes (`data-row-select`) are rendered by the backend too.
5. The clock `<span data-now>` shows `--` until the backend supplies the time.
6. Pagers, tab counters, `.count` and the dashboard figures are all `0` placeholders.
7. Permissions: `data-role` only changes the menu — pages do not guard themselves (typing `b/dashboard.html` still opens), so enforce the session check and 302 on the backend.
8. The status card on the tracking page is an empty state (`.empty`); the backend should render the shipment summary and timeline as shown in the comment inside `track.html`.
