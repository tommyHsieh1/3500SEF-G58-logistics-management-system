<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Dashboard · Logistics System</title>
    <link rel="stylesheet" href="../css/app.css">
    <link rel="icon" href="data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20viewBox='0%200%2032%2032'%3E%3Crect%20width='32'%20height='32'%20rx='7'%20fill='%231b4677'/%3E%3Cpath%20d='M8%2012h9v8H8zM17%2015h4l3%203v2h-7z'%20fill='%23fff'/%3E%3Ccircle%20cx='12'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3Ccircle%20cx='21'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3C/svg%3E">
</head>
<body data-ctx="" data-base="../" data-page="dashboard" data-role="B">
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
                <strong>Dashboard</strong>
                    </nav>

            <div class="topbar-right">
                <span class="chip"><span class="dot"></span> Warehouse Centre</span>
                <span class="chip"><span class="clock" data-now>--</span></span>
            </div>
        </header>

        <div class="page">
            <div class="page-head">
    <div>
        <h1>Dashboard</h1>
        <p class="sub">Live overview of the warehouse: shipments by status, today's workload and open exceptions.</p>
    </div>
    <div class="actions">
        <a class="btn" href="inbound.jsp">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M20 11a8 8 0 1 0-2.3 5.7"></path><path d="M20 5v6h-6"></path>
            </svg>
            Refresh
        </a>
        <a class="btn btn-primary" href="receive.jsp">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M12 4v8m0 0 3-3m-3 3-3-3"></path><path d="M4 15v3a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-3"></path>
            </svg>
            Start receiving
        </a>
    </div>
</div>

<div class="stat-grid">
    <div class="stat accent-amber">
            <div class="label">
<span class="dot"></span> Awaiting receipt</div>
            <div class="num">0</div>
            <div class="foot">
                Waiting to be received</div>
        </div>
    <div class="stat accent-blue">
            <div class="label">
<span class="dot"></span> Received</div>
            <div class="num">0</div>
            <div class="foot">
                Received, awaiting sorting</div>
        </div>
    <div class="stat accent-violet">
            <div class="label">
<span class="dot"></span> Sorted</div>
            <div class="num">0</div>
            <div class="foot">
                Sorted, awaiting dispatch</div>
        </div>
    <div class="stat accent-cyan">
            <div class="label">
<span class="dot"></span> Out for delivery</div>
            <div class="num">0</div>
            <div class="foot">
                Out for delivery</div>
        </div>
    <div class="stat accent-green">
            <div class="label">
<span class="dot"></span> Delivered</div>
            <div class="num">0</div>
            <div class="foot">
                Delivery signed for</div>
        </div>
    <div class="stat accent-red">
            <div class="label">
<span class="dot"></span> Exception</div>
            <div class="num">0</div>
            <div class="foot">
                Needs manual handling</div>
        </div>
    <div class="stat accent-slate">
            <div class="label">
<span class="dot"></span> Returned</div>
            <div class="num">0</div>
            <div class="foot">
                Needs manual handling</div>
        </div>
    </div>

<div class="grid-2">
    <div class="card">
        <div class="card-head">
            <h2>Shipments by status</h2>
            <span class="hint"><strong>0</strong> shipments in the system</span>
            <div class="right">
                <span class="chip"><span class="dot"></span> Live</span>
            </div>
        </div>
        <div class="card-body">
            <div class="bars">
                        <div class="bar-row c-amber">
                                <span class="bl">Awaiting receipt</span>
                                <span class="bt">
                                    <span class="bf" style="width:0%"></span>
                                </span>
                                <span class="bv">0</span>
                            </div>
                        <div class="bar-row c-blue">
                                <span class="bl">Received</span>
                                <span class="bt">
                                    <span class="bf" style="width:0%"></span>
                                </span>
                                <span class="bv">0</span>
                            </div>
                        <div class="bar-row c-violet">
                                <span class="bl">Sorted</span>
                                <span class="bt">
                                    <span class="bf" style="width:0%"></span>
                                </span>
                                <span class="bv">0</span>
                            </div>
                        <div class="bar-row c-cyan">
                                <span class="bl">Out for delivery</span>
                                <span class="bt">
                                    <span class="bf" style="width:0%"></span>
                                </span>
                                <span class="bv">0</span>
                            </div>
                        <div class="bar-row c-green">
                                <span class="bl">Delivered</span>
                                <span class="bt">
                                    <span class="bf" style="width:0%"></span>
                                </span>
                                <span class="bv">0</span>
                            </div>
                        <div class="bar-row c-red">
                                <span class="bl">Exception</span>
                                <span class="bt">
                                    <span class="bf" style="width:0%"></span>
                                </span>
                                <span class="bv">0</span>
                            </div>
                        <div class="bar-row c-slate">
                                <span class="bl">Returned</span>
                                <span class="bt">
                                    <span class="bf" style="width:0%"></span>
                                </span>
                                <span class="bv">0</span>
                            </div>
                        </div>
                    </div>
    </div>

    <div>
        <div class="card">
            <div class="card-head">
                <h2>Today</h2>
                <span class="hint" data-now>--</span>
            </div>
            <div class="card-body">
                <div class="form-grid" style="gap:14px">
                    <div class="stat" style="box-shadow:none">
                        <div class="label">
<span class="dot" style="background:#1b4677"></span> Received today</div>
                        <div class="num">0<small>pcs</small>
</div>
                        <div class="foot">Shipments scanned and received</div>
                    </div>
                    <div class="stat" style="box-shadow:none">
                        <div class="label">
<span class="dot" style="background:#1f6f9c"></span> Dispatched today</div>
                        <div class="num">0<small>batches</small>
</div>
                        <div class="foot">Batches that went out for delivery</div>
                    </div>
                    <div class="stat" style="box-shadow:none;grid-column:span 2">
                        <div class="label">
<span class="dot" style="background:#ef4444"></span> Open exceptions</div>
                        <div class="num">0<small>pcs</small>
</div>
                        <div class="foot">Damaged, wrong address, nobody to sign — log them as soon as possible.</div>
                    </div>
                </div>
            </div>
            <div class="card-foot">
                <a class="btn btn-sm" href="batch.jsp">Go to batches</a>
                <a class="btn btn-sm btn-ghost" href="exception.jsp">Log exception</a>
            </div>
        </div>

        <div class="card">
            <div class="card-head">
                <h2>Batches in progress</h2>
                <div class="right"><a class="btn btn-sm btn-ghost" href="batch.jsp">All</a></div>
            </div>
            <div class="card-body tight">
                <table class="table">
                            <tbody>
                            <tr><td colspan="3" class="center muted small" style="padding:26px">No data yet</td></tr></tbody>
                        </table>
                    </div>
        </div>
    </div>
</div>

<div class="card">
    <div class="card-head">
        <h2>Latest exceptions</h2>
        <span class="hint">Last 5</span>
        <div class="right"><a class="btn btn-sm btn-ghost" href="exception.jsp">View all</a></div>
    </div>
    <div class="card-body flush">
        <div class="table-wrap">
                    <table class="table">
                        <thead>
                        <tr>
                            <th>Reported</th>
                            <th>Tracking no.</th>
                            <th>Exception type</th>
                            <th>Details</th>
                            <th>Reported by</th>
                            <th>Status</th>
                        </tr>
                        </thead>
                        <tbody>
                        <tr><td colspan="6" class="center muted small" style="padding:26px">No data yet</td></tr></tbody>
                    </table>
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