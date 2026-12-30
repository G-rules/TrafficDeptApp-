</div>

<footer class="footer">

    <div class="footer-container">

        <!-- LEFT -->

        <div class="footer-brand">

            <h3>Traffic Department System</h3>

            <p>
                Smart traffic management platform for drivers,
                vehicles, violations, fines and reporting.
            </p>

        </div>

        <!-- CENTER -->

        <div class="footer-links">

            <h4>Quick Links</h4>

            <a href="<%= request.getContextPath() %>/app/">
                Dashboard
            </a>

            <a href="<%= request.getContextPath() %>/app/drivers">
                Drivers
            </a>

            <a href="<%= request.getContextPath() %>/app/vehicles">
                Vehicles
            </a>

            <a href="<%= request.getContextPath() %>/app/violations">
                Violations
            </a>

        </div>

        <!-- RIGHT -->

        <div class="footer-contact">

            <h4>System Status</h4>

            <div class="status-box">

                <span class="status-dot"></span>

                <span>All Services Running</span>

            </div>

            <p class="footer-time" id="footerClock"></p>

        </div>

    </div>

    <!-- BOTTOM -->

    <div class="footer-bottom">

        <p>
            &copy; <%= java.time.Year.now() %>
            Traffic Department Management System.
            All Rights Reserved.
        </p>

    </div>

</footer>

</div>

<style>

.footer{

    margin-top:40px;

    background:#ffffff;

    border-top:1px solid #e5e7eb;

    padding:0;

    overflow:hidden;
}

.footer-container{

    display:grid;

    grid-template-columns:
        repeat(auto-fit,minmax(240px,1fr));

    gap:40px;

    padding:40px;
}

/* BRAND */

.footer-brand h3{

    font-size:22px;

    font-weight:800;

    color:#111827;

    margin-bottom:14px;
}

.footer-brand p{

    color:#6b7280;

    line-height:1.7;

    font-size:14px;
}

/* LINKS */

.footer-links h4,
.footer-contact h4{

    font-size:16px;

    font-weight:700;

    color:#111827;

    margin-bottom:16px;
}

.footer-links{

    display:flex;

    flex-direction:column;

    gap:12px;
}

.footer-links a{

    text-decoration:none;

    color:#6b7280;

    font-size:14px;

    transition:.2s;
}

.footer-links a:hover{

    color:#4f46e5;

    padding-left:4px;
}

/* STATUS */

.status-box{

    display:flex;

    align-items:center;

    gap:10px;

    margin-bottom:16px;
}

.status-dot{

    width:10px;

    height:10px;

    border-radius:50%;

    background:#22c55e;

    animation:pulse 1.5s infinite;
}

@keyframes pulse{

    0%{
        transform:scale(1);
        opacity:1;
    }

    50%{
        transform:scale(1.4);
        opacity:.5;
    }

    100%{
        transform:scale(1);
        opacity:1;
    }
}

.footer-contact span{

    color:#111827;

    font-size:14px;

    font-weight:600;
}

.footer-time{

    color:#6b7280;

    font-size:13px;
}

/* BOTTOM */

.footer-bottom{

    border-top:1px solid #e5e7eb;

    padding:18px 40px;

    text-align:center;

    background:#f8fafc;
}

.footer-bottom p{

    color:#64748b;

    font-size:13px;
}

/* RESPONSIVE */

@media(max-width:768px){

    .footer-container{

        padding:30px 20px;
    }

    .footer-bottom{

        padding:18px 20px;
    }
}

</style>

<script>

function updateFooterClock(){

    const now = new Date();

    const time =
        now.toLocaleTimeString([],{
            hour:'2-digit',
            minute:'2-digit',
            second:'2-digit'
        });

    const date =
        now.toLocaleDateString();

    const el =
        document.getElementById("footerClock");

    if(el){

        el.innerHTML =
            date + " | " + time;
    }
}

updateFooterClock();

setInterval(updateFooterClock,1000);

</script>

</body>
</html>