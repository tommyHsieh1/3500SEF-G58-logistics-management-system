<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Create shipment · Logistics System</title>
    <link rel="stylesheet" href="../css/app.css">
    <link rel="icon" href="data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20viewBox='0%200%2032%2032'%3E%3Crect%20width='32'%20height='32'%20rx='7'%20fill='%231b4677'/%3E%3Cpath%20d='M8%2012h9v8H8zM17%2015h4l3%203v2h-7z'%20fill='%23fff'/%3E%3Ccircle%20cx='12'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3Ccircle%20cx='21'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3C/svg%3E">
</head>
<body data-ctx="" data-base="../" data-page="createCargo" data-role="A">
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
                <a href="senderList.jsp">Supplier Console</a>
                <span class="sep">/</span>
                <a href="senderList.jsp">My shipments</a>
                <span class="sep">/</span>
                <strong>Create shipment</strong>
            </nav>

            <div class="topbar-right">
                <span class="chip"><span class="dot"></span> Supplier</span>
                <span class="chip"><span class="clock" data-now>--</span></span>
            </div>
        </header>

        <div class="page">
            <div class="page-head">
                <div>
                    <h1>Create shipment</h1>
                    <p class="sub">Fill in the recipient and delivery details, then submit. The backend creates the tracking number and the shipment waits for the transporter to receive it.</p>
                </div>
                <div class="actions">
                    <a class="btn" href="senderList.jsp">Back to shipment list</a>
                </div>
            </div>

            <div class="grid-2">
                <div class="card">
                    <div class="card-head">
                        <h2>Shipment details</h2>
                        <span class="hint">* Required</span>
                    </div>
                    <div class="card-body">
                        <!-- Backend: POST /cargo/create -->
                        <form method="post" action="/cargo/create" data-validate>
                            <div class="form-grid">
                                <div class="field">
                                    <label for="receiverName">Recipient name <span class="req">*</span></label>
                                    <input class="input" id="receiverName" name="receiverName" type="text" required placeholder="e.g. Tai Man Chan">
                                </div>
                                <div class="field">
                                    <label for="receiverPhone">Recipient phone <span class="req">*</span></label>
                                    <input class="input" id="receiverPhone" name="receiverPhone" type="tel" required placeholder="e.g. 9123 4567">
                                </div>
                                <div class="field">
                                    <label for="destCity">Delivery district <span class="req">*</span></label>
                                    <select class="select" id="destCity" name="destCity" required>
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
                                            <option value="Other">Other</option>
                                        </optgroup>
                                    </select>
                                </div>
                                <div class="field">
                                    <label for="address">Delivery address <span class="req">*</span></label>
                                    <input class="input" id="address" name="address" type="text" required placeholder="e.g. Flat 3, 12/F, 700 Nathan Rd, Mong Kok">
                                </div>
                                <div class="field">
                                    <label for="pieces">Pieces <span class="req">*</span></label>
                                    <input class="input" id="pieces" name="pieces" type="number" min="1" step="1" value="1" required>
                                </div>
                                <div class="field">
                                    <label for="weightKg">Weight (kg)</label>
                                    <input class="input" id="weightKg" name="weightKg" type="number" min="0" step="0.1" placeholder="e.g. 2.5">
                                </div>
                            </div>

                            <div class="field">
                                <label for="note">Notes</label>
                                <textarea class="textarea" id="note" name="note" rows="3" placeholder="Optional, e.g. fragile, call before delivery, preferred time slot"></textarea>
                            </div>

                            <div class="form-actions">
                                <button class="btn btn-primary" type="submit">Submit and create shipment</button>
                                <a class="btn" href="senderList.jsp">Cancel</a>
                                <span class="muted small">The shipment becomes "Awaiting receipt"; it can be sorted once it has been received.</span>
                            </div>
                        </form>
                    </div>
                </div>

                <div class="card">
                    <div class="card-head"><h2>Before you submit</h2></div>
                    <div class="card-body">
                        <ul class="list-plain">
                            <li><strong>Delivery district</strong> This decides which hub receives and sorts the shipment — pick the actual delivery district.</li>
                            <li><strong>Pieces</strong> Number of parcels under one tracking number; it is checked against the physical count on receipt.</li>
                            <li><strong>Address</strong> Include street, number, floor and flat. A street name alone usually causes a failed delivery.</li>
                            <li>Once a shipment is received, the supplier can no longer edit it — contact customer service instead.</li>
                        </ul>

                        <div class="callout tip" style="margin-top:16px">
                            <strong>Tracking number comes from the backend</strong>
                            <p class="small" style="margin:6px 0 0">
                                On success the backend writes the record and redirects to the shipment list. Format is defined by the backend (e.g. HK + date + serial).
                            </p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
<script src="../js/layout.js"></script>
</body>
</html>
