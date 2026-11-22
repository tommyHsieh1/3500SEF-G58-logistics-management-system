/* ------------------------------------------------------------------
   Sign-in page only: send the user to the home page for their role.

   It does two things:
     1. read the selected role (role=A / B)
     2. navigate: A -> a/senderList.html, B -> b/dashboard.html

   It does not verify credentials and stores nothing - validation is the
   backend's job.

   There are two ways to hook this up to the backend, pick one:
     (a) keep this file: the browser navigates first, the backend then
         validates at /login (fine for the demo / marking)
     (b) remove the <script> for this file, or add
         data-demo-redirect="off" to the <form>, so the form really POSTs to
         /login and the backend redirects with a 302 (the real setup)
   ------------------------------------------------------------------ */
(function () {
    "use strict";

    var MAP = {
        A: "a/senderList.html",   // supplier
        B: "b/dashboard.html"     // transporter
    };

    var form = document.getElementById("loginForm");
    if (!form) return;

    form.addEventListener("submit", function (e) {
        if (form.getAttribute("data-demo-redirect") === "off") return;

        var roleInput = form.querySelector('input[name="role"]:checked');
        var role = roleInput ? roleInput.value : "A";
        var target = MAP[role] || MAP.A;

        /* The required attribute already blocks empty fields in the browser;
            check again so that a patched form cannot jump to a page blank. */
        var account = form.querySelector('input[name="account"]');
        var password = form.querySelector('input[name="password"]');
        if (account && !account.value.trim()) {
            account.focus();
            return;
        }
        if (password && !password.value) {
            password.focus();
            return;
        }

        e.preventDefault();
        window.location.href = target;
    });
})();
