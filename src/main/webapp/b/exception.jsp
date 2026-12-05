<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Report exception · Logistics System</title>
    <link rel="stylesheet" href="../css/app.css">
    <link rel="icon" href="data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20viewBox='0%200%2032%2032'%3E%3Crect%20width='32'%20height='32'%20rx='7'%20fill='%231b4677'/%3E%3Cpath%20d='M8%2012h9v8H8zM17%2015h4l3%203v2h-7z'%20fill='%23fff'/%3E%3Ccircle%20cx='12'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3Ccircle%20cx='21'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3C/svg%3E">
</head>
<body data-ctx="" data-base="../" data-page="exception" data-role="B">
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
                <strong>Report exception</strong>
                    </nav>

            <div class="topbar-right">
                <span class="chip"><span class="dot"></span> Warehouse Centre</span>
                <span class="chip"><span class="clock" data-now>--</span></span>
            </div>
        </header>

        <div class="page">
            <div class="page-head">
    <div>
        <h1>Report exception</h1>
        <p class="sub">Log damage, loss or a wrong address during receiving, sorting or delivery so customer service and supervisors can follow up.</p>
    </div>
    <div class="actions">
        <span class="chip">
            <span class="dot" style="background:#ef4444"></span>
            <strong>0</strong> open</span>
        <a class="btn" href="../forgot-password.jsp">Account problem?</a>
    </div>
</div>

<div class="grid-2">
    <div class="card">
        <div class="card-head">
            <h2>New exception record</h2>
            <span class="hint">Customer service is notified once submitted</span>
        </div>
        <form class="card-body" method="post" action="/b/exception" enctype="multipart/form-data" data-validate>
            <input type="hidden" name="action" value="CREATE">

            <div class="form-grid">
                <div class="field span-2">
                    <label for="exTrackingNo">Tracking no. <span class="req">*</span></label>
                    <div class="input-group">
                        <input class="input mono" id="exTrackingNo" name="trackingNo" required maxlength="32" placeholder="e.g. HK20261117001" autocomplete="off">
                        <button class="btn" type="button" id="lookupShipmentBtn">Search</button>
                    </div>
                    <span class="help" id="exLookupHint">Look the recipient up by tracking number, or just type the name and let customer service verify it.</span>
                </div>

                <div class="field">
                    <label for="exType">Exception type <span class="req">*</span></label>
                    <select class="select" id="exType" name="type" required>
                        <option value="">Please select</option>
                        <option value="DAMAGED">Damaged carton</option>
                        <option value="LOST">Shipment lost</option>
                        <option value="WRONG_ADDRESS">Wrong address</option>
                        <option value="NO_RECIPIENT">Nobody to sign</option>
                        <option value="REFUSED">Recipient refused</option>
                        <option value="OTHER">Other</option>
                        </select>
                </div>

                <div class="field">
                    <label for="exStage">Stage <span class="req">*</span></label>
                    <select class="select" id="exStage" name="stage" required>
                        <option value="">Please select</option>
                        <option value="RECEIVE">Receiving</option>
                        <option value="SORT">Sorting</option>
                        <option value="TRANSIT">Delivery</option>
                        <option value="OTHER">Other</option>
                    </select>
                </div>

                <div class="field span-2">
                    <label for="exReceiver">Recipient (filled in automatically, editable)</label>
                    <input class="input" id="exReceiver" name="receiver" maxlength="60" placeholder="—">
                </div>

                <div class="field span-2">
                    <label for="exDesc">Exception details <span class="req">*</span></label>
                    <textarea class="textarea" id="exDesc" name="description" required maxlength="500" rows="4" placeholder="Describe what actually happened, e.g. the bottom-right corner of the carton is dented, the inner packaging is sealed, photos taken."></textarea>
                    <span class="help">Up to 500 characters. Keep it about this shipment.</span>
                </div>

                <div class="field">
                    <label for="exResolution">Suggested resolution</label>
                    <select class="select" id="exResolution" name="resolution">
                        <option value="REPACK">Repack</option>
                        <option value="REDELIVER">Redeliver</option>
                        <option value="RETURN">Return to sender</option>
                        <option value="CLAIM">Start a claim</option>
                        <option value="PENDING">Pending customer service</option>
                    </select>
                </div>

                <div class="field">
                    <label for="exPhoto">Photo</label>
                    <input class="input" id="exPhoto" name="photo" type="file" accept="image/*" style="padding:7px 10px;height:auto">
                    <span class="help">Optional. JPG / PNG only, max 5 MB per file.</span>
                </div>
            </div>

            <div class="form-actions mt-16">
                <button class="btn btn-primary" type="submit">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M12 5v14M5 12h14"></path>
                    </svg>
                    Submit exception
                </button>
                <span class="muted small">It is created as "Open" and handed to customer service.</span>
            </div>
        </form>
    </div>

    <div>
        <div class="card">
            <div class="card-head"><h2>Handling rules</h2></div>
            <div class="card-body">
                <ul class="timeline">
                    <li class="is-done">
                        <div class="t-title">1. Photograph first, move later</div>
                        <div class="t-time">Keep the packaging as it is: one shot of the whole parcel, one of the damage.</div>
                    </li>
                    <li class="is-done">
                        <div class="t-title">2. Log the exception and tag the stage</div>
                        <div class="t-time">Receiving, sorting and delivery are counted separately so the failing step is obvious.</div>
                    </li>
                    <li class="is-current">
                        <div class="t-title">3. Do not change the status yourself</div>
                        <div class="t-time">The workflow moves the status; use an exception record so the timeline stays consistent.</div>
                    </li>
                    <li>
                        <div class="t-title">4. Valuable and chilled goods first</div>
                        <div class="t-time">Tell a supervisor and customer service right away, and start a claim if needed.</div>
                    </li>
                </ul>
            </div>
            <div class="card-foot">
                <span class="muted small">The backend generates the exception number; suggested format <code>EX + yyyyMMdd + serial</code>.</span>
            </div>
        </div>

        </div>
</div>

<div class="card">
    <div class="card-head">
        <h2>Exception records</h2>
        <span class="hint">Last 50</span>
        <div class="right">
            <span class="chip"><span class="dot" style="background:#f59e0b"></span> 0 open</span>
        </div>
    </div>
    <div class="card-body flush">
        <div class="table-wrap">
                    <table class="table">
                        <thead>
                        <tr>
                            <th>Exception no.</th>
                            <th>Reported</th>
                            <th>Tracking no.</th>
                            <th>Type / Stage</th>
                            <th>Details</th>
                            <th>Resolution</th>
                            <th>Status</th>
                            <th>Reported by</th>
                        </tr>
                        </thead>
                        <tbody>
                        <tr><td colspan="8" class="center muted small" style="padding:26px">No data yet</td></tr></tbody>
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