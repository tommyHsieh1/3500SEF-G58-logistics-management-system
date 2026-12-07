<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:import url="/senderlist" />
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>My shipments · Logistics System</title>
    <link rel="stylesheet" href="../css/app.css">
    <link rel="icon" href="data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20viewBox='0%200%2032%2032'%3E%3Crect%20width='32'%20height='32'%20rx='7'%20fill='%231b4677'/%3E%3Cpath%20d='M8%2012h9v8H8zM17%2015h4l3%203v2h-7z'%20fill='%23fff'/%3E%3Ccircle%20cx='12'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3Ccircle%20cx='21'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3C/svg%3E">
</head>
<body data-ctx="" data-base="../" data-page="senderList" data-role="A">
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
                <a href="/senderlist">Supplier Console</a>
                <span class="sep">/</span>
                <strong>My shipments</strong>
            </nav>

            <div class="topbar-right">
                <span class="chip"><span class="dot"></span> Supplier</span>
                <span class="chip"><span class="clock" data-now>--</span></span>
            </div>
        </header>

        <div class="page">
            <div class="page-head">
                <div>
                    <h1>My shipments</h1>
                </div>
                <div class="actions">
                    <a class="btn" href="../track.jsp">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <circle cx="11" cy="11" r="6.5"></circle><path d="m16 16 4.5 4.5"></path>
                        </svg>
                        Public tracking
                    </a>
                    <a class="btn btn-primary" href="createCargo.jsp">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M12 5v14M5 12h14"></path>
                        </svg>
                        New shipment
                    </a>
                </div>
            </div>
            <div class="card">
                <div class="card-head" style="gap:16px;flex-wrap:wrap">
                    <div class="tabs">
                        <a class="is-active" href="/senderlist">
                            All <span class="count">${shipmentCount}</span>
                        </a>
                        <a href="/senderlist?status=PENDING">
                            Awaiting receipt <span class="count">0</span>
                        </a>
                        <a href="/senderlist?status=IN_TRANSIT">
                            Out for delivery <span class="count">0</span>
                        </a>
                        <a href="/senderlist?status=DELIVERED">
                            Delivered <span class="count">0</span>
                        </a>
                    </div>
                    <div class="right">
                        <form class="search" method="get" action="/senderlist">
                            <input type="hidden" name="status" value="ALL">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <circle cx="11" cy="11" r="6.5"></circle><path d="m16 16 4.5 4.5"></path>
                            </svg>
                            <input type="search" name="keyword" placeholder="Search tracking no. / recipient" aria-label="Search shipments">
                            <button class="btn btn-sm btn-primary" type="submit">Search</button>
                        </form>
                    </div>
                </div>
            <%@ taglib prefix="c" uri="jakarta.tags.core" %>
                <c:choose>
                    <c:when test="${not empty shipments}">
                        <div class="table-wrap">
                            <table class="table" href="/senderlist">
                                <thead>
                                    <tr>
                                        <th>Tracking no.</th>
                                        <th>Recipient</th>
                                        <th>Phone</th>
                                        <th>Delivery address</th>
                                        <th class="center">Pieces</th>
                                        <th>Created</th>
                                        <th>Status</th>
                                        <th class="center">Note</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="shipment" items="${shipments}">
                                    <tr>
                                        <td>${shipment.trackingNumber}</td>
                                        <td>${shipment.receiverName}</td>
                                        <td>${shipment.receiverPhone}</td>
                                        <td>${shipment.destCity}, ${shipment.address}</td>
                                        <td>${shipment.pieces}</td>
                                        <td>${shipment.createdAt}</td>
                                        <td>${shipment.status}</td>
                                        <td>${shipment.note}</td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                            </table>
                        </div>
                    </c:when>
                            <c:otherwise>
                            <div class="card">
                                <div class="table-wrap">
                                    <table class="table" href="/senderlist">
                                        <tbody>
                                        <tr>
                                            <td colspan="7" class="center muted small" style="padding:26px">No data yet</td>
                                        </tr>
                                        </tbody>
                                    </table>
                                    </div>
                            </c:otherwise>
                </c:choose>

                <div class="card-foot">
                    <div class="pager">
                        <span class="info">0 records</span>
                        <span class="btn btn-sm is-disabled">Previous</span>
                        <span class="btn btn-sm is-current">1</span>
                        <span class="btn btn-sm is-disabled">Next</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
<script src="../js/layout.js"></script>
</body>
</html>
