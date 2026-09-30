/* Table of contents behaviour of MediaWiki's Vector 2022 skin, as on the
 * ArchWiki: pin/unpin ("move to sidebar" / "hide"), the titlebar dropdown on
 * narrow screens, collapsible sections and the highlight of the section being
 * read. Without JavaScript the page shows the full list in the sidebar. */
(function () {
        var html = document.documentElement;
        var toc = document.getElementById("vector-toc");
        if (!toc) return;

        var header = toc.querySelector(".vector-toc-pinnable-header");
        var pinned = document.getElementById("vector-toc-pinned-container");
        var unpinned = document.getElementById("vector-page-titlebar-toc-unpinned-container");
        var checkbox = document.getElementById("vector-page-titlebar-toc-checkbox");
        var wide = window.matchMedia("(min-width: 1120px)");

        function isPinned() {
                return html.classList.contains("vector-feature-toc-pinned-clientpref-1");
        }

        /* Put the list where it belongs: the sidebar when pinned on a wide
         * screen, the titlebar dropdown otherwise. */
        function place() {
                var inSidebar = isPinned() && wide.matches;
                (inSidebar ? pinned : unpinned).appendChild(toc);
                header.classList.toggle("vector-pinnable-header-pinned", inSidebar);
                header.classList.toggle("vector-pinnable-header-unpinned", !inSidebar);
                if (inSidebar) checkbox.checked = false;
        }

        function setPinned(on) {
                html.classList.toggle("vector-feature-toc-pinned-clientpref-1", on);
                html.classList.toggle("vector-feature-toc-pinned-clientpref-0", !on);
                try { localStorage.setItem("toc-pinned", on ? "1" : "0"); } catch (e) {}
                place();
        }

        toc.querySelector(".vector-pinnable-header-pin-button")
                .addEventListener("click", function () { setPinned(true); });
        toc.querySelector(".vector-pinnable-header-unpin-button")
                .addEventListener("click", function () { setPinned(false); });
        wide.addEventListener("change", place);
        place();

        /* Close the dropdown after following a link or clicking elsewhere. */
        toc.addEventListener("click", function (e) {
                if (e.target.closest("a")) checkbox.checked = false;
        });
        document.addEventListener("click", function (e) {
                if (checkbox.checked && !e.target.closest("#vector-page-titlebar-toc")) checkbox.checked = false;
        });

        /* Section toggles. A section the reader opened or closed by hand
         * keeps that state; the rest follow the section being read. */
        var touched = {};
        toc.querySelectorAll(".vector-toc-toggle").forEach(function (button) {
                var item = button.parentNode;
                button.setAttribute("aria-expanded", "false");
                button.addEventListener("click", function () {
                        var open = !item.classList.contains("vector-toc-list-item-expanded");
                        item.classList.toggle("vector-toc-list-item-expanded", open);
                        button.setAttribute("aria-expanded", String(open));
                        touched[item.id] = true;
                });
        });

        /* Highlight the section at the top of the viewport. */
        var links = Array.prototype.slice.call(toc.querySelectorAll(".vector-toc-link[href^='#']"));
        var sections = links.map(function (a) {
                var id = decodeURIComponent(a.getAttribute("href").slice(1));
                return { item: a.parentNode, heading: id ? document.getElementById(id) : null };
        });
        var current = null;

        function update() {
                var active = sections[0];
                for (var i = 1; i < sections.length; i++) {
                        var h = sections[i].heading;
                        if (h && h.getBoundingClientRect().top < 80) active = sections[i];
                }
                if (!active || active === current) return;
                current = active;

                toc.querySelectorAll(".vector-toc-list-item-active, .vector-toc-level-1-active").forEach(function (li) {
                        li.classList.remove("vector-toc-list-item-active", "vector-toc-level-1-active");
                });
                active.item.classList.add("vector-toc-list-item-active");
                var top = active.item.closest(".vector-toc-level-1");
                if (top) top.classList.add("vector-toc-level-1-active");

                toc.querySelectorAll(".vector-toc-level-1").forEach(function (li) {
                        if (touched[li.id]) return;
                        var open = li === top;
                        li.classList.toggle("vector-toc-list-item-expanded", open);
                        var b = li.querySelector(":scope > .vector-toc-toggle");
                        if (b) b.setAttribute("aria-expanded", String(open));
                });
        }

        var queued = false;
        window.addEventListener("scroll", function () {
                if (queued) return;
                queued = true;
                requestAnimationFrame(function () { queued = false; update(); });
        }, { passive: true });
        update();
})();
