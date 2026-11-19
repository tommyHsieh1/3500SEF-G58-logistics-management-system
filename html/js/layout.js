/* ------------------------------------------------------------------
   共用版型：側邊欄（Sidebar）
   ------------------------------------------------------------------
   唯一用途：把左邊導覽列畫出來，所有頁面共用一份，不必各寫一次。
   選單內容依 <body data-role="A|B"> 決定：
       data-role="A" → 商品供應商（建立貨件、我的貨件列表）
       data-role="B" → 中央運輸（收貨、分揀、批次、異常…）
   目前所在頁面由 <body data-page="..."> 決定哪一項要高亮。

   除此之外這個檔案不做任何事 —— 沒有表單送出、查詢、計時器、
   資料處理或流程切換；那些全部由後端的同學負責。

   要改的文字與選單，全部集中在下面四個常數。
   ------------------------------------------------------------------ */
(function () {
    "use strict";

    /* ==== 可替換的文字 ============================================== */
    var BRAND = "Placeholder";        // 左上角品牌名稱
    var BRAND_SUB = "WMS Console";    // 品牌下方的小字
    var USER_NAME = "Placeholder";    // 左下角顯示的使用者名稱
    var LOGIN_PAGE = "login.html";    // 登出要回到的頁面（共用頁，會自動加 ../）
    var SETTINGS_PAGE = "forgot-password.html";

    /* 頁面分三個地方放：
         /      共用頁（login、track、forgot-password）
         /a/    商品供應商（角色 A）
         /b/    中央運輸（角色 B）
       子資料夾頁面在 <body data-base="../"> 標明回上一層的路徑，
       navHtml() 靠它組出共用頁的連結。 */
    var BASE = "";

    /* ==== 選單：中央運輸（角色 B） ================================== */
    var NAV_B = [
        { page: "dashboard", href: "dashboard.html", label: "營運儀表板", icon: "dashboard" },
        { page: "inbound", href: "inbound.html", label: "待收貨列表", icon: "inbound" },
        { page: "receive", href: "receive.html", label: "收貨作業", icon: "receive" },
        { page: "sort", href: "sort.html", label: "分揀作業", icon: "sort" },
        { page: "batch", href: "batch.html", label: "批次 / 出車", icon: "batch" },
        { page: "exception", href: "exception.html", label: "異常登記", icon: "exception" }
    ];
    var NAV_B_TITLE = "倉儲作業";

    /* ==== 選單：商品供應商（角色 A） ================================ */
    var NAV_A = [
        { page: "senderList", href: "senderList.html", label: "我的貨件列表", icon: "list" },
        { page: "createCargo", href: "createCargo.html", label: "建立貨件", icon: "plus" },
        { page: "track", href: "track.html", label: "公開貨件查詢", icon: "search", shared: true }
    ];
    var NAV_A_TITLE = "供應商作業";

    /* ==== 選單：兩種角色都有的「其他」區 ============================ */
    var NAV_MISC = [
        { page: "settings", href: SETTINGS_PAGE, label: "帳號設定", icon: "settings", shared: true },
        { page: "logout", href: LOGIN_PAGE, label: "登出", icon: "logout", shared: true }
    ];

    /* ==== 圖示（純路徑，尺寸交給 CSS） ============================== */
    var ICONS = {
        brand: '<path d="M3 9.5 12 4l9 5.5v9L12 21l-9-2.5v-9Z"></path><path d="M3 9.5 12 15l9-5.5M12 15v6"></path>',
        dashboard:
            '<rect x="3" y="3" width="7.5" height="7.5" rx="1.6"></rect><rect x="13.5" y="3" width="7.5" height="7.5" rx="1.6"></rect>' +
            '<rect x="3" y="13.5" width="7.5" height="7.5" rx="1.6"></rect><rect x="13.5" y="13.5" width="7.5" height="7.5" rx="1.6"></rect>',
        inbound:
            '<path d="M4 7h16v13H4z"></path><path d="M4 7 6.5 4h11L20 7"></path><path d="M9.5 12h5"></path>',
        receive:
            '<path d="M4 8V5h3M20 8V5h-3M4 16v3h3M20 16v3h-3"></path><path d="M6.5 12h11M12 6.8v10.4"></path>',
        sort:
            '<path d="M4 6h9M4 12h13M4 18h7"></path><path d="m16 15 3 3-3 3M19 18h-5" opacity=".85"></path>',
        batch:
            '<path d="M3 7.5h11v9H3z"></path><path d="M14 10.5h3.6L21 14v2.5h-7"></path>' +
            '<circle cx="7" cy="18.5" r="1.8"></circle><circle cx="17" cy="18.5" r="1.8"></circle>',
        exception:
            '<path d="M10.3 4.3 2.7 17.4A1.8 1.8 0 0 0 4.3 20h15.4a1.8 1.8 0 0 0 1.6-2.6L13.7 4.3a1.8 1.8 0 0 0-3.4 0Z"></path>' +
            '<path d="M12 9.5v4M12 16.5v.01"></path>',
        list:
            '<path d="M4 6h16M4 12h16M4 18h16"></path><circle cx="2.6" cy="6" r="1"></circle>' +
            '<circle cx="2.6" cy="12" r="1"></circle><circle cx="2.6" cy="18" r="1"></circle>',
        plus: '<path d="M12 5v14M5 12h14"></path>',
        search: '<circle cx="11" cy="11" r="6.5"></circle><path d="m16 16 4.5 4.5"></path>',
        settings:
            '<circle cx="12" cy="12" r="3.2"></circle>' +
            '<path d="M19.4 15a1.7 1.7 0 0 0 .3 1.9l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-2.9 1.2V21a2 2 0 1 1-4 0v-.1A1.7 1.7 0 0 0 7 19.4a1.7 1.7 0 0 0-1.9.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1A1.7 1.7 0 0 0 3 15a2 2 0 1 1 0-4 1.7 1.7 0 0 0 1.2-2.9l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1A1.7 1.7 0 0 0 9 4.6 2 2 0 1 1 13 4.6a1.7 1.7 0 0 0 2.9 1.2l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1A1.7 1.7 0 0 0 19.4 11a2 2 0 1 1 0 4Z"></path>',
        logout:
            '<path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"></path><path d="m10 17 5-5-5-5M15 12H3"></path>'
    };

    function svg(name) {
        return (
            '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" ' +
            'stroke-linecap="round" stroke-linejoin="round">' + ICONS[name] + "</svg>"
        );
    }

    function navHtml(items, activePage) {
        return items
            .map(function (item) {
                var cls = item.page === activePage ? ' class="is-active"' : "";
                var href = (item.shared ? BASE : "") + item.href;
                return '<a href="' + href + '"' + cls + ">" + svg(item.icon) + item.label + "</a>";
            })
            .join("\n        ");
    }

    function render() {
        var host = document.querySelector("[data-sidebar]");
        if (!host) return;

        var body = document.body || {};
        BASE = body.getAttribute("data-base") || "";
        var activePage = body.getAttribute("data-page") || "";
        var role = (body.getAttribute("data-role") || "B").toUpperCase();

        var mainNav = role === "A" ? NAV_A : NAV_B;
        var mainTitle = role === "A" ? NAV_A_TITLE : NAV_B_TITLE;

        host.innerHTML =
            '\n    <a class="brand" href="' + (role === "A" ? "senderList.html" : "dashboard.html") + '">' +
            '\n        <span class="brand-mark">' + svg("brand") + "</span>" +
            '\n        <span class="brand-text">' +
            "\n            <strong>" + BRAND + "</strong>" +
            "\n            <span>" + BRAND_SUB + "</span>" +
            "\n        </span>" +
            "\n    </a>" +

            '\n\n    <div class="nav-group-label">' + mainTitle + "</div>" +
            '\n    <nav class="nav">\n        ' + navHtml(mainNav, activePage) + "\n    </nav>" +

            '\n\n    <div class="nav-group-label">其他</div>' +
            '\n    <nav class="nav">\n        ' + navHtml(NAV_MISC, activePage) + "\n    </nav>" +

            '\n\n    <div class="sidebar-foot">' +
            '\n        <span class="avatar">' + USER_NAME.charAt(0).toUpperCase() + "</span>" +
            '\n        <div class="who">' +
            "\n            <strong>" + USER_NAME + "</strong>" +
            "\n        </div>" +
            '\n        <a class="logout" href="' + BASE + LOGIN_PAGE + '" title="登出">' + svg("logout") + "</a>" +
            "\n    </div>\n";
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", render);
    } else {
        render();
    }

    /* ------------------------------------------------------------------
       唯一的一段互動：窄螢幕（手機）時開關側邊欄。
       側邊欄在小螢幕是收起來的，沒有開關就完全點不到導覽列。
       它只切換 body 的 class，不碰任何表單、查詢或資料。
       ------------------------------------------------------------------ */
    document.addEventListener("click", function (e) {
        var toggle = e.target.closest("[data-nav-toggle]");
        var open = document.body.classList.contains("nav-open");

        if (toggle) {
            document.body.classList.toggle("nav-open");
            return;
        }
        if (open && !e.target.closest(".sidebar")) {
            document.body.classList.remove("nav-open");
        }
    });
})();
