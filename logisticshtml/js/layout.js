/* ------------------------------------------------------------------
   Shared layout: the sidebar
   ------------------------------------------------------------------
   One job only: draw the navigation on the left so every page shares it.

   The menu depends on <body data-role="A|B">:
       data-role="A" -> Supplier (create shipments, my shipments)
       data-role="B" -> Transporter (receive, sort, batches, exceptions)

   The highlighted item comes from <body data-page="...">.

   Nothing else happens in this file - no form submission, no lookups, no
   timers, no data handling and no workflow steps; the backend owns all of it.

   Every string you may want to change sits in the constants below.
   ------------------------------------------------------------------ */
(function () {
    "use strict";

    /* ==== Editable text ============================================== */
    var BRAND = "Placeholder";        // brand name, top left
    var BRAND_SUB = "WMS Console";    // small line under the brand
    var ACCOUNT_A = "test acc 001";   // account shown for the supplier role
    var ACCOUNT_B = "test acc 002";   // account shown for the transporter role
    var LOGIN_PAGE = "login.html";    // where "Sign out" goes (shared page, BASE is prepended)
    var SETTINGS_PAGE = "forgot-password.html";

    /* Pages live in three places:
         /      shared pages (login, track, forgot-password)
         /a/    supplier (role A)
         /b/    transporter (role B)
       Pages inside a sub-folder declare <body data-base="../"> so that
       navHtml() can build the links to the shared pages. */
    var BASE = "";

    /* ==== Menu: transporter (role B) ================================= */
    var NAV_B = [
        { page: "dashboard", href: "dashboard.html", label: "Dashboard", icon: "dashboard" },
        { page: "inbound", href: "inbound.html", label: "Inbound list", icon: "inbound" },
        { page: "receive", href: "receive.html", label: "Receive shipment", icon: "receive" },
        { page: "sort", href: "sort.html", label: "Sorting", icon: "sort" },
        { page: "batch", href: "batch.html", label: "Batches / Dispatch", icon: "batch" },
        { page: "exception", href: "exception.html", label: "Report exception", icon: "exception" }
    ];
    var NAV_B_TITLE = "Warehouse";

    /* ==== Menu: supplier (role A) ==================================== */
    var NAV_A = [
        { page: "senderList", href: "senderList.html", label: "My shipments", icon: "list" },
        { page: "createCargo", href: "createCargo.html", label: "Create shipment", icon: "plus" },
        { page: "track", href: "track.html", label: "Public tracking", icon: "search", shared: true }
    ];
    var NAV_A_TITLE = "Supplier";

    /* ==== Menu: shared by both roles ================================= */
    var NAV_MISC = [
        { page: "settings", href: SETTINGS_PAGE, label: "Account settings", icon: "settings", shared: true },
        { page: "logout", href: LOGIN_PAGE, label: "Sign out", icon: "logout", shared: true }
    ];
    var NAV_MISC_TITLE = "Other";

    /* ==== Icons (paths only, size comes from CSS) ==================== */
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
        var account = role === "A" ? ACCOUNT_A : ACCOUNT_B;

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

            '\n\n    <div class="nav-group-label">' + NAV_MISC_TITLE + "</div>" +
            '\n    <nav class="nav">\n        ' + navHtml(NAV_MISC, activePage) + "\n    </nav>" +

            '\n\n    <div class="sidebar-foot">' +
            '\n        <span class="avatar">' + account.charAt(0).toUpperCase() + "</span>" +
            '\n        <div class="who">' +
            "\n            <strong>" + account + "</strong>" +
            "\n        </div>" +
            '\n        <a class="logout" href="' + BASE + LOGIN_PAGE + '" title="Sign out">' + svg("logout") + "</a>" +
            "\n    </div>\n";
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", render);
    } else {
        render();
    }

    /* ------------------------------------------------------------------
       The only interaction here: open/close the sidebar on small screens.
       The sidebar is collapsed on mobile, so without this the navigation
       would be unreachable. It only toggles a class on <body> - it never
       touches a form, a lookup or any data.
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
