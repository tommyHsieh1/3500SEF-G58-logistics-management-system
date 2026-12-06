<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Sorting · Logistics System</title>
    <link rel="stylesheet" href="../css/app.css">
    <link rel="icon" href="data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20viewBox='0%200%2032%2032'%3E%3Crect%20width='32'%20height='32'%20rx='7'%20fill='%231b4677'/%3E%3Cpath%20d='M8%2012h9v8H8zM17%2015h4l3%203v2h-7z'%20fill='%23fff'/%3E%3Ccircle%20cx='12'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3Ccircle%20cx='21'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3C/svg%3E">
</head>
<body data-ctx="" data-base="../" data-page="sort" data-role="B">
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
                <strong>Sorting</strong>
                    </nav>

            <div class="topbar-right">
                <span class="chip"><span class="dot"></span> Warehouse Centre</span>
                <span class="chip"><span class="clock" data-now>--</span></span>
            </div>
        </header>

        <div class="page">
            <div class="page-head">
    <div>
        <h1>Sorting</h1>
        <p class="sub">Tick the received shipments and fill in the delivery details on the right to create a batch. A batch is dispatched together, so group by district or route.</p>
    </div>
    <div class="actions">
        <a class="btn" href="batch.jsp">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M3 7.5h11v9H3z"></path><path d="M14 10.5h3.6L21 14v2.5h-7"></path>
                <circle cx="7" cy="18.5" r="1.8"></circle><circle cx="17" cy="18.5" r="1.8"></circle>
            </svg>
            Batch list
        </a>
    </div>
</div>

<div class="grid-2">
    <div class="card" data-selector>
        <div class="card-head">
            <h2>Shipments awaiting sorting</h2>
            <span class="hint">Received, not yet batched</span>
            <div class="right">
                <span class="chip no-dot" style="border-style:dashed">
                    Selected <strong data-selected-count>0</strong> records / <strong data-selected-pieces>0</strong> items
                </span>
            </div>
        </div>

        <div class="table-wrap">
                    <table class="table">
                        <thead>
                        <tr>
                            <th class="center" style="width:42px">
                                <input type="checkbox" class="cb" data-select-all-sort aria-label="Select all">
                            </th>
                            <th>Tracking no.</th>
                            <th>Recipient</th>
                            <th>Delivery district</th>
                            <th class="center">Pieces</th>
                            <th>Received at</th>
                        </tr>
                        </thead>
                        <tbody>
                        <tr><td colspan="6" class="center muted small" style="padding:26px">No data yet</td></tr></tbody>
                    </table>
                </div>
                <div class="card-foot">
                    <span class="muted small">Total <strong class="strong">0</strong> awaiting sorting</span>
                    <div class="right">
                        <button type="submit" form="createBatchForm" id="createBatchBtn" class="btn btn-sm btn-primary is-disabled" disabled>
                            Create batch
                        </button>
                    </div>
                </div>
            </div>

    <div class="sel-panel">
        <div class="card">
            <div class="card-head">
                <h2>Create batch</h2>
                <span class="hint">Editable until dispatch</span>
            </div>

            <form id="createBatchForm" method="post" action="/b/sort" class="card-body" data-validate>
                <input type="hidden" name="action" value="CREATE_BATCH">

                <div class="sum">
                    <div>
                        <div class="n" data-selected-count>0</div>
                        <div class="l">Selected shipments</div>
                    </div>
                    <div>
                        <div class="n" data-selected-pieces>0</div>
                        <div class="l">Total pieces</div>
                    </div>
                </div>

                <div class="form-grid" style="grid-template-columns:1fr 1fr;gap:12px">
                    <div class="field span-2">
                        <label for="batchNo">Batch no. <span class="req">*</span>
                            <span class="help" style="font-weight:400;margin-left:auto">Suggested</span>
                        </label>
                        <input class="input mono" id="batchNo" name="batchNo" required maxlength="32">
                    </div>

                    <div class="field">
                        <label for="area">Delivery district <span class="req">*</span></label>
                        <select class="select" id="area" name="area" required>
                            <option value="">Please select</option>
                            <optgroup label="Hong Kong Island">
                                <option value="Central">Central</option>
                                <option value="Causeway Bay">Causeway Bay</option>
                                <option value="North Point">North Point</option>
                                <option value="Aberdeen">Aberdeen</option>
                            </optgroup>
                            <optgroup label="Kowloon">
                                <option value="Tsim Sha Tsui">Tsim Sha Tsui</option>
                                <option value="Mong Kok">Mong Kok</option>
                                <option value="Sham Shui Po">Sham Shui Po</option>
                                <option value="Kwun Tong">Kwun Tong</option>
                                <option value="Kowloon City">Kowloon City</option>
                            </optgroup>
                            <optgroup label="New Territories">
                                <option value="Tsuen Wan">Tsuen Wan</option>
                                <option value="Sha Tin">Sha Tin</option>
                                <option value="Tuen Mun">Tuen Mun</option>
                                <option value="Yuen Long">Yuen Long</option>
                                <option value="Tai Po">Tai Po</option>
                                <option value="Tseung Kwan O">Tseung Kwan O</option>
                            </optgroup>
                            <optgroup label="Outlying Islands">
                                <option value="Tung Chung">Tung Chung</option>
                            </optgroup>
                            </select>
                    </div>

                    <div class="field">
                        <label for="driverName">Driver <span class="req">*</span></label>
                        <select class="select" id="driverName" name="driverName" required>
                            <option value="">Please select</option>
                            <option value="Tai Man Chan">Tai Man Chan (KA 1234)</option>
                            <option value="Ka Yan Wong">Ka Yan Wong (PH 5678)</option>
                            <option value="Chi Keung Lee">Chi Keung Lee (SE 8899)</option>
                            <option value="Chi Yuen Lam">Chi Yuen Lam (WL 2468)</option>
                            </select>
                    </div>

                    <div class="field">
                        <label for="vehicleNo">Vehicle no.</label>
                        <input class="input" id="vehicleNo" name="vehicleNo" maxlength="20" placeholder="e.g. KA 1234">
                    </div>

                    <div class="field">
                        <label for="plannedDepartAt">Planned dispatch time</label>
                        <input class="input" id="plannedDepartAt" name="plannedDepartAt" type="datetime-local">
                    </div>

                    <div class="field span-2">
                        <label for="note">Notes</label>
                        <textarea class="textarea" id="note" name="note" maxlength="300" rows="3" placeholder="e.g. chilled goods first, call ahead for outlying island addresses"></textarea>
                    </div>
                </div>

                <div class="form-actions mt-16">
                    <button class="btn btn-primary" type="submit" data-requires-selection disabled>
                        Create batch and mark as sorted
                    </button>
                    <a class="btn" href="sort.jsp">Clear</a>
                </div>

                </form>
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