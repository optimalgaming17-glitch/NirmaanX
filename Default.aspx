
<%@ Page Title="Home Page" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="NirmaanX.Web._Default" %>

<asp:Content ID="nxHomeContent" ContentPlaceHolderID="MainContent" runat="server">

<style>
    /* =====================================
       NIRMAANX HOMEPAGE
       ===================================== */

    .nx-nav-menu > li:first-child > a {
        background: #df9000;
        color: #081d30;
    }

    .nh {
        color: #0d2942;
        background: #fcfbf9;
        padding-bottom: 38px;
    }

    .nh *,
    .nh *::before,
    .nh *::after {
        box-sizing: border-box;
    }

    .nh button,
    .nh input,
    .nh select {
        font: inherit;
    }

    .nh button {
        cursor: pointer;
    }

    .nh button:focus-visible,
    .nh a:focus-visible,
    .nh summary:focus-visible {
        outline: 3px solid #df9000;
        outline-offset: 3px;
    }

    /* =====================================
       1. SCHOOL BANNER
       ===================================== */

    .nh-cover {
        position: relative;
        background: #0d2942;
        color: #ffffff;
        overflow: hidden;
        min-height: 360px;
    }

    .nh-cover img {
        position: absolute;
        right: 0;
        top: 0;
        width: 74%;
        height: 100%;
        object-fit: cover;
        object-position: center;
    }

    .nh-copy {
        position: relative;
        background: linear-gradient(
            90deg,
            #0d2942 26%,
            transparent 75%
        );
        padding: 55px 6% 85px;
        min-height: 360px;
    }

    .nh h1 {
        font: 700 clamp(1.7rem, 3.2vw, 3.8rem)/1.12 Georgia, serif;
        color: #ffffff;
        margin: 0;
    }

    .nh h1 strong {
        display: block;
        color: #ffba39;
    }

    .nh-copy p {
        max-width: 420px;
        font-size: 1.04rem;
        line-height: 1.6;
        margin: 15px 0 22px;
    }

    .nh-copy a {
        display: inline-block;
        background: #ffb22a;
        color: #081d30;
        padding: 12px 20px;
        border-radius: 6px;
        font-weight: 700;
        text-decoration: none;
    }

    .nh-copy a:hover {
        background: #df9000;
    }

    /* =====================================
       2. CAROUSEL CONTROLS
       ===================================== */

    .nh-controls {
        position: absolute;
        bottom: 18px;
        right: 5%;
        background: #081d30;
        color: #ffffff;
        padding: 5px 10px;
        border-radius: 6px;
        display: flex;
        align-items: center;
        gap: 5px;
    }

    .nh-controls button {
        border: 0;
        background: transparent;
        color: #ffffff;
        min-width: 36px;
        min-height: 30px;
        font-weight: bold;
    }

    .nh-controls button:hover {
        color: #ffba39;
    }

    /* =====================================
       3. FIND A SCHOOL
       ===================================== */

    .nh-find {
        position: relative;
        width: 100%;
        margin: 24px auto 32px;
        padding: 20px 24px;
        background: #fae9cc;
        border: 1px solid #e8cfaa;
        border-radius: 10px;
        box-shadow: 0 4px 12px rgba(13, 41, 66, 0.06);

        display: grid;
        grid-template-columns:
            auto
            minmax(0, 1fr)
            minmax(0, 1fr)
            minmax(0, 1.4fr)
            auto;

        align-items: center;
        gap: 14px;
        box-sizing: border-box;
    }

    .nh-find strong {
        font: bold 1.3rem Georgia, serif;
        padding-right: 18px;
        border-right: 1px solid #a48f72;
        white-space: nowrap;
    }

    .nh-find strong i {
        margin-right: 8px;
    }

    .nh-find > * {
        min-width: 0;
    }

    .nh-find select,
    .nh-find input {
        width: 100%;
        height: 44px;
        padding: 10px 12px;
        border: 1px solid #bfc5cb;
        border-radius: 5px;
        background: #ffffff;
        color: #0d2942;
    }

    .nh-find button {
        min-height: 44px;
        background: #0d2942;
        color: #ffffff;
        border: none;
        border-radius: 5px;
        padding: 10px 24px;
        font-weight: 600;
    }

    .nh-find select:disabled,
    .nh-find input:disabled {
        opacity: 1;
        color: #526174;
        background: #ffffff;
        cursor: not-allowed;
    }

    .nh-find button:disabled {
        background: #304960;
        cursor: not-allowed;
    }

    .nh-find small {
        grid-column: 1 / -1;
        text-align: center;
        font-size: 0.85rem;
        color: #526174;
        margin: 0;
        line-height: 1.5;
    }

    /* =====================================
       4. INFRASTRUCTURE SERVICES
       ===================================== */

    .nh h2 {
        text-align: center;
        font: bold clamp(1.55rem, 2.4vw, 2.35rem) Georgia, serif;
        margin: 0;
    }

    .nh-intro {
        text-align: center;
        margin: 10px 0 26px;
        line-height: 1.5;
    }

    .nh-list {
        display: grid;
        grid-template-columns: repeat(6, minmax(0, 1fr));
        gap: 14px;
    }

    .nh-list button {
        border: 1px solid #e1ccac;
        background: #fffbf4;
        border-radius: 10px;
        overflow: hidden;
        padding: 0;
        color: #0d2942;
        display: flex;
        flex-direction: column;
        align-items: stretch;
        transition: border-color 0.2s, box-shadow 0.2s;
    }

    .nh-list button:hover,
    .nh-list button[aria-expanded="true"] {
        border-color: #b36b00;
        box-shadow: 0 4px 12px rgba(13, 41, 66, 0.12);
    }

    .nh-list i {
        font-size: 2.9rem;
        padding: 25px 0;
    }

    .nh-list b {
        background: #fae9cc;
        flex: 1;
        padding: 14px 8px;
        line-height: 1.4;
        display: flex;
        align-items: center;
        justify-content: center;
        text-align: center;
    }

    #nhGuide {
        margin: 18px 0 0;
        padding: 16px;
        background: #ffffff;
        border-left: 4px solid #df9000;
        line-height: 1.6;
    }

    /* =====================================
       5. NOTICES AND RESOURCES
       ===================================== */

    .nh-info {
        display: grid;
        grid-template-columns: repeat(2, minmax(0, 1fr));
        margin-top: 36px;
        gap: 28px;
    }

    .nh-info section {
        border: 1px solid #dadada;
        border-radius: 10px;
        overflow: hidden;
        background: #ffffff;
    }

    .nh-info h3 {
        margin: 0;
        padding: 14px 20px;
        background: #0d2942;
        color: #ffffff;
        font-size: 1.2rem;
    }

    .nh-info i {
        color: #ffbf44;
        margin-right: 8px;
    }

    .nh-info details {
        margin: 0 20px;
        border-bottom: 1px solid #dddddd;
    }

    .nh-info details:last-child {
        border-bottom: none;
    }

    .nh-info summary {
        padding: 14px 0;
        cursor: pointer;
        font-weight: 600;
    }

    .nh-info p {
        margin: 0 0 14px;
        line-height: 1.6;
    }

    .nh-empty-notice {
        padding: 20px;
    }

    /* =====================================
       6. HIGH CONTRAST MODE
       ===================================== */

    .nx-high-contrast .nh,
    .nx-high-contrast .nh * {
        background-color: #000000 !important;
        color: #ffffff !important;
        border-color: #ffffff !important;
    }

    /* =====================================
       7. TABLET RESPONSIVE DESIGN
       ===================================== */

    @media (max-width: 1050px) {

        .nh-list {
            grid-template-columns: repeat(3, minmax(0, 1fr));
        }

        .nh-find {
            grid-template-columns: repeat(2, minmax(0, 1fr));
        }

        .nh-find strong {
            grid-column: 1 / -1;
            border: none;
            padding: 0 0 5px;
        }

        .nh-copy {
            background: linear-gradient(
                90deg,
                #0d2942 28%,
                transparent 85%
            );
        }

        .nh-copy p {
            max-width: 48%;
        }
    }

    /* =====================================
       8. MOBILE RESPONSIVE DESIGN
       ===================================== */

    @media (max-width: 740px) {

        .nh-cover {
            min-height: 0;
        }

        .nh-cover img {
            position: static;
            width: 100%;
            height: clamp(150px, 40vw, 260px);
            display: block;
        }

        .nh-copy {
            background: none;
            min-height: 0;
            padding: 24px 18px 70px;
        }

        .nh-copy p {
            max-width: 100%;
        }

        .nh-controls {
            bottom: 14px;
            right: 18px;
        }

        .nh-find {
            width: 100%;
            margin: 20px auto 28px;
            padding: 16px;
            grid-template-columns: minmax(0, 1fr);
        }

        .nh-find strong {
            white-space: normal;
        }

        .nh-find button {
            width: 100%;
        }

        .nh-info {
            grid-template-columns: minmax(0, 1fr);
            gap: 20px;
        }

        .nh-list {
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 10px;
        }

        .nh-list i {
            font-size: 2rem;
            padding: 20px 0;
        }
    }

    @media (prefers-reduced-motion: reduce) {
        .nh * {
            transition: none !important;
        }
    }
</style>

<div class="nh">

    <!-- SCHOOL BANNER -->

    <section class="nh-cover" aria-label="School photographs">

        <img id="nhPic"
             src='<%= ResolveUrl("~/Assets/Images/Banners/banner-01.jpg") %>'
             alt="Students outside a school" />

        <div class="nh-copy">

            <h1>
                Strengthening
                <strong>Government Schools</strong>
            </h1>

            <p>
                Report infrastructure needs, coordinate support
                and follow improvements at your school.
            </p>

            <a href="#nhServices">
                Explore requirements &#8594;
            </a>

        </div>

        <div class="nh-controls">

            <button type="button"
                    id="nhPrev"
                    aria-label="Previous photo">
                &#10094;
            </button>

            <span id="nhCount">1 / 4</span>

            <button type="button"
                    id="nhNext"
                    aria-label="Next photo">
                &#10095;
            </button>

            <button type="button" id="nhPlay">
                Pause
            </button>

        </div>

    </section>

    <div class="nx-container">

        <!-- FIND A SCHOOL -->

        <section class="nh-find" aria-label="Find a school">

            <strong>
                <i class="fa-solid fa-magnifying-glass"
                   aria-hidden="true"></i>
                Find a School
            </strong>

            <select disabled aria-label="District">
                <option>Select District</option>
            </select>

            <select disabled aria-label="Taluka">
                <option>Select Taluka</option>
            </select>

            <input type="text"
                   disabled
                   placeholder="School name / UDISE code"
                   aria-label="School name or UDISE code" />

            <button type="button" disabled>
                Search
            </button>

            <small>
                School search will be available after
                the directory is connected.
            </small>

        </section>

        <!-- INFRASTRUCTURE SERVICES -->

        <h2 id="nhServices">
            Our Infrastructure Services
        </h2>

        <p class="nh-intro">
            Identify and submit infrastructure requirements
            for government schools.
        </p>

        <div class="nh-list">

            <button type="button"
                    aria-controls="nhGuide"
                    aria-expanded="false"
                    data-tip="Mention the room number, damage and how many classes are affected.">

                <i class="fa-solid fa-chalkboard"
                   aria-hidden="true"></i>

                <b>Classroom Infrastructure</b>

            </button>

            <button type="button"
                    aria-controls="nhGuide"
                    aria-expanded="false"
                    data-tip="Describe the water source, availability and any broken taps or filters.">

                <i class="fa-solid fa-hand-holding-droplet"
                   aria-hidden="true"></i>

                <b>Drinking Water Facility</b>

            </button>

            <button type="button"
                    aria-controls="nhGuide"
                    aria-expanded="false"
                    data-tip="List the total number of toilets, how many work and what needs repair.">

                <i class="fa-solid fa-restroom"
                   aria-hidden="true"></i>

                <b>Sanitation &amp; Toilets</b>

            </button>

            <button type="button"
                    aria-controls="nhGuide"
                    aria-expanded="false"
                    data-tip="List working devices, equipment needed and the classes that will use it.">

                <i class="fa-solid fa-desktop"
                   aria-hidden="true"></i>

                <b>Digital &amp; Learning Resources</b>

            </button>

            <button type="button"
                    aria-controls="nhGuide"
                    aria-expanded="false"
                    data-tip="Identify affected rooms and describe the problem with lights, fans or power supply.">

                <i class="fa-solid fa-lightbulb"
                   aria-hidden="true"></i>

                <b>Electricity &amp; Power</b>

            </button>

            <button type="button"
                    aria-controls="nhGuide"
                    aria-expanded="false"
                    data-tip="Describe the facility, its location and the improvement needed.">

                <i class="fa-solid fa-school"
                   aria-hidden="true"></i>

                <b>Other Infrastructure</b>

            </button>

        </div>

        <p id="nhGuide" hidden aria-live="polite"></p>

        <!-- NOTICES AND IMPORTANT RESOURCES -->

        <div class="nh-info">

            <section>

                <h3>
                    <i class="fa-solid fa-bullhorn"
                       aria-hidden="true"></i>
                    Notices &amp; Updates
                </h3>

                <p class="nh-empty-notice">
                    No notices have been published yet.
                </p>

            </section>

            <section>

                <h3>
                    <i class="fa-regular fa-file-lines"
                       aria-hidden="true"></i>
                    Important Resources
                </h3>

                <details>

                    <summary>
                        School registration checklist
                    </summary>

                    <p>
                        Keep the UDISE code, school address
                        and representative contact details ready.
                    </p>

                </details>

                <details>

                    <summary>
                        Requirement submission guide
                    </summary>

                    <p>
                        Describe the problem, urgency and number
                        of students affected. Use photos of
                        facilities without identifiable students.
                    </p>

                </details>

                <details>

                    <summary>
                        Verification and approval process
                    </summary>

                    <p>
                        A verifier reviews the details and evidence.
                        If clarification is requested, update the
                        details and resubmit.
                    </p>

                </details>

            </section>

        </div>

    </div>

</div>

<!-- HOMEPAGE JAVASCRIPT -->

<script>
(function () {

    const pic = document.getElementById('nhPic');
    const count = document.getElementById('nhCount');
    const playButton = document.getElementById('nhPlay');
    const prev = document.getElementById('nhPrev');
    const next = document.getElementById('nhNext');
    const guide = document.getElementById('nhGuide');

    if (!(pic instanceof HTMLImageElement) ||
        !count ||
        !playButton ||
        !prev ||
        !next ||
        !guide) {
        return;
    }

    let n = 1;
    let timer = 0;

    let play = !window.matchMedia(
        '(prefers-reduced-motion: reduce)'
    ).matches;

    const base = pic.src.substring(
        0,
        pic.src.lastIndexOf('/') + 1
    );

    const descriptions = [
        'Students outside a school',
        'School infrastructure photograph 2',
        'School infrastructure photograph 3',
        'School infrastructure photograph 4'
    ];

    /** @param {number} delta */
    function move(delta = 0) { 

        n = (n + delta + 3) % 4 + 1;

        if (pic instanceof HTMLImageElement) {

            pic.src =
                base + 'banner-0' + n + '.jpg';

            pic.alt = descriptions[n - 1];
        }

        if (count) {
            count.textContent = n + ' / 4';
        }
    }

    function schedule() {

        window.clearInterval(timer);

        if (playButton) {
            playButton.textContent =
                play ? 'Pause' : 'Play';
        }

        if (play) {

            timer = window.setInterval(function () {

                if (!document.hidden) {
                    move(1);
                }

            }, 7000);
        }
    }

    playButton.addEventListener('click', function () {

        play = !play;
        schedule();

    });

    prev.addEventListener('click', function () {

        move(-1);
        schedule();

    });

    next.addEventListener('click', function () {

        move(1);
        schedule();

    });

    schedule();

    const cards =
        document.querySelectorAll('.nh-list button');

    cards.forEach(function (button) {

        button.addEventListener('click', function () {

            const open =
                button.getAttribute('aria-expanded') === 'false';

            cards.forEach(function (card) {

                card.setAttribute(
                    'aria-expanded',
                    'false'
                );

            });

            button.setAttribute(
                'aria-expanded',
                String(open)
            );

            guide.hidden = !open;

            guide.textContent = open
                ? (button.textContent || '').trim() +
                ' — ' +
                (button.getAttribute('data-tip') || '')
                : '';

        });

    });

})();
</script>

</asp:Content>
