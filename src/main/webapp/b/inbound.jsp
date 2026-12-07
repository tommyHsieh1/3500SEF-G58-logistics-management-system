<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:import url="/inbound" />
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Inbound list · Logistics System</title>
    <link rel="stylesheet" href="../css/app.css">
    <link rel="icon" href="data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20viewBox='0%200%2032%2032'%3E%3Crect%20width='32'%20height='32'%20rx='7'%20fill='%231b4677'/%3E%3Cpath%20d='M8%2012h9v8H8zM17%2015h4l3%203v2h-7z'%20fill='%23fff'/%3E%3Ccircle%20cx='12'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3Ccircle%20cx='21'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3C/svg%3E">
</head>
<body data-ctx="" data-base="../" data-page="inbound" data-role="B">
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
                <strong>Inbound list</strong>
                    </nav>

            <div class="topbar-right">
                <span class="chip"><span class="dot"></span> Warehouse Centre</span>
                <span class="chip"><span class="clock" data-now>--</span></span>
            </div>
        </header>

        <div class="page">
            <div class="page-head">
    <div>
        <h1>Inbound list</h1>
        <p class="sub">Shipments created by senders arrive in this list. Warehouse staff check the tracking number and piece count, then receive them before sorting.</p>
    </div>
    <div class="actions">
        <a class="btn" href="receive.jsp">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M4 8V5a2 2 0 0 1 2-2h2M18 3h2a2 2 0 0 1 2 2v3M4 16v3a2 2 0 0 0 2 2h2M18 21h2a2 2 0 0 0 2-2v-3"></path>
                <path d="M4 12h16"></path>
            </svg>
            Scan and receive
        </a>
        <a class="btn btn-primary" href="sort.jsp">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M4 6h9M4 12h13M4 18h7"></path><path d="m16 15 3 3-3 3"></path>
            </svg>
            Go to sorting
        </a>
    </div>
</div>

<div class="card" data-selector>
    <div class="card-head" style="gap:16px;flex-wrap:wrap">
        <div class="tabs">
            <a class="is-active" href="inbound.jsp?status=ALL&amp;keyword=">
                All <span class="count">${shipmentCount}</span>
            </a>
            <a class="" href="inbound.jsp?status=PENDING&amp;keyword=">
                Awaiting receipt <span class="count">0</span>
            </a>
            <a class="" href="inbound.jsp?status=RECEIVED&amp;keyword=">
                Received <span class="count">0</span>
            </a>
        </div>

        <form class="toolbar right" method="get" action="/inbound">
            <input type="hidden" name="status" value="ALL">
            <div class="search">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                    <circle cx="11" cy="11" r="7"></circle><path d="m20 20-3.6-3.6"></path>
                </svg>
                <input type="search" name="keyword" value="" placeholder="Search tracking no. / recipient" autocomplete="off">
            </div>
            <button class="btn" type="submit">Search</button>
        </form>
    </div>

    <div class="card-foot" style="border-top:none;border-bottom:1px solid var(--line)">
        <span class="muted small"><strong class="strong">0</strong> records</span>
        <span class="chip no-dot" style="border-style:dashed">Selected <strong data-selected-count>0</strong> items</span>
        <div class="right btn-row">
            <button type="submit" form="bulkReceiveForm" class="btn btn-sm" data-requires-selection onclick="return confirm('Receive all selected shipments?');">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M20 7 9.5 17.5 4 12"></path>
                </svg>
                Receive selected
            </button>
            <a class="btn btn-sm btn-ghost" href="sort.jsp">Add to sorting</a>
        </div>
    </div>

    <form id="bulkReceiveForm" method="post" action="/b/receive">
        <input type="hidden" name="action" value="BULK_RECEIVE">
    </form>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
    <c:choose>
    <c:when test="${not empty tracks}">
    <div class="table-wrap">
                <table class="table">
                    <thead>
                    <tr>
                        <th class="center" style="width:42px">
                            <input type="checkbox" class="cb" data-select-all aria-label="Select all">
                        </th>
                        <th>Tracking no.</th>
                        <th>Sender</th>
                        <th>Recipient</th>
                        <th>Phone</th>
                        <th>Delivery address</th>
                        <th class="center">Pieces</th>
                        <th>Created</th>
                        <th>Status</th>
                        <th class="center" style="width:120px">Note</th>
                    </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="track" items="${tracks}">
                            <tr>
                                <th class="center" style="width:42px">
                                <input type="checkbox" class="cb" data-select aria-label="Select">
                                <td>${track.trackingNumber}</td>
                                <td>${track.senderName}</td>
                                <td>${track.receiverName}</td>
                                <td>${track.receiverPhone}</td>
                                <td>${track.destCity}, ${track.address}</td>
                                <td>${track.pieces}</td>
                                <td>${track.createdAt}</td>
                                <td>${track.status}</td>
                                <td>${track.note}</td>
                            </tr>
                        </c:forEach>
                        </tbody>
                        </table>
                    </div>
                    </c:when>
                    <c:otherwise>
                        <div class="table-wrap">
                                <table class="table">
                        <tbody><tr><td colspan="9" class="center muted small" style="padding:26px">No data yet</td></tr></tbody>
                        </table>
                        </div>
                    </c:otherwise>
                </c:choose>

            <div class="card-foot">
                <span class="muted small">Page <strong class="strong">1</strong> / 1</span>
                <div class="pager">
                    <span class="info">0 records</span><a class="is-disabled" href="inbound.jsp?status=ALL&amp;keyword=&amp;page=0">Previous</a><span class="is-current">1</span><a class="is-disabled" href="inbound.jsp?status=ALL&amp;keyword=&amp;page=2">Next</a></div>
            </div>
        </div>

</div>
</div>
</div>
<div class="toast-stack" aria-live="polite"></div>
<script src="../js/layout.js"></script>
</body>
</html>