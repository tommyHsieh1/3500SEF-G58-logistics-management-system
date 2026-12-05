<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Sign up · Logistics System</title>
    <link rel="stylesheet" href="css/app.css">
    <link rel="icon" href="data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20viewBox='0%200%2032%2032'%3E%3Crect%20width='32'%20height='32'%20rx='7'%20fill='%231b4677'/%3E%3Cpath%20d='M8%2012h9v8H8zM17%2015h4l3%203v2h-7z'%20fill='%23fff'/%3E%3Ccircle%20cx='12'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3Ccircle%20cx='21'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3C/svg%3E">
</head>
<body data-ctx="" data-page="register">
<div class="auth-body">

    <main class="auth-main">
        <div class="auth-card">

            <a class="auth-brand" href="register.jsp">
                <span class="brand-mark">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M3 9.5 12 4l9 5.5v9L12 21l-9-2.5v-9Z"></path>
                        <path d="M3 9.5 12 15l9-5.5M12 15v6"></path>
                    </svg>
                </span>
                <span class="brand-text">
                    <strong>Placeholder</strong>
                    <span>WMS Console</span>
                </span>
            </a>

            <h2>Sign up</h2>

            <!-- Backend hook-up: this form POSTs to /register with role / account / password.
                 For now js/register.js redirects by role so the demo works;
                 to hand that over to the backend, add data-demo-redirect="off" to the form. -->
            <form method="post" action="/register" id="registerForm" data-validate>

                <div class="field">
                    <label>Sign up as <span class="req">*</span></label>
                    <div class="role-pick">
                        <label>
                            <input type="radio" name="role" value="employee" checked>
                            <span>
                                <strong>Employeer</strong>
                                <small>Create shipments and follow them</small>
                            </span>
                        </label>
                        <label>
                            <input type="radio" name="role" value="customer">
                            <span>
                                <strong>Customer</strong>
                                <small>Receive, sort and dispatch batches</small>
                            </span>
                        </label>
                    </div>
                </div>

                <div class="field">
                    <label for="account">Account <span class="req">*</span></label>
                    <p style="color:red">${error}</p>
                    <input class="input" id="account" name="account" type="text" required autocomplete="username" autofocus placeholder="Enter a username">
                </div>

                <div class="field">
                    <label for="password">Password <span class="req">*</span></label>
                    <input class="input" id="password" name="password" type="password" required autocomplete="current-password" placeholder="Enter a password">
                </div>

                <div class="actions">
                    <button class="btn btn-primary" type="submit">Sign up</button>
                </div>
            </form>

        </div>
    </main>
</div>
</body>
</html>
