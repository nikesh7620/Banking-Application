<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    response.setHeader("Cache-Control","no-cache, no-store, must-revalidate");
    response.setHeader("Pragma","no-cache");
    response.setDateHeader("Expires", 0);

    // Fetch server response and code
    String responseMessage = (String) session.getAttribute("responseMessage");
    String responseCode = (String) session.getAttribute("responseCode");

    // Populate fields ONLY if there was an error (responseCode == "1")
    String emailVal = null;
    String mobileVal = null;
    String aadhaarVal = null;
    String passwordVal = null;
    if ("1".equals(responseCode)) {
        emailVal = (String) session.getAttribute("email");
        mobileVal = (String) session.getAttribute("mobile");
        aadhaarVal = (String) session.getAttribute("aadhaar");
        passwordVal = (String) session.getAttribute("userPassword");
    }

    // Clear session attributes after fetching
    session.removeAttribute("responseMessage");
    session.removeAttribute("responseCode");
    session.removeAttribute("email");
    session.removeAttribute("mobile");
    session.removeAttribute("aadhaar");
    session.removeAttribute("userPassword");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Create Account | Saamsha Technologies</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>

    <!-- Bootstrap & Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" rel="stylesheet">

    <!-- Bank Login CSS -->
    <link rel="stylesheet" href="BankLogin.css" />

    <!-- Input & Modal Styles -->
    <style>
        /* Input icons and validation */
        .input-icon { position: absolute; top: 50%; left: 15px; transform: translateY(-50%); color: #1e40af; z-index: 2; }
        .input-group { position: relative; }
        #email, #mobile, #aadhaar, #password { padding-left: 40px; }

        .invalid-feedback { display: none; font-size: 0.85rem; }
        .is-invalid + .invalid-feedback { display: block; }
        .form-control.is-invalid { background-image: none !important; }

        /* Loader CSS */
        #pageLoader {
            position: fixed;
            width: 100%;
            height: 100%;
            background: rgba(255,255,255,0.9);
            top: 0;
            left: 0;
            z-index: 9999;
            display: table;
        }
        #loaderContent {
            display: table-cell;
            vertical-align: middle;
            text-align: center;
        }
        .fountainG { display: inline-block; width: 18px; height: 18px; margin: 3px; border-radius: 50%; animation: bounce 1.5s infinite ease-in-out; }
        .fountainG:nth-child(1) { background-color: #0f172a; animation-delay: 0s; }
        .fountainG:nth-child(2) { background-color: #1e3a8a; animation-delay: 0.2s; }
        .fountainG:nth-child(3) { background-color: #0f172a; animation-delay: 0.4s; }
        .fountainG:nth-child(4) { background-color: #1e3a8a; animation-delay: 0.6s; }
        @keyframes bounce { 0%,80%,100% { transform: scale(0); } 40% { transform: scale(1); } }
        #loaderContent div:last-child { margin-top: 15px; font-family: sans-serif; color: #1e3a8a; font-size: 1.1rem; }

        /* Modal Styles */
        #messageModal .modal-dialog { max-width: 380px; }
        #messageModal .modal-content { border-radius: 14px; border: none; box-shadow: 0 10px 25px rgba(0, 0, 0, 0.35); overflow: hidden; }
        #messageModal .modal-header { background: linear-gradient(135deg, #0f172a, #1e3a8a); color: #fff; border-bottom: none; padding: 12px 16px; justify-content: center; }
        #messageModal .modal-title { font-weight: 700; font-size: 1.1rem; }
        #messageModal .btn-close { position: absolute; right: 12px; top: 12px; filter: invert(1); opacity: 0.9; }
        #messageModal .modal-body { background-color: #f7faff; font-size: 0.95rem; color: #003b66; text-align: center; padding: 20px 15px; }
        #messageModal .modal-footer { background-color: #f7faff; border-top: none; justify-content: center; padding-bottom: 15px; }
        #messageModal .btn-primary { background: #0a6ebd; border: none; padding: 8px 28px; font-size: 14px; border-radius: 6px; }
        #messageModal .btn-primary:hover { background: #074f8c; }
    </style>
</head>
<body>

<!-- Loader HTML -->
<div id="pageLoader" style="display:none;">
    <div id="loaderContent">
        <div class="fountainG"></div>
        <div class="fountainG"></div>
        <div class="fountainG"></div>
        <div class="fountainG"></div>
        <div>Processing...</div>
    </div>
</div>

<div class="bank-login-card">

    <!-- Header -->
    <div class="bank-header">
        <i class="fas fa-user-plus bank-logo"></i>
        <div class="bank-title">Create New Account</div>
        <div class="bank-subtitle">Enter your details to register</div>
    </div>

    <!-- Create Account Form -->
    <form method="post" action="CreateAccount" id="createAccountForm" novalidate>
        <!-- Email -->
        <div class="mb-3 input-group">
            <i class="fas fa-envelope input-icon"></i>
            <input type="email" name="email" id="email" class="form-control"
                   placeholder="Email Address" maxlength="50"
                   value="<%= emailVal != null ? emailVal : "" %>">
            <div class="invalid-feedback" id="emailError">Please enter a valid email address</div>
        </div>

        <!-- Mobile -->
        <div class="mb-3 input-group">
            <i class="fas fa-mobile-alt input-icon"></i>
            <input type="text" name="mobile" id="mobile" class="form-control"
                   placeholder="Mobile Number" maxlength="10"
                   value="<%= mobileVal != null ? mobileVal : "" %>">
            <div class="invalid-feedback" id="mobileError">Mobile number must contain exactly 10 digits</div>
        </div>

        <!-- Aadhaar -->
        <div class="mb-3 input-group">
            <i class="fas fa-id-card input-icon"></i>
            <input type="text" name="aadhaar" id="aadhaar" class="form-control"
                   placeholder="Aadhaar ID" maxlength="12"
                   value="<%= aadhaarVal != null ? aadhaarVal : "" %>">
            <div class="invalid-feedback" id="aadhaarError">Aadhaar number must contain exactly 12 digits</div>
        </div>

        <!-- Password -->
        <div class="mb-3 input-group">
            <i class="fas fa-lock input-icon"></i>
            <input type="password" name="userPassword" id="password" class="form-control"
                   placeholder="Password" maxlength="8"
                   value="<%= passwordVal != null ? passwordVal : "" %>">
            <div class="invalid-feedback" id="passwordError">Password is required</div>
        </div>

        <!-- Show Password -->
        <div class="form-check mb-3">
            <input class="form-check-input" type="checkbox" id="showPasswordCheck">
            <label class="form-check-label" for="showPasswordCheck">Show Password</label>
        </div>

        <button type="submit" class="btn btn-bank-login mt-2">Create Account</button>
    </form>

    <!-- Back to Login -->
    <div class="create-account mt-3">
        <a href="Login.jsp">← Back to Login</a>
    </div>

    <div class="bank-footer">
        © 2026 Saamsha Technologies · Secure Banking
    </div>

</div>

<!-- New Message Modal -->
<div class="modal fade" id="messageModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Message</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body"></div>
            <div class="modal-footer">
                <button type="button" class="btn btn-primary" data-bs-dismiss="modal">OK</button>
            </div>
        </div>
    </div>
</div>

<!-- JS for Bootstrap & Form Validation -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    const email = document.getElementById("email");
    const mobile = document.getElementById("mobile");
    const aadhaar = document.getElementById("aadhaar");
    const passwordField = document.getElementById("password");
    const showPasswordCheck = document.getElementById("showPasswordCheck");
    const form = document.getElementById("createAccountForm");
    const pageLoader = document.getElementById("pageLoader");

    const emailError = document.getElementById("emailError");
    const mobileError = document.getElementById("mobileError");
    const aadhaarError = document.getElementById("aadhaarError");
    const passwordError = document.getElementById("passwordError");

    // Show/Hide password toggle
    showPasswordCheck.addEventListener("change", () => {
        passwordField.type = showPasswordCheck.checked ? "text" : "password";
    });

    // Clear validation on input
    [email, mobile, aadhaar, passwordField].forEach(field => {
        field.addEventListener("input", () => field.classList.remove("is-invalid"));
    });

    // Form validation + show loader
    form.addEventListener("submit", function(event) {
        let firstInvalid = null;
        [email, mobile, aadhaar, passwordField].forEach(f => f.classList.remove("is-invalid"));

        const emailVal = email.value.trim();
        if (emailVal === '') { emailError.textContent = "Email is required"; email.classList.add("is-invalid"); firstInvalid = firstInvalid || email; }
        else if (!/^\S+@\S+\.\S+$/.test(emailVal)) { emailError.textContent = "Please enter a valid email address"; email.classList.add("is-invalid"); firstInvalid = firstInvalid || email; }

        const mobileVal = mobile.value.trim();
        if (!firstInvalid) {
            if (mobileVal === '') { mobileError.textContent = "Mobile number is required"; mobile.classList.add("is-invalid"); firstInvalid = mobile; }
            else if (!/^\d{10}$/.test(mobileVal)) { mobileError.textContent = "Mobile number must contain exactly 10 digits"; mobile.classList.add("is-invalid"); firstInvalid = mobile; }
        }

        const aadhaarVal = aadhaar.value.trim();
        if (!firstInvalid) {
            if (aadhaarVal === '') { aadhaarError.textContent = "Aadhaar number is required"; aadhaar.classList.add("is-invalid"); firstInvalid = aadhaar; }
            else if (!/^\d{12}$/.test(aadhaarVal)) { aadhaarError.textContent = "Aadhaar number must contain exactly 12 digits"; aadhaar.classList.add("is-invalid"); firstInvalid = aadhaar; }
        }

        const passwordVal = passwordField.value.trim();
        if (!firstInvalid && passwordVal === '') { passwordError.textContent = "Password is required"; passwordField.classList.add("is-invalid"); firstInvalid = passwordField; }

        if (firstInvalid) { 
            firstInvalid.focus(); 
            event.preventDefault(); 
        } else {
            // Show loader if form is valid
            pageLoader.style.display = "table";
        }
    });

    // Show server message in modal
    document.addEventListener("DOMContentLoaded", function() {
        var msg = '<%= responseMessage != null ? responseMessage.replace("\"", "&quot;") : "" %>';
        if (msg) {
            var modalBody = document.querySelector('#messageModal .modal-body');
            modalBody.textContent = msg;

            var messageModal = new bootstrap.Modal(document.getElementById('messageModal'));
            messageModal.show();

            // Clear fields on success
            if (`<%= responseCode != null ? responseCode : "" %>` !== "1") {
                email.value = "";
                mobile.value = "";
                aadhaar.value = "";
                passwordField.value = "";
                showPasswordCheck.checked = false;
            }
        }
    });
</script>

</body>
</html>
