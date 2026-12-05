<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Sign in · Logistics System</title>
    <link rel="stylesheet" href="css/app.css">
    <link rel="icon" href="data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20viewBox='0%200%2032%2032'%3E%3Crect%20width='32'%20height='32'%20rx='7'%20fill='%231b4677'/%3E%3Cpath%20d='M8%2012h9v8H8zM17%2015h4l3%203v2h-7z'%20fill='%23fff'/%3E%3Ccircle%20cx='12'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3Ccircle%20cx='21'%20cy='22'%20r='2'%20fill='%23fff'/%3E%3C/svg%3E">
</head>
<body data-ctx="" data-page="login">
<div class="auth-body">

    <main class="auth-main">
        <div class="auth-card">

            <a class="auth-brand" href="login.jsp">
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

            <h2>Sign in</h2>

            <!-- Backend hook-up: this form POSTs to /login with role / account / password.
                 For now js/login.js redirects by role so the demo works;
                 to hand that over to the backend, add data-demo-redirect="off" to the form. -->
            <form method="post" action="/login" id="loginForm" data-validate>

                <div class="field">
                    <label for="account">Account <span class="req">*</span></label>
                    <input class="input" id="account" name="account" type="text" required autocomplete="username" autofocus placeholder="Enter your username">
                </div>

                <div class="field">
                    <label for="password">Password <span class="req">*</span></label>
                    <input class="input" id="password" name="password" type="password" required autocomplete="current-password" placeholder="Enter your password">
                </div>

                <div class="actions">
                    <button class="btn btn-primary" type="submit">Sign in</button>
                </div>
            </form>
            <div class="register" action="/register">
                <a href="register.jsp"><button class="btn btn-primary">Sign up</button></a>
            </div>

            <p class="alt"><a href="forgot-password.jsp">Forgot password?</a></p>

            <!-- Customer area: no sign-in, track by number -->
            <section class="guest-box">
                <h3>
                    <svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="11" cy="11" r="6.5"></circle><path d="m16 16 4.5 4.5"></path>
                    </svg>
                    Customer tracking (no sign-in)
                </h3>
                <form method="get" action="/track" class="row">
                    <input class="input" name="no" type="text" placeholder="e.g. HK202611170001" aria-label="Tracking no.">
                    <button class="btn btn-primary" type="submit">Search</button>
                </form>
            </section>

        </div>
    </main>
</div>
</body>
</html>
