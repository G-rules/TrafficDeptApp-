<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String fineId = request.getParameter("id");
    if (fineId == null || fineId.trim().isEmpty()) {
        fineId = "N/A";
    }

    String errorMsg = request.getParameter("error");
    String ctx = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Appeal Fine | Traffic Department</title>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet"/>

<style>

*{
    margin:0;
    padding:0;
    box-sizing:border-box;
}

:root{

    --primary:#2563eb;
    --primary-dark:#1d4ed8;
    --primary-light:#dbeafe;

    --danger:#dc2626;
    --danger-light:#fee2e2;

    --success:#16a34a;

    --warning:#d97706;

    --dark:#0f172a;
    --text:#1e293b;
    --muted:#64748b;

    --border:#e2e8f0;

    --surface:#ffffff;
    --bg:#f8fafc;
}

body{

    min-height:100vh;

    font-family:'Poppins',sans-serif;

    color:var(--text);

    background:
        linear-gradient(
            rgba(255,255,255,.92),
            rgba(255,255,255,.94)
        ),
        url('https://images.unsplash.com/photo-1502877338535-766e1452684a?q=80&w=1800&auto=format&fit=crop');

    background-size:cover;
    background-position:center;
    background-attachment:fixed;
}

/* OVERLAY */

.page-overlay{

    position:fixed;
    inset:0;

    background:
        radial-gradient(
            circle at top right,
            rgba(37,99,235,.12),
            transparent 35%
        );

    pointer-events:none;
}

/* NAVBAR */

.topbar{

    position:fixed;
    top:0;
    left:0;
    right:0;

    z-index:999;

    height:78px;

    background:rgba(255,255,255,.88);

    backdrop-filter:blur(14px);

    border-bottom:1px solid rgba(226,232,240,.8);

    display:flex;
    align-items:center;
    justify-content:space-between;

    padding:0 34px;
}

.brand{

    display:flex;
    align-items:center;
    gap:14px;
}

.brand-icon{

    width:52px;
    height:52px;

    border-radius:18px;

    background:
        linear-gradient(
            135deg,
            #2563eb,
            #4f46e5
        );

    display:flex;
    align-items:center;
    justify-content:center;

    color:white;

    font-size:24px;

    box-shadow:
        0 10px 25px
        rgba(37,99,235,.25);
}

.brand-text h2{

    font-size:18px;
    font-weight:800;

    color:var(--dark);
}

.brand-text p{

    font-size:12px;
    color:var(--muted);
}

.nav-actions{

    display:flex;
    align-items:center;
    gap:12px;
}

.nav-btn{

    text-decoration:none;

    padding:12px 18px;

    border-radius:14px;

    font-size:14px;
    font-weight:600;

    transition:.25s;
}

.back-btn{

    background:#eff6ff;
    color:#2563eb;
}

.home-btn{

    background:#f1f5f9;
    color:#0f172a;
}

.nav-btn:hover{

    transform:translateY(-2px);
}

/* PAGE */

.page-wrap{

    position:relative;
    z-index:1;

    min-height:100vh;

    display:flex;
    align-items:center;
    justify-content:center;

    padding:
        130px 20px
        60px;
}

/* MAIN CARD */

.main-card{

    width:100%;
    max-width:760px;

    background:rgba(255,255,255,.92);

    backdrop-filter:blur(12px);

    border:1px solid rgba(255,255,255,.7);

    border-radius:34px;

    overflow:hidden;

    box-shadow:
        0 25px 70px
        rgba(15,23,42,.12);

    animation:fadeUp .5s ease;
}

@keyframes fadeUp{

    from{
        opacity:0;
        transform:translateY(30px);
    }

    to{
        opacity:1;
        transform:translateY(0);
    }
}

/* HEADER */

.card-hero{

    position:relative;

    padding:42px;

    background:
        linear-gradient(
            135deg,
            #2563eb,
            #4f46e5
        );

    color:white;

    overflow:hidden;
}

.card-hero::before{

    content:'';

    position:absolute;

    width:320px;
    height:320px;

    border-radius:50%;

    background:rgba(255,255,255,.08);

    top:-120px;
    right:-80px;
}

.hero-content{

    position:relative;
    z-index:2;
}

.hero-badge{

    display:inline-flex;
    align-items:center;
    gap:10px;

    padding:10px 16px;

    border-radius:999px;

    background:rgba(255,255,255,.14);

    font-size:13px;
    font-weight:600;

    margin-bottom:22px;
}

.hero-title{

    font-size:42px;
    font-weight:800;

    line-height:1.05;

    margin-bottom:12px;
}

.hero-text{

    max-width:580px;

    line-height:1.8;

    color:rgba(255,255,255,.9);

    font-size:15px;
}

/* BODY */

.card-body{

    padding:38px;
}

/* FINE REF */

.fine-box{

    background:#f8fafc;

    border:1px solid var(--border);

    border-radius:22px;

    padding:24px;

    margin-bottom:28px;

    display:flex;
    align-items:center;
    justify-content:space-between;

    flex-wrap:wrap;
    gap:20px;
}

.fine-left{

    display:flex;
    align-items:center;
    gap:18px;
}

.fine-icon{

    width:58px;
    height:58px;

    border-radius:18px;

    background:#dbeafe;

    display:flex;
    align-items:center;
    justify-content:center;

    font-size:26px;
}

.fine-info h3{

    font-size:14px;

    text-transform:uppercase;

    letter-spacing:.08em;

    color:var(--muted);

    margin-bottom:6px;
}

.fine-info p{

    font-size:22px;
    font-weight:800;

    color:var(--dark);
}

.fine-status{

    padding:12px 18px;

    border-radius:999px;

    background:#fee2e2;

    color:#dc2626;

    font-size:13px;
    font-weight:700;
}

/* ERROR */

.error-box{

    background:#fee2e2;

    border:1px solid #fecaca;

    color:#b91c1c;

    border-radius:18px;

    padding:18px 20px;

    margin-bottom:24px;

    line-height:1.6;

    font-size:14px;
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

    margin-bottom:24px;
}

.full{

    grid-column:1/-1;
}

.form-label{

    display:block;

    margin-bottom:10px;

    font-size:13px;
    font-weight:700;

    color:#334155;

    text-transform:uppercase;

    letter-spacing:.06em;
}

.req{

    color:#dc2626;
}

.form-control{

    width:100%;

    padding:15px 18px;

    border-radius:16px;

    border:1.5px solid #dbe2ea;

    background:white;

    font-size:15px;

    color:#0f172a;

    transition:.25s;

    font-family:'Poppins',sans-serif;
}

.form-control:focus{

    outline:none;

    border-color:#2563eb;

    box-shadow:
        0 0 0 5px
        rgba(37,99,235,.12);
}

textarea.form-control{

    min-height:170px;

    resize:vertical;
}

.help-text{

    margin-top:8px;

    font-size:12px;

    color:#64748b;

    line-height:1.5;
}

.error-text{

    margin-top:8px;

    font-size:12px;

    color:#dc2626;

    display:none;
}

.invalid{

    border-color:#dc2626 !important;

    box-shadow:
        0 0 0 4px
        rgba(220,38,38,.1) !important;
}

/* CHARACTER COUNT */

.char-wrap{

    margin-top:8px;

    display:flex;
    justify-content:flex-end;
}

.char-count{

    font-size:12px;
    color:#64748b;
}

.char-count.warn{

    color:#d97706;
}

.char-count.over{

    color:#dc2626;
}

/* INFO STRIP */

.info-strip{

    margin:10px 0 28px;

    display:grid;

    grid-template-columns:
        repeat(auto-fit,minmax(180px,1fr));

    gap:16px;
}

.info-card{

    background:#f8fafc;

    border:1px solid var(--border);

    border-radius:20px;

    padding:20px;
}

.info-card h4{

    font-size:12px;

    color:#64748b;

    text-transform:uppercase;

    letter-spacing:.08em;

    margin-bottom:10px;
}

.info-card p{

    font-size:16px;
    font-weight:700;

    color:#0f172a;

    line-height:1.5;
}

/* BUTTONS */

.btn-row{

    display:flex;
    gap:16px;

    margin-top:12px;

    flex-wrap:wrap;
}

.btn{

    flex:1;

    min-width:180px;

    padding:16px 20px;

    border:none;

    border-radius:18px;

    font-size:15px;
    font-weight:700;

    cursor:pointer;

    transition:.25s;

    text-decoration:none;

    display:flex;
    align-items:center;
    justify-content:center;
    gap:10px;
}

.btn-primary{

    background:
        linear-gradient(
            135deg,
            #2563eb,
            #4f46e5
        );

    color:white;

    box-shadow:
        0 12px 28px
        rgba(37,99,235,.25);
}

.btn-primary:hover{

    transform:translateY(-3px);
}

.btn-secondary{

    background:#f1f5f9;

    color:#0f172a;
}

.btn-secondary:hover{

    background:#e2e8f0;
}

/* FOOT NOTE */

.note{

    margin-top:28px;

    padding:22px;

    border-radius:20px;

    background:#eff6ff;

    border:1px solid #bfdbfe;

    color:#1e40af;

    line-height:1.7;

    font-size:14px;
}

</style>
</head>

<body>

<div class="page-overlay"></div>

<!-- NAVBAR -->

<div class="topbar">

    <div class="brand">

        <div class="brand-icon">
            ⚖️
        </div>

        <div class="brand-text">

            <h2>
                Traffic Department
            </h2>

            <p>
                Fine Appeal System
            </p>

        </div>

    </div>

    <div class="nav-actions">

        <a href="javascript:history.back()"
           class="nav-btn back-btn">
            ← Back
        </a>

        <a href="<%= ctx %>/"
           class="nav-btn home-btn">
            ⌂ Home
        </a>

    </div>

</div>

<!-- PAGE -->

<div class="page-wrap">

    <div class="main-card">

        <!-- HERO -->

        <div class="card-hero">

            <div class="hero-content">

                <div class="hero-badge">
                    🚦 Appeal Request Portal
                </div>

                <div class="hero-title">
                    Submit Fine Appeal
                </div>

                <div class="hero-text">
                    Complete the form below to formally appeal
                    your traffic fine. Your request will be
                    reviewed by the Traffic Department Appeals Unit.
                </div>

            </div>

        </div>

        <!-- BODY -->

        <div class="card-body">

            <!-- FINE -->

            <div class="fine-box">

                <div class="fine-left">

                    <div class="fine-icon">
                        📄
                    </div>

                    <div class="fine-info">

                        <h3>
                            Fine Reference
                        </h3>

                        <p>
                            <%= fineId %>
                        </p>

                    </div>

                </div>

                <div class="fine-status">
                    UNDER REVIEW
                </div>

            </div>

            <% if(errorMsg != null && !errorMsg.trim().isEmpty()){ %>

            <div class="error-box">

                ⚠️
                <%= java.net.URLDecoder.decode(errorMsg,"UTF-8") %>

            </div>

            <% } %>

            <!-- INFO STRIP -->

            <div class="info-strip">

                <div class="info-card">

                    <h4>
                        Appeal Processing
                    </h4>

                    <p>
                        Usually reviewed within
                        7 business days.
                    </p>

                </div>

                <div class="info-card">

                    <h4>
                        Required Evidence
                    </h4>

                    <p>
                        Provide accurate details
                        and supporting explanation.
                    </p>

                </div>

                <div class="info-card">

                    <h4>
                        Contact Verification
                    </h4>

                    <p>
                        Ensure your phone number
                        is active and correct.
                    </p>

                </div>

            </div>

            <!-- FORM -->

            <form id="appealForm"
                  action="<%= ctx %>/AppealServlet"
                  method="post"
                  novalidate>

                <input type="hidden"
                       name="fineId"
                       value="<%= fineId %>">

                <div class="form-grid">

                    <!-- REASON -->

                    <div class="form-group full">

                        <label class="form-label">

                            Appeal Reason
                            <span class="req">*</span>

                        </label>

                        <select name="reason"
                                id="reason"
                                class="form-control">

                            <option value="">
                                Select a reason
                            </option>

                            <option value="Wrongfully Issued">
                                Wrongfully Issued
                            </option>

                            <option value="Vehicle Was Not Mine">
                                Vehicle Was Not Mine
                            </option>

                            <option value="Emergency Situation">
                                Emergency Situation
                            </option>

                            <option value="Incorrect Details on Fine">
                                Incorrect Details on Fine
                            </option>

                            <option value="Other">
                                Other
                            </option>

                        </select>

                        <div class="error-text"
                             id="reason-error">

                            Please select an appeal reason.

                        </div>

                    </div>

                    <!-- PHONE -->

                    <div class="form-group">

                        <label class="form-label">

                            Contact Number
                            <span class="req">*</span>

                        </label>

                        <input type="tel"
                               name="phone"
                               id="phone"
                               class="form-control"
                               maxlength="15"
                               placeholder="0712345678">

                        <div class="help-text">

                            Digits only.
                            Minimum 7 digits,
                            maximum 15 digits.

                        </div>

                        <div class="error-text"
                             id="phone-error">

                            Invalid phone number.

                        </div>

                    </div>

                    <!-- EMAIL -->

                    <div class="form-group">

                        <label class="form-label">
                            Additional Contact
                        </label>

                        <input type="text"
                               class="form-control"
                               placeholder="Optional reference or email">

                    </div>

                    <!-- DESCRIPTION -->

                    <div class="form-group full">

                        <label class="form-label">

                            Appeal Description
                            <span class="req">*</span>

                        </label>

                        <textarea
                            name="description"
                            id="description"
                            class="form-control"
                            placeholder="Provide a full explanation regarding why this fine should be reviewed or dismissed. Include dates, evidence, and relevant details."></textarea>

                        <div class="char-wrap">

                            <div class="char-count"
                                 id="charCount">

                                0 / 1000

                            </div>

                        </div>

                        <div class="error-text"
                             id="description-error">

                            Description must contain
                            at least 20 characters.

                        </div>

                    </div>

                </div>

                <!-- BUTTONS -->

                <div class="btn-row">

                    <button type="submit"
                            class="btn btn-primary">

                        🚀 Submit Appeal

                    </button>

                    <a href="<%= ctx %>/app/user-dashboard"
                       class="btn btn-secondary">

                        Cancel

                    </a>

                </div>

            </form>

            <!-- NOTE -->

            <div class="note">

                <strong>
                    Important:
                </strong>

                Submitting false information may result
                in rejection of your appeal or further
                legal action. Ensure all information
                supplied is truthful and accurate.

            </div>

        </div>

    </div>

</div>

<!-- SCRIPT -->

<script>

function showError(id, show){

    const field =
        document.getElementById(id);

    const error =
        document.getElementById(id + "-error");

    if(show){

        field.classList.add("invalid");
        error.style.display = "block";

    }else{

        field.classList.remove("invalid");
        error.style.display = "none";
    }
}

function validateReason(){

    const val =
        document.getElementById("reason").value;

    const ok =
        val.trim() !== "";

    showError("reason", !ok);

    return ok;
}

function validatePhone(){

    const field =
        document.getElementById("phone");

    field.value =
        field.value.replace(/[^0-9]/g,'');

    const ok =
        /^[0-9]{7,15}$/.test(field.value);

    showError("phone", !ok);

    return ok;
}

function validateDescription(){

    const field =
        document.getElementById("description");

    const len =
        field.value.trim().length;

    const ok =
        len >= 20 &&
        len <= 1000;

    showError("description", !ok);

    return ok;
}

/* CHAR COUNT */

document
.getElementById("description")
.addEventListener("input", function(){

    const len = this.value.length;

    const count =
        document.getElementById("charCount");

    count.innerHTML =
        len + " / 1000";

    count.className =
        "char-count";

    if(len > 800){
        count.classList.add("warn");
    }

    if(len > 1000){
        count.classList.remove("warn");
        count.classList.add("over");
    }
});

/* EVENTS */

document
.getElementById("reason")
.addEventListener("change",
validateReason);

document
.getElementById("phone")
.addEventListener("blur",
validatePhone);

document
.getElementById("description")
.addEventListener("blur",
validateDescription);

/* SUBMIT */

document
.getElementById("appealForm")
.addEventListener("submit", function(e){

    const ok =
        validateReason() &
        validatePhone() &
        validateDescription();

    if(!ok){

        e.preventDefault();

        const first =
            document.querySelector(".invalid");

        if(first){

            first.scrollIntoView({
                behavior:"smooth",
                block:"center"
            });
        }
    }
});

</script>

</body>
</html>