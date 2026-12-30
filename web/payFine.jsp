<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.traffic.dao.TrafficDAO, com.traffic.model.Fine, java.util.*, java.text.SimpleDateFormat"%>
<%!
    private static final long MILLIS_PER_DAY = 24L * 60 * 60 * 1000;

    private Date parseDateSafe(String s, Date fallback) {
        if (s == null || s.trim().length() < 10) return fallback;
        try {
            return new SimpleDateFormat("yyyy-MM-dd").parse(s.trim().substring(0, 10));
        } catch (Exception e) { return fallback; }
    }

    private long daysBetween(Date from, Date to) {
        return (to.getTime() - from.getTime()) / MILLIS_PER_DAY;
    }
%>
<%
    String fineId = request.getParameter("id");
    if (fineId == null || fineId.trim().isEmpty()) fineId = "N/A";

    String ctx = request.getContextPath();

    // ── Load fine from DB ─────────────────────────────────────────
    TrafficDAO dao        = new TrafficDAO();
    Fine       fine       = null;
    String     dbError    = null;

    double originalAmount  = 0;
    double effectiveAmount = 0;
    boolean inWindow       = false;
    long    daysLeft       = 0;
    String  paymentStatus  = "UNPAID";
    String  discountDeadlineStr = "";

    // Strip time from today
    Calendar cal = Calendar.getInstance();
    cal.set(Calendar.HOUR_OF_DAY, 0);
    cal.set(Calendar.MINUTE, 0);
    cal.set(Calendar.SECOND, 0);
    cal.set(Calendar.MILLISECOND, 0);
    Date today = cal.getTime();

    try {
        // getFineById must exist in your DAO — falls back gracefully if not
        java.util.List<Fine> allFines = dao.getAllFines();
        if (allFines != null) {
            for (Fine f : allFines) {
                if (fineId.equalsIgnoreCase(f.getFineId())) { fine = f; break; }
            }
        }

        if (fine != null) {
            originalAmount = fine.getAmount();
            paymentStatus  = fine.getPaymentStatus() != null ? fine.getPaymentStatus() : "UNPAID";

            Date issueDate = parseDateSafe(fine.getDueDate(), today);
            Calendar dc = Calendar.getInstance();
            dc.setTime(issueDate);
            dc.add(Calendar.DAY_OF_YEAR, 32);
            Date discountDeadline = dc.getTime();

            daysLeft  = daysBetween(today, discountDeadline);
            inWindow  = daysLeft >= 0;

            effectiveAmount = ("PAID".equalsIgnoreCase(paymentStatus))
                              ? originalAmount
                              : (inWindow ? originalAmount * 0.50 : originalAmount);

            discountDeadlineStr = new SimpleDateFormat("dd MMM yyyy").format(discountDeadline);
        } else {
            dbError = "Fine not found: " + fineId;
        }
    } catch (Exception e) {
        dbError = e.getMessage();
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Pay Fine</title>

<link href="https://fonts.googleapis.com/css2?family=Bebas+Neue&family=DM+Sans:wght@300;400;500;600;700&display=swap" rel="stylesheet">

<style>

*{
margin:0;
padding:0;
box-sizing:border-box;
}

:root{
--bg:#f4f7fb;
--card:#ffffff;
--border:#e2e8f0;
--text:#0f172a;
--muted:#64748b;
--primary:#2563eb;
--green:#16a34a;
--red:#dc2626;
--orange:#f59e0b;
--shadow:0 10px 30px rgba(15,23,42,.08);
}

body{
font-family:'DM Sans',sans-serif;
background:
linear-gradient(rgba(255,255,255,.92),rgba(255,255,255,.92)),
url('https://images.unsplash.com/photo-1503376780353-7e6692767b70?q=80&w=1600&auto=format&fit=crop');
background-size:cover;
background-position:center;
background-attachment:fixed;
min-height:100vh;
color:var(--text);
}

/* NAVBAR */

#sys-nav{
position:fixed;
top:0;
left:0;
right:0;
z-index:9999;
display:flex;
align-items:center;
justify-content:space-between;
padding:12px 24px;
background:rgba(255,255,255,.92);
backdrop-filter:blur(14px);
border-bottom:1px solid var(--border);
}

.nav-left{
display:flex;
gap:10px;
align-items:center;
}

.nav-btn{
display:inline-flex;
align-items:center;
gap:6px;
padding:10px 18px;
border-radius:999px;
font-size:13px;
font-weight:700;
text-decoration:none;
transition:.25s;
cursor:pointer;
}

.back-btn{
background:#eff6ff;
border:1px solid #bfdbfe;
color:#2563eb;
}

.home-btn{
background:#dcfce7;
border:1px solid #bbf7d0;
color:#15803d;
}

.theme-btn{
background:#fff7ed;
border:1px solid #fed7aa;
color:#ea580c;
}

.nav-btn:hover{
transform:translateY(-2px);
}

/* PAGE */

.page{
padding:120px 20px 50px;
display:flex;
justify-content:center;
align-items:center;
}

/* CARD */

.card{
width:100%;
max-width:760px;
background:rgba(255,255,255,.96);
border:1px solid rgba(255,255,255,.7);
border-radius:32px;
overflow:hidden;
box-shadow:var(--shadow);
backdrop-filter:blur(10px);
}

/* HEADER */

.card-header{
padding:40px;
background:
linear-gradient(135deg,#1e3a8a,#2563eb,#3b82f6);
color:white;
position:relative;
overflow:hidden;
}

.card-header:before{
content:'';
position:absolute;
width:280px;
height:280px;
border-radius:50%;
background:rgba(255,255,255,.08);
right:-100px;
top:-100px;
}

.header-grid{
display:grid;
grid-template-columns:1.1fr .9fr;
gap:30px;
position:relative;
z-index:2;
}

@media(max-width:760px){
.header-grid{
grid-template-columns:1fr;
}
}

.hero-title{
font-family:'Bebas Neue',sans-serif;
font-size:52px;
letter-spacing:.06em;
margin-bottom:14px;
}

.hero-text{
color:#dbeafe;
line-height:1.8;
font-size:15px;
max-width:500px;
}

.fine-box{
background:rgba(255,255,255,.12);
border:1px solid rgba(255,255,255,.18);
padding:26px;
border-radius:24px;
backdrop-filter:blur(8px);
}

.fine-label{
font-size:12px;
letter-spacing:.14em;
text-transform:uppercase;
margin-bottom:10px;
color:#bfdbfe;
font-weight:700;
}

.fine-id{
font-size:26px;
font-weight:800;
margin-bottom:14px;
}

.amount{
font-size:42px;
font-weight:800;
line-height:1;
margin-bottom:10px;
}

.amount-desc{
font-size:13px;
color:#dbeafe;
}

/* BODY */

.card-body{
padding:40px;
}

/* INFO STRIP */

.info-strip{
display:grid;
grid-template-columns:repeat(3,1fr);
gap:18px;
margin-bottom:32px;
}

@media(max-width:700px){
.info-strip{
grid-template-columns:1fr;
}
}

.info-card{
background:#f8fafc;
border:1px solid var(--border);
border-radius:22px;
padding:22px;
}

.info-title{
font-size:12px;
text-transform:uppercase;
letter-spacing:.1em;
color:var(--muted);
font-weight:700;
margin-bottom:12px;
}

.info-value{
font-size:28px;
font-weight:800;
}

.info-red{ color:#dc2626; }

.info-blue{
color:#2563eb;
}

.info-orange{
color:#ea580c;
}

/* FORM */

.form-grid{
display:grid;
grid-template-columns:1fr 1fr;
gap:22px;
}

@media(max-width:700px){
.form-grid{
grid-template-columns:1fr;
}
}

.form-group{
margin-bottom:22px;
}

.form-group.full{
grid-column:1/-1;
}

label{
display:block;
margin-bottom:10px;
font-size:13px;
font-weight:700;
color:#475569;
letter-spacing:.04em;
}

input,
select{
width:100%;
padding:15px 16px;
border-radius:16px;
border:1px solid var(--border);
background:#ffffff;
font-size:15px;
font-family:inherit;
transition:.25s;
outline:none;
}

input:focus,
select:focus{
border-color:#2563eb;
box-shadow:0 0 0 4px rgba(37,99,235,.12);
}

.payment-methods{
display:flex;
gap:14px;
flex-wrap:wrap;
margin-top:6px;
}

.method{
padding:14px 18px;
border-radius:16px;
border:1px solid var(--border);
background:#f8fafc;
font-size:14px;
font-weight:700;
display:flex;
align-items:center;
gap:8px;
}

/* SECURITY */

.security-box{
margin-top:10px;
background:#eff6ff;
border:1px solid #bfdbfe;
padding:18px;
border-radius:18px;
display:flex;
gap:14px;
align-items:flex-start;
margin-bottom:30px;
}

.security-icon{
font-size:24px;
}

.security-box h4{
font-size:15px;
margin-bottom:6px;
color:#1d4ed8;
}

.security-box p{
font-size:13px;
line-height:1.7;
color:#475569;
}

/* BUTTONS */

.button-row{
display:flex;
gap:14px;
flex-wrap:wrap;
margin-top:12px;
}

.btn{
padding:15px 26px;
border-radius:16px;
font-size:14px;
font-weight:800;
text-decoration:none;
border:none;
cursor:pointer;
transition:.25s;
}

.btn-pay{
background:linear-gradient(135deg,#16a34a,#22c55e);
color:white;
box-shadow:0 8px 24px rgba(34,197,94,.25);
}

.btn-pay:hover{
transform:translateY(-3px);
}

.btn-cancel{
background:#fee2e2;
color:#dc2626;
border:1px solid #fecaca;
}

.btn-cancel:hover{
transform:translateY(-3px);
}

/* FOOTER NOTE */

.footer-note{
margin-top:30px;
padding-top:24px;
border-top:1px solid #e2e8f0;
font-size:13px;
line-height:1.8;
color:#64748b;
text-align:center;
}

</style>
</head>

<body>

<!-- NAVBAR -->

<div id="sys-nav">

    <div class="nav-left">

        <button
            onclick="history.back()"
            class="nav-btn back-btn">

            ← Back

        </button>

        <a
            href="<%= ctx %>/"
            class="nav-btn home-btn">

            ⌂ Home

        </a>

    </div>

    <button
        id="themeBtn"
        class="nav-btn theme-btn"
        onclick="toggleTheme()">

        ☀ Theme

    </button>

</div>

<!-- PAGE -->

<div class="page">

<div class="card">

    <!-- HEADER -->

    <div class="card-header">

        <div class="header-grid">

            <div>

                <div class="hero-title">
                    PAY TRAFFIC FINE
                </div>

                <div class="hero-text">
                    Complete your secure payment to settle outstanding
                    traffic fines quickly and safely through the
                    Traffic Department payment portal.
                </div>

            </div>

            <div class="fine-box">

                <div class="fine-label">
                    Fine Reference
                </div>

                <div class="fine-id">
                    <%= fineId %>
                </div>

                <% if (inWindow && !"PAID".equalsIgnoreCase(paymentStatus)) { %>
                <div style="text-decoration:line-through;color:#bfdbfe;font-size:15px;margin-bottom:4px;">
                    R<%= String.format("%,.2f", originalAmount) %>
                </div>
                <% } %>

                <div class="amount">
                    R<%= String.format("%,.2f", effectiveAmount) %>
                </div>

                <div class="amount-desc">
                    <% if ("PAID".equalsIgnoreCase(paymentStatus)) { %>
                        ✅ This fine has been paid
                    <% } else if (inWindow) { %>
                        50% early payment discount applied
                    <% } else { %>
                        ⚠️ Discount window expired — full amount due
                    <% } %>
                </div>

                <% if (inWindow && !"PAID".equalsIgnoreCase(paymentStatus)) { %>
                <div style="margin-top:12px;background:rgba(255,255,255,.15);border-radius:10px;
                            padding:10px 14px;font-size:12px;color:#dbeafe;">
                    ⏳ <strong><%= daysLeft %> day<%= daysLeft != 1 ? "s" : "" %></strong>
                    left to pay at 50% off — deadline <strong><%= discountDeadlineStr %></strong>
                </div>
                <% } else if (!inWindow && !"PAID".equalsIgnoreCase(paymentStatus)) { %>
                <div style="margin-top:12px;background:rgba(220,38,38,.25);border-radius:10px;
                            padding:10px 14px;font-size:12px;color:#fecaca;">
                    🚨 Discount window expired
                    <%= Math.abs(daysLeft) %> day<%= Math.abs(daysLeft) != 1 ? "s" : "" %> ago
                </div>
                <% } %>

            </div>

        </div>

    </div>

    <!-- BODY -->

    <div class="card-body">

        <!-- INFO -->

        <div class="info-strip">

            <div class="info-card">
                <div class="info-title">Payment Status</div>
                <div class="info-value
                    <% if ("PAID".equalsIgnoreCase(paymentStatus)) { %>info-green
                    <% } else if ("PENDING".equalsIgnoreCase(paymentStatus)) { %>info-orange
                    <% } else { %>info-red<% } %>">
                    <%= "PAID".equalsIgnoreCase(paymentStatus) ? "Paid"
                      : "PENDING".equalsIgnoreCase(paymentStatus) ? "Pending"
                      : "Unpaid" %>
                </div>
            </div>

            <div class="info-card">
                <div class="info-title">Amount Due</div>
                <div class="info-value
                    <% if (inWindow && !"PAID".equalsIgnoreCase(paymentStatus)) { %>info-green
                    <% } else if (!inWindow && !"PAID".equalsIgnoreCase(paymentStatus)) { %>info-red
                    <% } else { %>info-blue<% } %>">
                    R<%= String.format("%,.2f", effectiveAmount) %>
                </div>
            </div>

            <div class="info-card">
                <div class="info-title">
                    <% if (inWindow && !"PAID".equalsIgnoreCase(paymentStatus)) { %>
                        Discount Window
                    <% } else { %>
                        Security
                    <% } %>
                </div>
                <div class="info-value
                    <% if (inWindow && !"PAID".equalsIgnoreCase(paymentStatus)) { %>info-green
                    <% } else { %>info-green<% } %>">
                    <% if (inWindow && !"PAID".equalsIgnoreCase(paymentStatus)) { %>
                        <%= daysLeft %> day<%= daysLeft != 1 ? "s" : "" %> left
                    <% } else { %>
                        Secure
                    <% } %>
                </div>
            </div>

        </div>

        <!-- DB ERROR -->
        <% if (dbError != null) { %>
        <div style="background:#fee2e2;color:#991b1b;border:1px solid #fca5a5;
                    border-radius:14px;padding:16px 20px;margin-bottom:24px;font-size:14px;">
            ⚠️ <%= dbError %>
        </div>
        <% } %>

        <!-- ALREADY PAID -->
        <% if ("PAID".equalsIgnoreCase(paymentStatus)) { %>
        <div style="background:#dcfce7;color:#166534;border:1px solid #86efac;
                    border-radius:14px;padding:20px;margin-bottom:24px;font-size:15px;text-align:center;">
            ✅ <strong>This fine has already been paid.</strong><br>
            <a href="<%= ctx %>/app/user-dashboard"
               style="color:#16a34a;font-weight:700;text-decoration:underline;margin-top:8px;display:inline-block;">
               ← Return to Dashboard
            </a>
        </div>
        <% } else { %>

        <div class="form-group">

            <label>
                Accepted Payment Methods
            </label>

            <div class="payment-methods">

                <div class="method">
                    💳 Visa
                </div>

                <div class="method">
                    💳 MasterCard
                </div>

                <div class="method">
                    🏦 Debit Card
                </div>

            </div>

        </div>

        <!-- FORM -->

        <form action="PaymentServlet" method="post">

            <input type="hidden" name="fineId" value="<%= fineId %>">
            <input type="hidden" name="amountPaid" value="<%= String.format("%.2f", effectiveAmount) %>">

            <div class="form-grid">

                <div class="form-group full">

                    <label>
                        Card Holder Name
                    </label>

                    <input
                        type="text" id="cardName" name="cardName" placeholder="Enter card holder name" pattern="[A-Za-z ]{3,50}" title="Enter a valid card holder name" required>

                </div>

                <div class="form-group full">

                    <label>
                        Card Number
                    </label>

                    <input
                        type="text" id="cardNumber" name="cardNumber" maxlength="19" placeholder="1234 5678 9012 3456" pattern="([0-9]{4} ?){4}" title="Enter a valid 16-digit card number" required>

                </div>

                <div class="form-group">

                    <label>
                        Expiry Date
                    </label>

                    <input
                        type="month" id="expiry" name="expiry" required>

                </div>

                <div class="form-group">

                    <label>
                        CVV
                    </label>

                    <input
                        type="password" id="cvv" name="cvv" maxlength="4" pattern="[0-9]{3,4}" title="CVV must be 3 or 4 digits" placeholder="***" required>

                </div>

            </div>

            <!-- SECURITY -->

            <div class="security-box">

                <div class="security-icon">
                    🔒
                </div>

                <div>

                    <h4>
                        Secure Payment Protection
                    </h4>

                    <p>
                        All transactions are encrypted and securely processed.
                        Your banking information is protected using advanced
                        payment security protocols.
                    </p>

                </div>

            </div>

            <!-- BUTTONS -->

            <div class="button-row">

                <button
                    type="submit"
                    class="btn btn-pay">

                    Pay Now

                </button>

                <a
                    href="<%= ctx %>/app/user-dashboard"
                    class="btn btn-cancel">

                    Cancel

                </a>

            </div>

        </form>

        <div class="footer-note">
            Traffic Department Online Payment Portal •
            Fast • Secure • Reliable
        </div>

        <% } /* end else not PAID */ %>

    </div>

</div>

</div>

<script>

function toggleTheme(){

    const body=document.body;
    const card=document.querySelector('.card');

    if(body.classList.contains('dark')){

        body.classList.remove('dark');

        body.style.background=
        "linear-gradient(rgba(255,255,255,.92),rgba(255,255,255,.92)),url('https://images.unsplash.com/photo-1503376780353-7e6692767b70?q=80&w=1600&auto=format&fit=crop')";

        body.style.color="#0f172a";

        card.style.background="rgba(255,255,255,.96)";

    }else{

        body.classList.add('dark');

        body.style.background="#0f172a";

        body.style.color="#ffffff";

        card.style.background="#111827";
    }
}

</script>


<script>
document.addEventListener("DOMContentLoaded", function(){

    const expiryField = document.getElementById("expiry");
    const today = new Date();
    const minMonth = today.getFullYear() + "-" + String(today.getMonth()+1).padStart(2,"0");
    if(expiryField) expiryField.min = minMonth;

    const cardInput = document.getElementById("cardNumber");
    if(cardInput){
        cardInput.addEventListener("input", function(){
            let value = this.value.replace(/\D/g,'');
            value = value.match(/.{1,4}/g)?.join(' ') || '';
            this.value = value;
        });
    }

    const form = document.querySelector("form");
    if(form){
        form.addEventListener("submit", function(e){
            const card = document.getElementById("cardNumber").value.replace(/\s/g,'');
            if(card.length !== 16){
                alert("Card number must contain exactly 16 digits.");
                e.preventDefault();
            }
        });
    }
});
</script>

</body>
</html>