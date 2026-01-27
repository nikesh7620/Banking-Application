<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page session="true" %>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>eKYC | Bank Management System</title>
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<!-- Bootstrap & FontAwesome -->
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

<style>
/* ============================== GLOBAL STYLES ============================== */
body {
    background-color: #f2f7fc;
    font-family: "Segoe UI", Arial, sans-serif;
    margin: 0;
    padding: 0;
}
a { text-decoration: none; color: inherit; }
a:hover { text-decoration: none; }

/* ============================== TOP HEADER BAR ============================== */
.top-bar {
    position: fixed;
    top: 0;
    left: 0;
    width: 100%;
    height: 60px;
    background: linear-gradient(135deg, #0f172a, #1e3a8a);
    display: flex;
    align-items: center;
    padding: 0 20px;
    z-index: 1000;
    box-shadow: 0 2px 5px rgba(0,0,0,0.1);
}
.hamburger { font-size: 24px; color: #fff; background: transparent; border: none; cursor: pointer; margin-right: 15px; }
.top-bar-text h2 { color: #fff; font-weight: 600; margin: 0; font-size: 1.3rem; }
.top-bar-text h5 { color: #e0e0e0; font-weight: 400; margin: 0; font-size: 0.9rem; }

/* ============================== SIDEBAR ============================== */
.sidebar {
    height: 100vh;
    width: 220px;
    position: fixed;
    top: 0;
    left: -220px;
    padding-top: 60px;
    background: linear-gradient(135deg, #0f172a, #1e3a8a);
    overflow-x: hidden;
    transition: left 0.3s ease;
    border-radius: 0 20px 20px 0;
    z-index: 999;
}
.sidebar.active { left: 0; }
.sidebar a {
    color: #fff;
    display: flex;
    align-items: center;
    padding: 12px 25px;
    font-size: 15px;
    margin: 5px 0;
    border-radius: 10px;
    transition: background 0.3s;
}
.sidebar a i { margin-right: 12px; }
.sidebar a:hover, .sidebar a.active { background-color: #2563eb; color: #fff; }

/* ============================== MAIN CONTENT ============================== */
.main-content {
    margin-left: 0;
    padding: 90px 25px 45px 25px;
    transition: margin-left 0.3s;
    min-height: calc(100vh - 80px);
}
.main-content.shift { margin-left: 220px; }

/* ============================== BOTTOM BAR ============================== */
.bottom-bar {
    position: fixed;
    bottom: 0;
    left: 0;
    width: 100%;
    height: 25px;
    background: linear-gradient(135deg, #0f172a, #1e3a8a);
    display: flex;
    align-items: center;
    justify-content: center;
    color: #fff;
    font-size: 0.95rem;
    z-index: 1000;
    box-shadow: 0 -2px 5px rgba(0,0,0,0.1);
}

/* ============================== FORM CONTAINER ============================== */
.form-container {
    max-width: 900px;
    margin: 60px auto;
    background: #fff;
    padding: 30px 40px;
    border-radius: 12px;
    box-shadow: 0 8px 25px rgba(0,0,0,0.15);
    border-top: 6px solid #0a6ebd;
    position: relative;
}

/* FORM TITLE */
.form-title {
    background: linear-gradient(90deg, #0a6ebd, #2563eb);
    color: #fff;
    padding: 16px;
    font-size: 28px;
    font-weight: 700;
    text-align: center;
    border-radius: 10px;
    letter-spacing: 0.6px;
    margin-top: -50px;
    margin-bottom: 30px;
    box-shadow: 0 4px 12px rgba(0,0,0,0.2);
}

/* ============================== INPUTS ============================== */
.input-light, .form-control {
    background: #e8f6ff !important;
    border: 1px solid #bcdffc;
    height: 40px !important;
    padding: 6px 12px !important;
    border-radius: 6px;
    font-size: 14px;
    transition: all 0.25s ease-in-out;
    width: 100%;
}
.input-light:focus, .form-control:focus {
    background: #fff !important;
    border-color: #0a6ebd !important;
    box-shadow: 0 0 6px rgba(10,110,189,0.4);
    outline: none;
}

/* LABELS */
label {
    font-weight: 600;
    margin-bottom: 4px;
    font-size: 14px;
    color: #003b66;
}
label .required-star {
    color: #dc3545 !important;
    font-weight: bold !important;
}

/* UPLOAD BOXES */
.upload-box {
    border: 2px dashed #bcdffc;
    border-radius: 10px;
    padding: 25px;
    text-align: center;
    background: #f7faff;
    transition: 0.3s;
    position: relative;
}
.upload-box:hover {
    border-color: #0a6ebd;
    background: #eef5ff;
}
.upload-icon {
    font-size: 40px;
    color: #0a6ebd;
    margin-bottom: 12px;
}
.preview-img {
    max-height: 160px;
    margin-top: 10px;
    border-radius: 6px;
    border: 1px solid #dee2e6;
}

/* BUTTONS */
.btn-bank {
    padding: 10px 45px;
    font-size: 16px;
    border-radius: 6px;
    background: #0a6ebd;
    color: #fff;
    transition: 0.3s;
}
.btn-bank:hover { background: #074f8c; }

/* RESPONSIVE */
@media(max-width: 768px) {
    .main-content { padding: 90px 15px 45px 15px; }
    .upload-box { padding: 20px; }
}

/* ==============================
   eKYC MODAL – BANK THEME
   ============================== */

/* Dark premium backdrop */
.modal-backdrop.show {
    background-color: rgba(15, 23, 42, 0.7);
}

/* Modal width */
#messageModal .modal-dialog {
    max-width: 420px;
}

/* Modal container */
#messageModal .modal-content {
    border-radius: 14px;
    border: none;
    box-shadow: 0 20px 55px rgba(0, 0, 0, 0.35);
    overflow: hidden;
}

/* Header */
#messageModal .modal-header {
    background: linear-gradient(135deg, #0f172a, #1e3a8a);
    color: #ffffff;
    border-bottom: none;
    padding: 16px 20px;
    justify-content: center;
}

/* Title */
#messageModal .modal-title {
    font-weight: 700;
    font-size: 1.15rem;
    letter-spacing: 0.4px;
}

/* Close button */
#messageModal .btn-close {
    position: absolute;
    right: 18px;
    top: 18px;
    filter: invert(1);
    opacity: 0.9;
}

/* Body */
#messageModal .modal-body {
    background-color: #f7faff;
    font-size: 0.95rem;
    color: #003b66;
    text-align: center;
    padding: 25px 20px;
}

/* Footer */
#messageModal .modal-footer {
    background-color: #f7faff;
    border-top: none;
    justify-content: center;
    padding-bottom: 20px;
}

/* OK button */
#messageModal .btn-primary {
    background: #0a6ebd;
    border: none;
    padding: 8px 35px;
    font-size: 15px;
    border-radius: 6px;
}

#messageModal .btn-primary:hover {
    background: #074f8c;
}

/* Animation */
#messageModal.modal.fade .modal-dialog {
    transform: translateY(-15px);
    transition: transform 0.3s ease-out;
}

#messageModal.modal.show .modal-dialog {
    transform: translateY(0);
}

</style>

<script>
function toggleSidebar() {
    const sidebar = document.getElementById('sidebar');
    const mainContent = document.querySelector('.main-content');
    sidebar.classList.toggle('active');
    mainContent.classList.toggle('shift');
}

function previewFile(input, previewId) {
    const file = input.files[0];
    const preview = document.getElementById(previewId);
    if(file){
        const reader = new FileReader();
        reader.onload = function(e){
            preview.src = e.target.result;
            preview.style.display = "block";
        }
        reader.readAsDataURL(file);
    }
}
</script>
</head>

<body>
<!-- TOP BAR -->
<div class="top-bar">
    <button class="hamburger" onclick="toggleSidebar()"><i class="fas fa-bars"></i></button>
    <div class="top-bar-text">
        <h2>Saamsha Technologies</h2>
        <h5>Client Management System</h5>
    </div>
</div>

<!-- SIDEBAR -->
<div class="sidebar" id="sidebar">
    <a href="LoadDashboardData"><i class="fas fa-home"></i> Dashboard</a>
    <a href="RegistrationForm.jsp"><i class="fas fa-user-plus"></i> Add New Client</a>
    <a href="DisplayClient.jsp"><i class="fas fa-users"></i> Display Client</a>
    <a href="UploadDocuments.jsp"><i class="fas fa-id-card"></i> eKYC</a>
    <a href="Login.jsp"><i class="fas fa-sign-out-alt"></i> Logout</a>
</div>

<!-- MAIN CONTENT -->
<div class="main-content">
    <div class="form-container">
        <div class="form-title">eKYC</div>

        <form action="UploadDocuments" method="post" enctype="multipart/form-data">
            <!-- ACCOUNT NUMBER -->
            <div class="mb-4">
                <label for="accountNumber">Account Number <span class="required-star">*</span></label>
                <input type="text" id="accountNumber" name="accountNumber" class="form-control input-light" placeholder="Enter your account number" maxlength="6" required>
            </div>

            <div class="row mb-4">
                <!-- AADHAAR -->
                <div class="col-md-6">
                    <div class="upload-box">
                        <div class="upload-icon"><i class="fas fa-id-card"></i></div>
                        <h6>Aadhaar Card</h6>
                        <p class="info-text">Front side (JPG / PNG)</p>
                        <input type="file" class="form-control mt-2" name="aadhaar" accept="image/jpeg,image/png" required onchange="previewFile(this,'aadhaarPreview')">
                        <img id="aadhaarPreview" class="preview-img" style="display:none;" alt="Aadhaar Preview">
                    </div>
                </div>

                <!-- PHOTO -->
                <div class="col-md-6">
                    <div class="upload-box">
                        <div class="upload-icon"><i class="fas fa-user"></i></div>
                        <h6>Photograph</h6>
                        <p class="info-text">Passport size photo</p>
                        <input type="file" class="form-control mt-2" name="photo" accept="image/jpeg,image/png" required onchange="previewFile(this,'photoPreview')">
                        <img id="photoPreview" class="preview-img" style="display:none;" alt="Photo Preview">
                    </div>
                </div>
            </div>

            <div class="text-center">
                <button type="submit" class="btn btn-bank">
                    Submit
                </button>
            </div>
        </form>
    </div>
</div>

<!-- MESSAGE MODAL -->
<div class="modal fade" id="messageModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">eKYC Status</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
      </div>
      <div class="modal-body" id="modalMessage"></div>
      <div class="modal-footer">
        <button type="button" class="btn btn-primary" data-bs-dismiss="modal">OK</button>
      </div>
    </div>
  </div>
</div>

<!-- Bottom Bar -->
<div class="bottom-bar">
    &copy; 2026 Saamsha Technologies · Secure Banking
</div>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>

<%
    String msg = (String) session.getAttribute("docUploadMsg");
    if (msg != null) {
%>
<script>
document.addEventListener('DOMContentLoaded', function() {
    var modalMessage = document.getElementById('modalMessage');
    modalMessage.innerHTML = "<%= msg %>";

    var messageModal = new bootstrap.Modal(document.getElementById('messageModal'));
    messageModal.show();
});
</script>
<%
    session.removeAttribute("docUploadMsg");
    }
%>

</body>
</html>
