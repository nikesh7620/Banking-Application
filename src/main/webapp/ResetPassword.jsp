<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    response.setHeader("Cache-Control","no-cache, no-store, must-revalidate");
    response.setHeader("Pragma","no-cache");
    response.setDateHeader("Expires", 0);

    String msg = (String) session.getAttribute("resetMsg");
    if (msg != null) {
        // Escape special characters for JavaScript
        msg = msg.replace("\\", "\\\\")
                 .replace("'", "\\'")
                 .replace("\"", "\\\"")
                 .replace("\r", "")
                 .replace("\n", "");
        session.removeAttribute("resetMsg");
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Reset Password | Saamsha Technologies</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>

    <!-- Bootstrap & Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" rel="stylesheet">

    <style>
        body {
            min-height: 100vh;
            margin: 0;
            background: linear-gradient(135deg, #0f172a, #1e3a8a);
            display: flex;
            justify-content: center;
            align-items: center;
            font-family: "Segoe UI", Roboto, Arial, sans-serif;
        }

        .bank-login-card {
            width: 100%;
            max-width: 420px;
            background: #ffffff;
            padding: 40px 35px;
            border-radius: 14px;
            box-shadow: 0 20px 55px rgba(0, 0, 0, 0.35);
        }

        .bank-header { text-align: center; margin-bottom: 30px; }
        .bank-title { font-size: 1.6rem; font-weight: 700; color: #0f172a; }
        .bank-subtitle { font-size: 0.85rem; color: #64748b; margin-top: 4px; }

        .input-group { position: relative; margin-bottom: 15px; }
        .input-icon {
            position: absolute;
            top: 50%;
            left: 15px;
            transform: translateY(-50%);
            color: #1e40af;
        }
        .form-control {
            height: 44px;
            border-radius: 10px;
            padding-left: 40px;
            border: 1px solid #cbd5e1;
            font-size: 0.95rem;
        }
        .form-control:focus {
            border-color: #1e40af;
            box-shadow: 0 0 8px rgba(30, 64, 175, 0.25);
        }

        .btn-bank-login {
            width: 100%;
            padding: 12px;
            background: linear-gradient(135deg, #1e40af, #2563eb);
            color: #ffffff;
            font-weight: 600;
            border: none;
            border-radius: 10px;
        }
        .btn-bank-login:hover {
            background: linear-gradient(135deg, #1e3a8a, #1d4ed8);
        }

        .login-links { text-align: center; margin-top: 10px; }
        .login-links a { text-decoration: none; color: #1e40af; }
        .login-links a:hover { text-decoration: underline; }

        .bank-footer {
            margin-top: 25px;
            text-align: center;
            font-size: 0.8rem;
            color: #64748b;
        }

        /* Modal Styles */
        #messageModal .modal-dialog {
            max-width: 380px;
        }
        #messageModal .modal-content {
            border-radius: 14px;
            border: none;
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.35);
            overflow: hidden;
        }
        #messageModal .modal-header {
            background: linear-gradient(135deg, #0f172a, #1e3a8a);
            color: #fff;
            border-bottom: none;
            padding: 12px 16px;
            justify-content: center;
        }
        #messageModal .modal-title { font-weight: 700; font-size: 1.1rem; }
        #messageModal .btn-close { position: absolute; right: 12px; top: 12px; filter: invert(1); opacity: 0.9; }
        #messageModal .modal-body {
            background-color: #f7faff;
            font-size: 0.95rem;
            color: #003b66;
            text-align: center;
            padding: 20px 15px;
        }
        #messageModal .modal-footer {
            background-color: #f7faff;
            border-top: none;
            justify-content: center;
            padding-bottom: 15px;
        }
        #messageModal .btn-primary {
            background: #0a6ebd;
            border: none;
            padding: 8px 28px;
            font-size: 14px;
            border-radius: 6px;
        }
        #messageModal .btn-primary:hover { background: #074f8c; }

        /* Password mismatch warning */
        #passwordWarning {
            color: red;
            font-size: 0.85rem;
            margin-top: -10px;
            margin-bottom: 10px;
            display: none;
        }
    </style>
</head>
<body>
    <div class="bank-login-card">
        <div class="bank-header">
            <div class="bank-title">Reset Password</div>
            <div class="bank-subtitle">Set your new password securely</div>
        </div>

        <form method="post" action="ResetPassword" onsubmit="return validatePasswords();">
            <div class="input-group">
                <i class="fas fa-lock input-icon"></i>
                <input type="password" id="newPassword" name="newPassword" class="form-control" placeholder="New Password" required maxlength="8">
            </div>

            <div class="input-group">
                <i class="fas fa-lock input-icon"></i>
                <input type="password" id="confirmPassword" class="form-control" placeholder="Confirm Password" required maxlength="8">
            </div>

            <div id="passwordWarning">Passwords do not match!</div>

            <button type="submit" class="btn btn-bank-login mt-3">Change Password</button>

            <div class="login-links">
                <a href="Login.jsp">← Back to Login</a>
            </div>
        </form>

        <div class="bank-footer">
            © 2026 Saamsha Technologies · Secure Banking
        </div>
    </div>

    <!-- Message Modal -->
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

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

    <!-- Password validation -->
    <script>
        function validatePasswords() {
            const newPass = document.getElementById('newPassword').value;
            const confirmPass = document.getElementById('confirmPassword').value;
            const warning = document.getElementById('passwordWarning');

            if (newPass !== confirmPass) {
                warning.style.display = 'block';
                return false;
            } else {
                warning.style.display = 'none';
                return true;
            }
        }

        // Show session message in modal
        document.addEventListener("DOMContentLoaded", function() {
            var msg = '<%= msg != null ? msg : "" %>';
            if (msg) {
                var modalBody = document.querySelector('#messageModal .modal-body');
                modalBody.textContent = msg;

                var messageModal = new bootstrap.Modal(document.getElementById('messageModal'));
                messageModal.show();
            }
        });
    </script>
</body>
</html>