<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Forgot password · Logistics System</title>
    <link rel="stylesheet" href="css/app.css">
</head>
<body data-ctx="" data-page="forgot">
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

            <h2 id="authTitle">Forgot password</h2>
            <p class="lead" id="authLead">Enter the account or email you registered with and we will send a verification code.</p>

            <div class="stepper" aria-label="Reset progress">
                <span class="s is-active"><span class="b">1</span>Account</span>
                <span class="line"></span>
                <span class="s"><span class="b">2</span>Verify</span>
                <span class="line"></span>
                <span class="s"><span class="b">3</span>New password</span>
            </div>

            <!-- Step 1: enter the account -->
            <section data-step="1">
                <form method="post" action="/forgot-password" data-validate>
                    <input type="hidden" name="step" value="request">
                    <div class="field">
                        <label for="account">Account or email <span class="req">*</span></label>
                        <input class="input" id="account" name="account" type="text" required autocomplete="username" autofocus placeholder="test acc 001">
                    </div>
                    <div class="actions">
                        <button class="btn btn-primary" type="submit">Send code</button>
                        </div>
                </form>
                <p class="alt">No account yet? Ask your supervisor or system administrator to create one.</p>
            </section>

            <!-- Step 2: enter the code -->
            <section data-step="2" hidden>
                <form method="post" action="/forgot-password" data-validate>
                    <input type="hidden" name="step" value="verify">
                    <div class="field">
                        <label for="smsCode">6-digit code <span class="req">*</span></label>
                        <input class="input code-input" id="smsCode" name="code" type="text" inputmode="numeric" pattern="\d{6}" maxlength="6" required autocomplete="one-time-code" placeholder="000000">
                        <span class="help">Code sent to <strong data-masked-email>your registered mailbox</strong>, valid for 10 minutes.</span>
                    </div>
                    <div class="actions">
                        <button class="btn btn-primary" type="submit">Next</button>
                        <a class="btn btn-ghost" href="#" data-back-step="1">Use another account</a>
                    </div>
                </form>
                <div class="timer mt-16">
                    <span id="resendTip">Code sent,</span>
                    <a id="resendBtn" href="#">Resend</a>
                </div>
            </section>

            <!-- Step 3: set a new password -->
            <section data-step="3" hidden>
                <form method="post" action="/forgot-password" data-validate>
                    <input type="hidden" name="step" value="reset">
                    <input type="hidden" name="code" value="">
                    <div class="field">
                        <label for="newPassword">New password <span class="req">*</span></label>
                        <input class="input" id="newPassword" name="password" type="password" required minlength="8" autocomplete="new-password" placeholder="At least 8 characters, letters and numbers">
                        <span class="help">Mix upper case, lower case, numbers and symbols.</span>
                    </div>
                    <div class="field">
                        <label for="confirmPassword">Confirm new password <span class="req">*</span></label>
                        <input class="input" id="confirmPassword" name="confirmPassword" type="password" required minlength="8" autocomplete="new-password" placeholder="Enter the new password again">
                        <span class="error">The two passwords do not match</span>
                    </div>
                    <div class="actions">
                        <button class="btn btn-primary" type="submit">Reset password</button>
                        <a class="btn btn-ghost" href="login.jsp">Cancel</a>
                    </div>
                </form>
            </section>

            <div id="authDone" hidden>
                <div class="flash flash-success mt-16">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="9"></circle><path d="m8.5 12.5 2.5 2.5 4.5-5"></path>
                    </svg>
                    <div>Password reset. Sign in with your new password.</div>
                </div>
                <div class="actions">
                    <a class="btn btn-primary" href="login.jsp">Back to sign in</a>
                </div>
            </div>

            <p class="alt" style="margin-top:22px">
                Remembered it? <a href="login.jsp">Back to sign in</a>
            </p>
        </div>
    </main>
</div>
</body>
</html>