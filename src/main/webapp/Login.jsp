<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
response.setHeader("Cache-Control","no-cache, no-store, must-revalidate");
response.setHeader("Pragma","no-cache");
response.setDateHeader("Expires", 0);

/* Handle logout safely */
if ("true".equals(request.getParameter("logout"))) {
    if (session != null) {
        session.invalidate();
    }
    session = request.getSession(true);
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Secure Login | Saamsha Technologies</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>

    <!-- Bootstrap & Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" rel="stylesheet">

    <!-- Bank Login CSS -->
    <link rel="stylesheet" href="BankLogin.css" />

    <!-- Loader CSS -->
    <style>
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

        /* 4-dot bouncing animation */
        .fountainG {
            display: inline-block;
            width: 18px;
            height: 18px;
            margin: 3px;
            border-radius: 50%;
            animation: bounce 1.5s infinite ease-in-out;
        }

        /* Alternate colors #0f172a and #1e3a8a */
        .fountainG:nth-child(1) { background-color: #0f172a; animation-delay: 0s; }
        .fountainG:nth-child(2) { background-color: #1e3a8a; animation-delay: 0.2s; }
        .fountainG:nth-child(3) { background-color: #0f172a; animation-delay: 0.4s; }
        .fountainG:nth-child(4) { background-color: #1e3a8a; animation-delay: 0.6s; }

        @keyframes bounce {
            0%, 80%, 100% { transform: scale(0); }
            40% { transform: scale(1); }
        }

        /* Processing Login text color */
        #loaderContent div:last-child {
            margin-top: 15px;
            font-family: sans-serif;
            color: #1e3a8a;
        }
    </style>
</head>

<body>

<!-- Full-page loader -->
<div id="pageLoader" style="display:none;">
    <div id="loaderContent">
        <div class="fountainG"></div>
        <div class="fountainG"></div>
        <div class="fountainG"></div>
        <div class="fountainG"></div>
        <div>Processing Login...</div>
    </div>
</div>

<div class="bank-login-card">

    <!-- Bank Header -->
    <div class="bank-header">
        <i class="fas fa-university bank-logo"></i>
        <div class="bank-title">Saamsha Technologies</div>
        <div class="bank-subtitle">Secure Internet Banking</div>
    </div>

    <!-- Login Form -->
    <form method="post" action="ValidateCredentials">

        <div class="mb-3 input-group">
            <i class="fas fa-user input-icon"></i>
            <input type="text"
                   name="userId"
                   class="form-control"
                   placeholder="Customer ID"
                   required
                   maxlength="5">
        </div>

        <div class="mb-3 input-group">
            <i class="fas fa-lock input-icon"></i>
            <input type="password"
                   name="password"
                   class="form-control"
                   placeholder="Password"
                   required
                   maxlength="8">
        </div>

        <button type="submit" class="btn btn-bank-login mt-3">
            Login 
        </button>

        <!-- Extra Options -->
        <div class="login-links mt-3 d-flex flex-wrap justify-content-center gap-3">
            <a href="ForgotPassword.jsp" class="forgot-link">
                Forgot Password?
            </a>
            <span>
                Don't have an account? 
               <a href="CreateAccount.jsp" class="create-account-link">
                      Sign up
               </a>
            </span>

        </div>

        <!-- Error Message -->
        <%
        String loginError = (String) session.getAttribute("loginError");
        if (loginError != null) {
        %>
            <div class="alert alert-danger text-center mt-3">
                <%= loginError %>
            </div>
        <%
            session.removeAttribute("loginError");
        }
        %>

    </form>

    <!-- Footer -->
    <div class="bank-footer">
        © 2026 Saamsha Technologies · All Rights Reserved
    </div>

</div>

<!-- Loader JS -->
<script>
    const loginForm = document.querySelector("form[action='ValidateCredentials']");
    loginForm.addEventListener("submit", function() {
        document.getElementById("pageLoader").style.display = "table";
    });
</script>

</body>
</html>
