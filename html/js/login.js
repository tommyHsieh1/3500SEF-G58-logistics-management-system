/* ------------------------------------------------------------------
   登入頁專用：依「登入身分」把使用者帶到對應的首頁。

   它只做兩件事：
     1. 讀取被選中的角色（role=A / B）
     2. 換頁：A → a/senderList.html、B → b/dashboard.html

   它不驗證帳密，也不儲存任何東西 —— 帳密的驗證是後端的工作。

   與後端串接後有兩種做法，任選一種：
     (a) 保留這個檔：前端先跳頁，後端再到 /login 補驗證（示範／評分用）
     (b) 移除本檔的 <script>，或把 <form> 加上 data-demo-redirect="off"，
         讓表單真的 POST 到 /login，由後端驗證後 302 到對應頁面（正式做法）
   ------------------------------------------------------------------ */
(function () {
    "use strict";

    var MAP = {
        A: "a/senderList.html",   // 商品供應商
        B: "b/dashboard.html"     // 中央運輸
    };

    var form = document.getElementById("loginForm");
    if (!form) return;

    form.addEventListener("submit", function (e) {
        if (form.getAttribute("data-demo-redirect") === "off") return;

        var roleInput = form.querySelector('input[name="role"]:checked');
        var role = roleInput ? roleInput.value : "A";
        var target = MAP[role] || MAP.A;

        /* required 屬性由瀏覽器先擋一次；這裡再保險一次，
           避免使用者用開發工具繞過必填後直接空白跳頁。 */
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
