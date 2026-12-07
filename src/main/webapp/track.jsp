<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Track shipment · Logistics System</title>
    <link rel="stylesheet" href="css/app.css">
    <link rel="icon" href="data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20viewBox='0%200%2032%2032'%3E%3Crect%20width='32'%20height='32'%20rx='7'%20fill='%231b4677'/%3E%3Cpath%20d='M8%2012h9v8H8zM17%2015h4l3%203v2h-7z'%20fill='%23fff'/%3E%3Ccircle%20cx='12'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3Ccircle%20cx='21'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3C/svg%3E">
</head>
<body data-ctx="" data-page="track">
<div class="public-wrap">
    <div class="main">

        <header class="topbar">
            <a class="public-brand" href="login.jsp">
                <span class="brand-mark">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M3 9.5 12 4l9 5.5v9L12 21l-9-2.5v-9Z"></path>
                        <path d="M3 9.5 12 15l9-5.5M12 15v6"></path>
                    </svg>
                </span>
                <span>
                    <strong>WMS CONSOLE</strong>
                </span>
            </a>

            <nav class="crumbs" aria-label="Breadcrumb">
                <a href="login.jsp">Home</a>
                <span class="sep">/</span>
                <strong>Track shipment</strong>
            </nav>

            <div class="topbar-right">
                <span class="chip"><span class="dot"></span> Public tracking · no sign-in</span>
                <a class="btn btn-sm" href="login.jsp">Staff sign in</a>
            </div>
        </header>

        <div class="page">

            <div class="page-head">
                <div>
                    <h1>Track shipment</h1>
                    <p class="sub">No sign-in needed. Enter a tracking number to see the current status and timeline; once delivered you can sign for it below.</p>
                </div>
            </div>

            <!-- 1. Lookup -->
            <div class="card mb-16">
                <div class="card-head">
                    <h2>
                        <svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-3px;margin-right:6px">
                            <circle cx="11" cy="11" r="6.5"></circle><path d="m16 16 4.5 4.5"></path>
                        </svg>
                        Enter a tracking number
                    </h2>
                    <span class="hint">Format is defined by the backend, e.g. HK + 10 digits</span>
                </div>
                <div class="card-body">
                    <!-- Backend: GET /track?no=<tracking no.> → render this page with the result -->
                    <form class="scan-form" method="get" action="/track" data-validate>
                        <div class="scan-input-wrap">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M4 8V6a2 2 0 0 1 2-2h2M18 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M6 20H4a2 2 0 0 1-2-2v-2"></path>
                                <path d="M7 12h10"></path>
                            </svg>
                            <input class="input" id="trackNo" name="no" type="text" required
                                   placeholder="Enter a tracking number, e.g. HK202611170001"
                                   aria-label="Tracking no." autocomplete="off" autofocus>
                        </div>
                        <button class="btn btn-primary" type="submit">Search</button>
                    </form>
                </div>
            </div>

            <!-- 2. Lookup result -->
            <div class="card mb-16">
                <div class="card-head">
                    <h2>Delivery status</h2>
                    <div class="right">
                        <span class="badge badge-pending">Awaiting receipt</span>
                        <span class="badge badge-transit">Out for delivery</span>
                        <span class="badge badge-delivered">Delivered</span>
                    </div>
                </div>
                <div class="card-body">
                    <!-- Backend: when the shipment is found, replace the body with the summary and timeline -->
                    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
                    <c:choose>
                    <c:when test="${not empty tracking_no}">
                        <div class="result">
                            <table class="table">
                                <thead>
                                <tr>
                                    <th>Tracking No</th>
                                    <th>Status</th>
                                    <th>weight_kg</th>
                                    <th>pieces</th>
                                    <th>Ship Date</th>
                                    <th>Delivery date</th>
                                    <th>received_at</th>
                                    <th>sender_name</th>
                                    <th>signed by</th>
                                    <th>sign_note</th>
                                </tr>
                                </thead>
                                <tbody>
                                    <td>${tracking_no}</td>>
                                    <td>${status}</td>
                                    <td>${weightKg}</td>
                                    <td>${pieces}</td>
                                    <td>${shipDate}</td>
                                    <td>${deliveryDate}</td>
                                    <td>${receivedAt}</td>
                                    <td>${senderName}</td>
                                    <td>${signedBy}</td>
                                    <td>${signNote}</td>
                                </tbody>
                            </table>
                        </div>
                    </c:when>
                    <c:when test="${not empty msg}">
                        <p style="color:red">${msg}</p>
                    </c:when>
                    <c:when test="${empty tracking_no}">
                        <div class="empty">
                        <div class="icon">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M4 7h16v13H4z"></path><path d="M4 7 6.5 4h11L20 7"></path><path d="M9.5 12h5"></path>
                            </svg>
                        </div>
                        <p><strong>Nothing looked up yet</strong></p>
                        <p class="muted small">Once you look up a number, the summary (recipient, pieces, current status) and the delivery timeline appear here.</p>
                    </div>
                    </c:when>
                    </c:choose>


                    <!--
                        Backend output example (replace the .empty block above with this):
                        <div class="kv"> … tracking no. / recipient / pieces / current status … </div>
                        <ol class="timeline">
                            <li class="is-done"><div class="t-time">2026-11-17 09:12</div><div class="t-title">Received</div><div class="muted small">Tsuen Wan hub</div></li>
                            <li class="is-current"><div class="t-time">2026-11-17 15:40</div><div class="t-title">Out for delivery</div><div class="muted small">Batch B20261117-01</div></li>
                        </ol>
                    -->
                </div>
            </div>

            <!-- 3. Sign for delivery -->
            <div class="card">
                <div class="card-head">
                    <h2>Received it? Sign online</h2>
                </div>
                <div class="card-body">
                    <!-- Backend: POST /track/receive -->
                    <form method="post" action="/signed" data-validate>
                        <div class="form-grid">
                            <div class="field">
                                <label for="signNo">Tracking no. <span class="req">*</span></label>
                                <input class="input" id="signNo" name="trackingNo" type="text" required placeholder="e.g. HK202611170001">
                            </div>
                            <div class="field">
                                <label for="signBy">Signed by <span class="req">*</span></label>
                                <input class="input" id="signBy" name="receiver" type="text" required placeholder="Enter the name of the person signing">
                            </div>
                            <div class="field">
                                <label for="signNote">Notes</label>
                                <input class="input" id="signNote" name="note" type="text" placeholder="Optional, e.g. left with the building manager, carton intact">
                            </div>
                        </div>
                        <div class="form-actions">
                            <button class="btn btn-primary" type="submit">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <path d="m5 13 4 4L19 7"></path>
                                </svg>
                                Enter shipment and sign
                            </button>
                            <span class="muted small">If something is damaged or missing, ask customer service to log an exception instead.</span>
                        </div>
                    </form>
                </div>
            </div>

        </div>
    </div>
</div>
</body>
</html>
