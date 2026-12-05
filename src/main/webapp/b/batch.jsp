<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Batches / Dispatch · Logistics System</title>
    <link rel="stylesheet" href="../css/app.css">
    <link rel="icon" href="data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20viewBox='0%200%2032%2032'%3E%3Crect%20width='32'%20height='32'%20rx='7'%20fill='%231b4677'/%3E%3Cpath%20d='M8%2012h9v8H8zM17%2015h4l3%203v2h-7z'%20fill='%23fff'/%3E%3Ccircle%20cx='12'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3Ccircle%20cx='21'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3C/svg%3E">
</head>
<body data-ctx="" data-base="../" data-page="batch" data-role="B">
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
                <a href="batch.jsp">Batches and dispatch</a>
                        <span class="sep">/</span>
                        <strong>Batches / Dispatch</strong>
                    </nav>

            <div class="topbar-right">
                <span class="chip"><span class="dot"></span> Warehouse Centre</span>
                <span class="chip"><span class="clock" data-now>--</span></span>
            </div>
        </header>

        <div class="page">
            <div class="page-head">
    <div>
        <h1>Batches / Dispatch</h1>
        <p class="sub">A new batch starts as "Awaiting dispatch". Check the driver and the shipments, then dispatch — every shipment in the batch becomes "Out for delivery".</p>
    </div>
    <div class="actions">
        <a class="btn" href="sort.jsp">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M12 5v14M5 12h14"></path>
            </svg>
            Create batch
        </a>
    </div>
</div>

<div class="card">
    <div class="card-head" style="gap:16px;flex-wrap:wrap">
        <div class="tabs">
            <a class="is-active" href="batch.jsp?status=ALL">All <span class="count">0</span></a>
            <a class="" href="batch.jsp?status=OPEN">Awaiting dispatch <span class="count">0</span></a>
            <a class="" href="batch.jsp?status=DISPATCHED">Out for delivery <span class="count">0</span></a>
            <a class="" href="batch.jsp?status=DONE">Completed <span class="count">0</span></a>
        </div>
        <div class="right muted small"><strong class="strong">0</strong> batches</div>
    </div>

    <div class="table-wrap">
                <table class="table">
                    <thead>
                    <tr>
                        <th>Batch no.</th>
                        <th>Delivery district</th>
                        <th>Driver / Vehicle</th>
                        <th class="center">Shipments / Pieces</th>
                        <th>Planned dispatch</th>
                        <th>Dispatched at</th>
                        <th>Status</th>
                        <th class="center" style="width:190px">Actions</th>
                    </tr>
                    </thead>
                    <tbody>
                    <!--
                        Backend renders one row per batch (example):
                        <tr>
                            <td class="mono">B20261117-01</td>
                            <td>Mong Kok</td>
                            <td>Tai Man Chan <span class="muted small">KA 1234</span></td>
                            <td class="center">3 / 5</td>
                            <td>2026-11-17 15:00</td>
                            <td class="muted">—</td>
                            <td><span class="badge badge-pending">Awaiting dispatch</span></td>
                            <td class="center">
                                <form method="post" action="/b/batch/dispatch" data-dispatch>
                                    <input type="hidden" name="batchNo" value="B20261117-01">
                                    <button class="btn btn-sm btn-primary" type="submit">Dispatch</button>
                                </form>
                            </td>
                        </tr>
                    -->
                    <tr><td colspan="8" class="center muted small" style="padding:26px">No data yet</td></tr></tbody>
                </table>
            </div>
        <div class="card-foot">
        <span class="muted small">
            After dispatch the shipment status goes <code>SORTED → IN_TRANSIT</code>, and writes to <code>shipment_event</code>; role C signs for it and it becomes <code>DELIVERED</code>.
        </span>
    </div>
</div>

</div>
</div>
</div>
<div class="toast-stack" aria-live="polite"></div>
<script src="../js/layout.js"></script>
</body>
</html>