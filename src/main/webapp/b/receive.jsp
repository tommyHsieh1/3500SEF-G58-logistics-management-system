<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:import url="/showreceive" />
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Receive shipment · Logistics System</title>
    <link rel="stylesheet" href="../css/app.css">
    <link rel="icon" href="data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20viewBox='0%200%2032%2032'%3E%3Crect%20width='32'%20height='32'%20rx='7'%20fill='%231b4677'/%3E%3Cpath%20d='M8%2012h9v8H8zM17%2015h4l3%203v2h-7z'%20fill='%23fff'/%3E%3Ccircle%20cx='12'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3Ccircle%20cx='21'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3C/svg%3E">
</head>
<body data-ctx="" data-base="../" data-page="receive" data-role="B">
<div class="shell">
    <aside class="sidebar" data-sidebar></aside>
<div class="main">
        <header class="topbar">
            <button class="btn btn-sm menu-btn" type="button" data-nav-toggle aria-label="Open navigation">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                    <path d="M4 6h16M4 12h16M4 18h16"></path>
                </svg>
            </button>

            <nav class="crumbs" aria-label="Breadcrumb">
                <a href="dashboard.jsp">Warehouse Console</a>
                <span class="sep">/</span>
                <strong>Receive shipment</strong>
                    </nav>

            <div class="topbar-right">
                <span class="chip"><span class="dot"></span> Warehouse Centre</span>
                <span class="chip"><span class="clock" data-now>--</span></span>
            </div>
        </header>

        <div class="page">
            <div class="page-head">
    <div>
        <h1>Receive shipment</h1>
        <p class="sub">Scan or type the tracking number, check the recipient and piece count, then confirm. The status changes from "Awaiting receipt" to "Received".</p>
    </div>
    <div class="actions">
        <a class="btn" href="inbound.jsp">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M4 6h16M4 12h16M4 18h10"></path>
            </svg>
            Open inbound list
        </a>
    </div>
</div>

<section class="scan-card">
    <h2>
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
            <path d="M4 8V5a2 2 0 0 1 2-2h2M18 3h2a2 2 0 0 1 2 2v3M4 16v3a2 2 0 0 0 2 2h2M18 21h2a2 2 0 0 0 2-2v-3"></path>
            <path d="M7 12h10"></path>
        </svg>
        Scan or type a tracking number
    </h2>
    <p>The cursor is already here: scan the barcode, or type the number and press Enter. Supported format: <span class="mono">HK + 10 digits</span></p>

    <form class="scan-form" id="scanForm" method="get" action="/track" autocomplete="off">
        <div class="scan-input-wrap">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">
                <path d="M3 7V5a2 2 0 0 1 2-2h2M17 3h2a2 2 0 0 1 2 2v2M21 17v2a2 2 0 0 1-2 2h-2M7 21H5a2 2 0 0 1-2-2v-2"></path>
                <path d="M7.5 8v8M10.5 8v8M14 8v8M17 8v8"></path>
            </svg>
            <input id="scanInput" name="no" type="text" inputmode="text" spellcheck="false" placeholder="e.g. HK20261117001" aria-label="Tracking no.">
        </div>
        <button class="btn btn-primary" type="submit">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                <circle cx="11" cy="11" r="7"></circle><path d="m20 20-3.6-3.6"></path>
            </svg>
            Look up shipment
        </button>
    </form>

    <div class="hint-row">
        <span><kbd>Enter</kbd> Look up</span>
        <span><kbd>F2</kbd> Clear and rescan</span>
        <span>Before confirming: tracking number matches, piece count matches, carton undamaged</span>
    </div>
</section>

<div class="grid-2">
    <div>
        <div id="lookupResult">
            <div class="card">
    <div class="card-head">
        <h2>Receive shipment</h2>
        <span class="hint">The backend loads the shipment once you scan or type a tracking number</span>
    </div>
    <form method="post" action="/receive" data-validate>
        <div class="card-body">
            <input type="hidden" name="action" value="RECEIVE_ONE">
            <div class="form-grid">
                <div class="field span-2">
                    <label for="trackingNoInput">Tracking no. <span class="req">*</span></label>
                    <input class="input mono" id="trackingNoInput" name="trackingNo" required maxlength="32" autocomplete="off" placeholder="e.g. HK202611170001">
                </div>
                <div class="field span-2">
                    <label class="check">
                        <input type="checkbox" name="packageOk" value="1" checked>
                        <span>Carton intact, labels and piece count checked</span>
                    </label>
                </div>
                <div class="field span-2">
                    <label for="receiveNote">Notes</label>
                    <input class="input" id="receiveNote" name="note" maxlength="200" placeholder="Optional, e.g. slight dent on the carton">
                </div>
            </div>
        </div>
        <div class="card-foot">
            <button class="btn btn-primary" type="submit">Confirm receipt</button>
            <span class="muted small">Submitting moves the shipment from "Awaiting receipt" to "Received"</span>
        </div>
    </form>
</div></div>

        </div>
    <c:choose>
    <c:when test="${not empty receives}">
    <div>
        <div class="card">
            <div class="card-head">
                <h2>Recently received</h2>
                <span class="hint">Today</span>
                <div class="right">
                    <a class="btn btn-sm btn-ghost" href="inbound.jsp?status=RECEIVED">All</a>
                </div>
            </div>

            <div class="card-body tight">
                <div class="table-wrap">
                <table class="table">
                    <thead>
                    <tr>
                        <th>Tracking no.</th>
                        <th>Last even</th>
                        <th>Status</th>
                        <th class="center" style="width:120px">Note</th>
                    </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="receive" items="${receives}">
                            <tr>
                                <td>${receive.trackingNo}</td>
                                <td>${receive.eventAt}</td>
                                <td>${receive.status}</td>
                                <td>${receive.remark}</td>
                            </tr>
                        </c:forEach>
                        </tbody>
                        </table>
                    </div>
                    </div>
                    </div>
                    </c:when>
                    <c:otherwise>
                        <div class="card-body tight">
                            <div class="table-wrap">
                            <table class="table">
                            <tbody>
                            <tr><td colspan="4" class="center muted small" style="padding:26px">No data yet</td></tr></tbody>
                        </table>
                    </div>
                    </div>
                </div>
                    </c:otherwise>
            </c:choose>

        <div class="card">
            <div class="card-head"><h2>Receiving checklist</h2></div>
            <div class="card-body">
                <ul class="timeline">
                    <li class="is-done">
                        <div class="t-title">Check the tracking number</div>
                        <div class="t-time">Scan result matches the physical label</div>
                    </li>
                    <li class="is-done">
                        <div class="t-title">Count the pieces</div>
                        <div class="t-time">Physical count matches the system</div>
                    </li>
                    <li class="is-current">
                        <div class="t-title">Inspect the packaging</div>
                        <div class="t-time">No damage, leakage or signs of re-sealing</div>
                    </li>
                    <li>
                        <div class="t-title">Exception handling</div>
                        <div class="t-time">Report anything unusual first, then decide whether to receive</div>
                    </li>
                </ul>
            </div>
        </div>
    </div>
</div>

</div>
</div>
</div>
<div class="toast-stack" aria-live="polite"></div>
<script src="../js/layout.js"></script>
</body>
</html>