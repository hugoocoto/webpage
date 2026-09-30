/* The ArchWiki's "Appearance" menu (MediaWiki Vector 2022): text size, width
 * and color, saved in localStorage and applied as the same classes on <html>
 * that MediaWiki uses, so archwiki.css does the rest. The panel sits in the
 * right column ("hide" moves it to the header dropdown, "move to sidebar"
 * back); on narrow screens it is always in the dropdown. The saved settings
 * are applied before the first paint by the script in <head>. */
(function () {
        var html = document.documentElement;
        var panel = document.getElementById("vector-appearance");
        if (!panel) return;

        var header = panel.querySelector(".vector-pinnable-header");
        var pinned = document.getElementById("vector-appearance-pinned-container");
        var unpinned = document.getElementById("vector-appearance-unpinned-container");
        var checkbox = document.getElementById("vector-appearance-dropdown-checkbox");
        var wide = window.matchMedia("(min-width: 1120px)");

        function get(feature) {
                var m = html.className.match(new RegExp("\\b" + feature + "-clientpref-(\\w+)"));
                return m && m[1];
        }

        function set(feature, value) {
                html.className = html.className.replace(
                        new RegExp("\\b" + feature + "-clientpref-\\w+"), feature + "-clientpref-" + value);
                var saved = {};
                try { saved = JSON.parse(localStorage.getItem("appearance")) || {}; } catch (e) {}
                saved[feature] = value;
                try { localStorage.setItem("appearance", JSON.stringify(saved)); } catch (e) {}
        }

        /* Radio buttons: name "skin-client-pref-<feature>-group". */
        panel.querySelectorAll("input[type=radio]").forEach(function (radio) {
                var feature = radio.name.replace(/^skin-client-pref-|-group$/g, "");
                radio.checked = get(feature) === radio.value;
                radio.addEventListener("change", function () { set(feature, radio.value); });
        });

        /* Pinning. On narrow screens the panel is unpinned without saving
         * it (as MediaWiki does): the saved choice comes back when the window
         * is wide again. */
        var pinnedPref = get("vector-feature-appearance-pinned") === "1";
        function showPinned(on) {
                html.className = html.className.replace(
                        /\bvector-feature-appearance-pinned-clientpref-\w+/,
                        "vector-feature-appearance-pinned-clientpref-" + (on ? "1" : "0"));
        }
        function place() {
                var inSidebar = pinnedPref && wide.matches;
                showPinned(inSidebar);
                (inSidebar ? pinned : unpinned).appendChild(panel);
                header.classList.toggle("vector-pinnable-header-pinned", inSidebar);
                header.classList.toggle("vector-pinnable-header-unpinned", !inSidebar);
                if (inSidebar) checkbox.checked = false;
        }
        panel.querySelector(".vector-pinnable-header-pin-button").addEventListener("click", function () {
                pinnedPref = true;
                set("vector-feature-appearance-pinned", "1");
                place();
        });
        panel.querySelector(".vector-pinnable-header-unpin-button").addEventListener("click", function () {
                pinnedPref = false;
                set("vector-feature-appearance-pinned", "0");
                place();
        });
        wide.addEventListener("change", place);
        place();

        /* Close the dropdown when clicking elsewhere. */
        document.addEventListener("click", function (e) {
                if (checkbox.checked && !e.target.closest("#vector-appearance-dropdown")) checkbox.checked = false;
        });
})();
