<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %> 
<%@ page session="true" %>
<%@ page import="java.util.*" %>
<%
    // Clear session attributes for new client
    if ("true".equals(request.getParameter("newClient"))) {
        String[] attrs = {"Name","dob","Mobnbr","countryCode","email","gender","address1","address2","address3",
                  "pincode","country","state","city","accType","currency","otherCurrency",
                  "idType","idNumber"};
        for(String attr : attrs) session.removeAttribute(attr);
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <title>Bank Management System</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" />
    <link rel="stylesheet" href="DisplayClient.css" />
    <style>
        #pageLoader {
            position: fixed;
            width: 100%;
            height: 100%;
            background: rgba(255,255,255,0.9);
            top: 0;
            left: 0;
            z-index: 9999;
            display: none;
        }
        #loaderContent {
            display: table-cell;
            vertical-align: middle;
            text-align: center;
        }

        .fountainG {
            display: inline-block;
            width: 18px;
            height: 18px;
            margin: 3px;
            border-radius: 50%;
            animation: bounce 1.5s infinite ease-in-out;
        }
        .fountainG:nth-child(1) { background-color: #0f172a; animation-delay: 0s; }
        .fountainG:nth-child(2) { background-color: #1e3a8a; animation-delay: 0.2s; }
        .fountainG:nth-child(3) { background-color: #0f172a; animation-delay: 0.4s; }
        .fountainG:nth-child(4) { background-color: #1e3a8a; animation-delay: 0.6s; }

        @keyframes bounce {
            0%, 80%, 100% { transform: scale(0); }
            40% { transform: scale(1); }
        }

        #loaderContent div:last-child {
            margin-top: 15px;
            font-family: sans-serif;
            color: #1e3a8a;
            font-size: 1.1rem;
        }

        /* ==============================
           ID DOCUMENT UPLOAD STYLES
        ============================== */
        #idDocumentUploadSection {
            display: none;
            margin-top: 12px;
        }

        .upload-box {
            border: 2px dashed #0a6ebd;
            border-radius: 8px;
            padding: 18px 15px;
            text-align: center;
            background: #e8f6ff;
            cursor: pointer;
            transition: background 0.2s ease, border-color 0.2s ease;
            position: relative;
        }

        .upload-box:hover {
            background: #d0ecff;
            border-color: #074f8c;
        }

        .upload-box i {
            font-size: 28px;
            color: #0a6ebd;
            margin-bottom: 6px;
            display: block;
        }

        .upload-box p {
            margin: 0;
            font-size: 13px;
            color: #003b66;
            font-weight: 600;
        }

        .upload-box span {
            font-size: 11px;
            color: #666;
        }

        .upload-box input[type="file"] {
            position: absolute;
            top: 0; left: 0;
            width: 100%; height: 100%;
            opacity: 0;
            cursor: pointer;
        }

        #filePreview {
            margin-top: 10px;
            display: none;
        }

        #filePreview .file-info {
            display: flex;
            align-items: center;
            gap: 10px;
            background: #f0f9ff;
            border: 1px solid #bcdffc;
            border-radius: 6px;
            padding: 8px 12px;
            font-size: 13px;
            color: #003b66;
        }

        #filePreview .file-info i {
            font-size: 20px;
            color: #0a6ebd;
        }

        #filePreview .file-info .remove-file {
            margin-left: auto;
            color: #dc3545;
            cursor: pointer;
            font-size: 16px;
        }

        #filePreview .file-info .remove-file:hover {
            color: #a71d2a;
        }

        #uploadDocLabel {
            font-weight: 600;
            font-size: 14px;
            color: #003b66;
            margin-bottom: 5px;
            display: block;
        }
    </style>
</head>
<body>

<!-- Page Loader -->
<div id="pageLoader">
    <div id="loaderContent">
        <div>
            <span class="fountainG"></span>
            <span class="fountainG"></span>
            <span class="fountainG"></span>
            <span class="fountainG"></span>
        </div>
        <div>Submitting application, please wait...</div>
    </div>
</div>

<!-- ================= TOP BAR ================= -->
<div class="top-bar">
    <button class="hamburger" id="hamburgerBtn">☰</button>
    <div class="top-bar-text">
        <h2>Saamsha Technologies</h2>
        <h5>Client Management System</h5>
    </div>
</div>

<!-- ================= SIDEBAR ================= -->
<div class="sidebar" id="sidebar">
    <a href="<%=request.getContextPath()%>/LoadDashboardData"><i class="fas fa-home"></i> Dashboard</a>
    <a href="<%=request.getContextPath()%>/RegistrationForm.jsp?newClient=true"><i class="fas fa-user-plus"></i> Add New Client</a>
    <a href="<%=request.getContextPath()%>/DisplayClient.jsp"><i class="fas fa-users"></i> Display Client</a>
    <a href="UploadDocuments.jsp"><i class="fas fa-user-check"></i> eKYC</a>
    <a href="<%=request.getContextPath()%>/Login.jsp"><i class="fas fa-sign-out-alt"></i> Logout</a>
</div>

<!-- Main Content -->
<div class="main-content" id="mainContent">
    <div class="form-container">        
        <div class="text-center mb-4">
            <h1 class="form-title">Add New Client</h1>
        </div>

        <form action="RegistrationForm" method="post" enctype="multipart/form-data" novalidate>
            <input type="hidden" name="redirectPage" value="RegistrationForm.jsp"/>
            <input type="hidden" name="pgmname" value="add"/>
            
    <!-- Name & DOB -->
<div class="row mb-3">
    <div class="col-md-6">
        <label>Full Name <span class="required-star">*</span></label>
        <input type="text" class="form-control input-light" name="Name" autocomplete="off" minlength="1" maxlength="30" 
            value="<%= session.getAttribute("Name") != null ? session.getAttribute("Name") : "" %>" required>                    
        <div class="field-error" id="nameError"></div>
    </div>
    <div class="col-md-6">
        <label>Date of Birth <span class="required-star">*</span></label>
        <input type="date" class="form-control input-light" name="dob" autocomplete="off" 
            value="<%= session.getAttribute("dob") != null ? session.getAttribute("dob") : "" %>" 
            required 
            onkeydown="return false;">                    
        <div class="field-error" id="dobError"></div>
    </div>
</div>

    <!-- Phone & Email -->
<div class="row mb-3">
    <div class="col-md-6">
        <label>Phone Number <span class="required-star">*</span></label>
        <div class="d-flex align-items-center gap-2">
            <div class="custom-select-wrapper" style="width: 80px;">
                <select class="input-light" name="countryCode" required>
                 <option value="" disabled selected>Select Code</option>
                 <option value="+91" <%= "+91".equals(session.getAttribute("countryCode")) ? "selected" : "" %>>+91</option>
                 <option value="+1" <%= "+1".equals(session.getAttribute("countryCode")) ? "selected" : "" %>>+1</option>
                 <option value="+44" <%= "+44".equals(session.getAttribute("countryCode")) ? "selected" : "" %>>+44</option>
                 <option value="+61" <%= "+61".equals(session.getAttribute("countryCode")) ? "selected" : "" %>>+61</option>
                 <option value="+81" <%= "+81".equals(session.getAttribute("countryCode")) ? "selected" : "" %>>+81</option>
                 <option value="+971" <%= "+971".equals(session.getAttribute("countryCode")) ? "selected" : "" %>>+971</option>
                 <option value="+65" <%= "+65".equals(session.getAttribute("countryCode")) ? "selected" : "" %>>+65</option>
                </select>
            </div>
            <input type="text" class="form-control input-light flex-grow-1" name="Mobnbr" autocomplete="off" minlength="10" maxlength="10"
                value="<%= session.getAttribute("Mobnbr") != null ? session.getAttribute("Mobnbr") : "" %>" required>
        </div>
        <div class="field-error" id="phoneError"></div>
    </div>
    <div class="col-md-6">
        <label>Email <span class="required-star">*</span></label>
        <input type="email" class="form-control input-light" name="email" autocomplete="off" minlength="5" maxlength="40"
            value="<%= session.getAttribute("email") != null ? session.getAttribute("email") : "" %>" required>                    
        <div class="field-error" id="emailError"></div>
    </div>
</div>

    <!-- Gender -->
    <div class="mb-3">
        <label>Gender <span class="required-star">*</span></label><br>
        <input type="radio" name="gender" value="M" <%= "M".equals(session.getAttribute("gender")) ? "checked" : "" %> required> Male
        <input type="radio" name="gender" value="F" class="ms-3" <%= "F".equals(session.getAttribute("gender")) ? "checked" : "" %>> Female
        <input type="radio" name="gender" value="T" class="ms-3" <%= "T".equals(session.getAttribute("gender")) ? "checked" : "" %>> Transgender
        <div class="field-error" id="genderError"></div>
    </div>

    <!-- Address -->
    <div class="mb-3">
        <label>Address Line 1 <span class="required-star">*</span></label>
        <input type="text" class="form-control input-light" name="address1" autocomplete="off" minlength="1" maxlength="30"
            value="<%= session.getAttribute("address1") != null ? session.getAttribute("address1") : "" %>" required>                
        <div class="field-error" id="address1Error"></div>
    </div>
    <div class="mb-3">
        <label>Address Line 2</label>
        <input type="text" class="form-control input-light" name="address2" autocomplete="off" minlength="0" maxlength="30"
            value="<%= session.getAttribute("address2") != null ? session.getAttribute("address2") : "" %>">                
    </div>
    <div class="row mb-3">
        <div class="col-md-4">
            <label>Address Line 3</label>
            <input type="text" class="form-control input-light" name="address3" autocomplete="off" minlength="0" maxlength="30"
                value="<%= session.getAttribute("address3") != null ? session.getAttribute("address3") : "" %>">                    
        </div>
        <div class="col-md-4">
            <label>Pincode <span class="required-star">*</span></label>
            <input type="text" class="form-control input-light" name="pincode" autocomplete="off" minlength="6" maxlength="6"
                value="<%= session.getAttribute("pincode") != null ? session.getAttribute("pincode") : "" %>" required>                    
            <div class="field-error" id="pincodeError"></div>
        </div>
    <div class="col-md-4">
        <label>Country <span class="required-star">*</span></label>
        <div class="custom-select-wrapper">
            <select class="input-light" name="country" id="countryDropdown" required>
                <option value="" disabled <%= session.getAttribute("country") == null ? "selected" : "" %>>Select Country</option>
                <%
                    String selectedCountry = session.getAttribute("country") != null ? session.getAttribute("country").toString() : "";
                    String[] countryCodes = Locale.getISOCountries();
                    for(String code : countryCodes){
                        Locale locale = new Locale("", code);
                        String countryName = locale.getDisplayCountry();
                %>
                    <option value="<%=countryName%>" <%= countryName.equals(selectedCountry) ? "selected" : "" %>><%=countryName%></option>
                <%
                    }
                %>
            </select>
        </div>
        <div class="field-error" id="countryError"></div>
    </div>
    </div>

<!-- Dynamic Country & State Dropdowns -->
<div class="row mb-3">
    <div class="col-md-6">
        <label>State <span class="required-star">*</span></label>
        <div class="custom-select-wrapper">
            <select class="input-light" name="state" id="stateDropdown" required>
                <option value="" disabled <%= session.getAttribute("state") == null ? "selected" : "" %>>Select State</option>
            </select>
        </div>
        <div class="field-error" id="stateError"></div>
    </div>
    <div class="col-md-4">
        <label>City <span class="required-star">*</span></label>
        <div class="custom-select-wrapper">
            <select class="input-light" name="city" id="cityDropdown" required disabled>
                <option value="" disabled selected>Select City</option>
            </select>
        </div>
        <div class="field-error" id="cityError"></div>
    </div>
</div>

    <!-- Account Type & Currency -->
    <div class="row mb-3">
        <div class="col-md-6">
            <label>Preferred Account Type <span class="required-star">*</span></label><br>
            <input type="radio" name="accType" value="Savings" <%= "Savings".equals(session.getAttribute("accType")) ? "checked" : "" %> required> Savings
            <input type="radio" name="accType" value="Current" class="ms-3" <%= "Current".equals(session.getAttribute("accType")) ? "checked" : "" %>> Current    
            <div class="field-error" id="accTypeError"></div>
        </div>
        <div class="col-md-6">
            <label>Preferred Currency <span class="required-star">*</span></label><br>
            <input type="radio" name="currency" value="USD" onclick="toggleOtherCurrency()" <%= "USD".equals(session.getAttribute("currency")) ? "checked" : "" %> required> USD
            <input type="radio" name="currency" value="INR" class="ms-3" onclick="toggleOtherCurrency()" <%= "INR".equals(session.getAttribute("currency")) ? "checked" : "" %>> INR
            <input type="radio" name="currency" value="OTH" class="ms-3" onclick="toggleOtherCurrency()" <%= "OTH".equals(session.getAttribute("currency")) ? "checked" : "" %>> Other:
            <input type="text" class="input-light ms-2" id="otherCurrencyInput" style="width: 120px; border: 1px solid #ccc;" name="otherCurrency" minlength="3" maxlength="3" 
                value="<%= session.getAttribute("otherCurrency") != null ? session.getAttribute("otherCurrency") : "" %>" readonly>
            <div class="field-error" id="currencyError"></div>
            <div class="field-error" id="otherCurrencyError"></div>
        </div>
    </div>

<!-- ID Type & Number -->
<div class="row mb-3">
    <div class="col-md-6">
        <label>ID Type <span class="required-star">*</span></label>
        <div class="custom-select-wrapper">
            <select class="input-light" name="idType" id="idTypeSelect" required>
                <option value="" disabled <%= session.getAttribute("idType") == null ? "selected" : "" %>>Select ID Type</option>
                <option value="Passport" <%= "Passport".equals(session.getAttribute("idType")) ? "selected" : "" %>>Passport</option>
                <option value="Aadhaar Card" <%= "Aadhaar Card".equals(session.getAttribute("idType")) ? "selected" : "" %>>Aadhaar Card</option>
                <option value="PAN Card" <%= "PAN Card".equals(session.getAttribute("idType")) ? "selected" : "" %>>PAN Card</option>
                <option value="Driving License" <%= "Driving License".equals(session.getAttribute("idType")) ? "selected" : "" %>>Driving License</option>
            </select>
        </div>
        <div class="field-error" id="idTypeError"></div>
    </div>
    <div class="col-md-6">
        <label>ID Number <span class="required-star">*</span></label>
        <input type="text" class="form-control input-light" name="idNumber" autocomplete="off" minlength="1" maxlength="20"
            value="<%= session.getAttribute("idNumber") != null ? session.getAttribute("idNumber") : "" %>" required>
        <div class="field-error" id="idNumberError"></div>
    </div>
</div>

<!-- ==============================
     ID DOCUMENT UPLOAD SECTION
============================== -->
<div id="idDocumentUploadSection" class="mb-3">
    <label id="uploadDocLabel">
        Upload <span id="uploadDocTypeName">ID</span> Document
        <span class="required-star">*</span>
    </label>
    <div class="upload-box" id="uploadBox">
        <input type="file" name="idDocument" id="idDocumentInput" accept=".pdf,.jpg,.jpeg,.png" />
        <i class="fas fa-cloud-upload-alt"></i>
        <p>Click to upload or drag & drop</p>
        <span>Accepted formats: PDF, JPG, PNG &nbsp;|&nbsp; Max size: 2MB</span>
    </div>
    <div id="filePreview">
        <div class="file-info">
            <i class="fas fa-file-alt" id="fileTypeIcon"></i>
            <span id="fileName">filename.pdf</span>
            <span id="fileSize" style="color:#666; font-size:12px;"></span>
            <span class="remove-file" id="removeFileBtn" title="Remove file">
                <i class="fas fa-times-circle"></i>
            </span>
        </div>
    </div>
    <div class="field-error" id="idDocumentError"></div>
</div>

    <!-- Submit -->
    <div class="text-center mb-3">
        <button type="submit" class="btn btn-primary px-5">Submit Application</button>
    </div>
</form>
</div>
</div>

<script>
/* ==============================
   Sidebar toggle
============================== */
const hamburgerBtn = document.getElementById("hamburgerBtn");
const sidebar = document.getElementById("sidebar");
const mainContent = document.getElementById("mainContent");
hamburgerBtn.addEventListener("click", () => {
    sidebar.classList.toggle("active");
    mainContent.classList.toggle("shift");
});

/* ==============================
   Toggle "Other Currency"
============================== */
function toggleOtherCurrency() {
    const otherCurrencyInput = document.getElementById("otherCurrencyInput");
    const selected = document.querySelector('input[name="currency"]:checked');
    if (selected && selected.value === "OTH") {
        otherCurrencyInput.readOnly = false;
        otherCurrencyInput.required = true;
        otherCurrencyInput.focus();
    } else {
        otherCurrencyInput.readOnly = true;
        otherCurrencyInput.required = false;
        otherCurrencyInput.value = "";
    }
}

/* ==============================
   Country Code → Phone Length Rules
============================== */
const phoneLengthByCountry = {
    "+91": 10,
    "+1": 10,
    "+44": 10,
    "+61": 9,
    "+81": 10,
    "+971": 9,
    "+65": 8
};
const countryCodeSelect = document.querySelector("select[name='countryCode']");
const phoneInput = document.querySelector("input[name='Mobnbr']");
const phoneErrorDiv = document.getElementById("phoneError");

phoneInput.addEventListener("input", () => {
    const code = countryCodeSelect.value;
    if (!code) return;
    const requiredLength = phoneLengthByCountry[code] || null;
    phoneInput.value = phoneInput.value.replace(/\D/g, "");
    if (requiredLength && phoneInput.value.length > requiredLength) {
        phoneInput.value = phoneInput.value.slice(0, requiredLength);
    }
    if (requiredLength && phoneInput.value.length > 0 && phoneInput.value.length !== requiredLength) {
        phoneErrorDiv.textContent = `Phone number must be ${requiredLength} digits`;
    } else {
        phoneErrorDiv.textContent = "";
    }
});

countryCodeSelect.addEventListener("change", () => {
    const code = countryCodeSelect.value;
    const requiredLength = phoneLengthByCountry[code] || null;
    phoneInput.value = "";
    if (requiredLength) {
        phoneInput.setAttribute("maxlength", requiredLength);
        phoneErrorDiv.textContent = `Please enter ${requiredLength} digit phone number`;
        phoneInput.focus();
    } else {
        phoneInput.removeAttribute("maxlength");
        phoneErrorDiv.textContent = "";
    }
});

function validatePhoneByCountry() {
    const code = countryCodeSelect.value;
    const phone = phoneInput.value.trim();
    const requiredLength = phoneLengthByCountry[code] || null;
    if (!phone || !requiredLength) {
        phoneErrorDiv.textContent = "";
        return false;
    }
    if (!new RegExp(`^\\d{${requiredLength}}$`).test(phone)) {
        phoneErrorDiv.textContent = `Please enter ${requiredLength} digit phone number`;
        return false;
    } else {
        phoneErrorDiv.textContent = "";
        return true;
    }
}

/* ==============================
   Date of Birth inline message
============================== */
const dobField = document.querySelector("input[name='dob']");
const dobErrorDiv = document.getElementById("dobError");
if (dobField) {
    dobField.addEventListener("change", () => {
        if (dobField.value.trim() !== "") dobErrorDiv.textContent = "";
    });
}

/* ==============================
   ID DOCUMENT UPLOAD LOGIC
============================== */
const idTypeSelect     = document.getElementById("idTypeSelect");
const idNumberField    = document.querySelector("[name='idNumber']");
const idNumberError    = document.getElementById("idNumberError");
const uploadSection    = document.getElementById("idDocumentUploadSection");
const uploadDocTypeName= document.getElementById("uploadDocTypeName");
const idDocumentInput  = document.getElementById("idDocumentInput");
const filePreview      = document.getElementById("filePreview");
const fileNameSpan     = document.getElementById("fileName");
const fileSizeSpan     = document.getElementById("fileSize");
const fileTypeIcon     = document.getElementById("fileTypeIcon");
const removeFileBtn    = document.getElementById("removeFileBtn");
const idDocumentError  = document.getElementById("idDocumentError");
const MAX_FILE_SIZE    = 2 * 1024 * 1024; // 2MB

// Show/hide upload section when ID Type is selected
idTypeSelect.addEventListener("change", () => {
    document.getElementById("idTypeError").textContent = "";
    const selectedType = idTypeSelect.value;
    if (selectedType) {
        uploadDocTypeName.textContent = selectedType;
        uploadSection.style.display = "block";
        // Reset file if ID type changes
        resetFileUpload();
        // Clear ID number error and revalidate if already filled
        const idNumberField = document.querySelector("[name='idNumber']");
        const idNumberError = document.getElementById("idNumberError");
        if (idNumberField && idNumberField.value.trim() !== "") {
            validateIdNumber(idNumberField.value.trim(), selectedType, idNumberError);
        } else {
            idNumberError.textContent = "";
        }
    } else {
        uploadSection.style.display = "none";
    }
});

// Handle file selection
idDocumentInput.addEventListener("change", () => {
    const file = idDocumentInput.files[0];
    idDocumentError.textContent = "";

    if (!file) { resetFileUpload(); return; }

    // Validate file type
    const allowedTypes = ["application/pdf", "image/jpeg", "image/png"];
    const allowedExts  = [".pdf", ".jpg", ".jpeg", ".png"];
    const ext = file.name.substring(file.name.lastIndexOf(".")).toLowerCase();
    if (!allowedTypes.includes(file.type) && !allowedExts.includes(ext)) {
        idDocumentError.textContent = "Only PDF, JPG, or PNG files are allowed.";
        resetFileUpload();
        return;
    }

    // Validate file size
    if (file.size > MAX_FILE_SIZE) {
        idDocumentError.textContent = "File size must not exceed 2MB.";
        resetFileUpload();
        return;
    }

    // Show file preview
    fileNameSpan.textContent = file.name;
    fileSizeSpan.textContent = "(" + (file.size / 1024).toFixed(1) + " KB)";

    // Set icon based on file type
    if (file.type === "application/pdf" || ext === ".pdf") {
        fileTypeIcon.className = "fas fa-file-pdf";
        fileTypeIcon.style.color = "#dc3545";
    } else {
        fileTypeIcon.className = "fas fa-file-image";
        fileTypeIcon.style.color = "#0a6ebd";
    }

    filePreview.style.display = "block";
    document.getElementById("uploadBox").style.borderColor = "#28a745";
    document.getElementById("uploadBox").style.background  = "#f0fff4";
});

// Remove file
removeFileBtn.addEventListener("click", () => {
    resetFileUpload();
});

function resetFileUpload() {
    idDocumentInput.value = "";
    filePreview.style.display = "none";
    fileNameSpan.textContent  = "";
    fileSizeSpan.textContent  = "";
    document.getElementById("uploadBox").style.borderColor = "#0a6ebd";
    document.getElementById("uploadBox").style.background  = "#e8f6ff";
}

/* ==============================
   Form Validation
============================== */
const form = document.querySelector("form");
form.addEventListener("submit", function (e) {
    document.querySelectorAll(".field-error").forEach(el => el.textContent = "");
    function showError(field, errorId, message) {
        document.getElementById(errorId).textContent = message;
        if (field) field.focus();
        e.preventDefault();
    }
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    const fields = [
        { selector: "[name='Name']", errorId: "nameError", message: "Please enter full name" },
        { selector: "[name='dob']", errorId: "dobError", message: "Please select date of birth" },
        {
            selector: "[name='Mobnbr']",
            errorId: "phoneError",
            message: "Please enter valid phone number",
            condition: () => {
                const phone = phoneInput.value.trim();
                const code = countryCodeSelect.value;
                const requiredLength = phoneLengthByCountry[code];
                if (phone === "") return true;
                if (requiredLength) return !new RegExp(`^\\d{${requiredLength}}$`).test(phone);
                return false;
            }
        },  
        {
            selector: "[name='email']",
            errorId: "emailError",
            message: "Please enter valid email",
            condition: () => {
                const el = document.querySelector("[name='email']");
                return !el || !emailRegex.test(el.value.trim());
            }
        },
        { selector: "input[name='gender']:checked", errorId: "genderError", message: "Please select gender" },
        { selector: "[name='address1']", errorId: "address1Error", message: "Please enter address" },
        { selector: "[name='pincode']", errorId: "pincodeError", message: "Please enter pincode" },
        { selector: "[name='country']", errorId: "countryError", message: "Please select country" },
        {
            selector: "[name='state']",
            errorId: "stateError",
            message: "Please select state",
            condition: () => {
                const el = document.querySelector("[name='state']");
                return !el || el.disabled || el.value.trim() === "";
            }
        },
        {
            selector: "[name='city']",
            errorId: "cityError",
            message: "Please select city",
            condition: () => {
                const el = document.querySelector("[name='city']");
                return !el || el.disabled || el.value.trim() === "";
            }
        },
        { selector: "input[name='accType']:checked", errorId: "accTypeError", message: "Please select account type" },
        { selector: "input[name='currency']:checked", errorId: "currencyError", message: "Please select currency" },
        {
            selector: "[name='otherCurrency']",
            errorId: "otherCurrencyError",
            message: "Please enter currency code",
            condition: () => {
                const c = document.querySelector("input[name='currency']:checked");
                return c && c.value === "OTH" &&
                       document.querySelector("[name='otherCurrency']").value.trim() === "";
            }
        },
        { selector: "[name='idType']", errorId: "idTypeError", message: "Please select ID type" },
        { selector: "[name='idNumber']", errorId: "idNumberError", message: "Please enter ID number" },
        {
            selector: "[name='idNumber']",
            errorId: "idNumberError",
            message: "",
            condition: () => {
                const idType = idTypeSelect.value;
                const val = document.querySelector("[name='idNumber']").value.trim();
                const idNumberError = document.getElementById("idNumberError");
                if (!val) return false; // already caught above
                if (idType === "Aadhaar Card" && !/^\d{12}$/.test(val)) {
                    idNumberError.textContent = "Aadhaar must be 12 digits";
                    e.preventDefault(); return true;
                } else if (idType === "PAN Card" && !/^[A-Z]{5}[0-9]{4}[A-Z]{1}$/.test(val)) {
                    idNumberError.textContent = "PAN format: ABCDE1234F";
                    e.preventDefault(); return true;
                } else if (idType === "Passport" && !/^[A-Z]{1}[0-9]{7}$/.test(val)) {
                    idNumberError.textContent = "Passport format: A1234567";
                    e.preventDefault(); return true;
                }
                return false;
            }
        },
        // ID Document upload validation
        {
            selector: "[name='idDocument']",
            errorId: "idDocumentError",
            message: "Please upload the ID document",
            condition: () => {
                const idType = idTypeSelect.value;
                if (!idType) return false; // ID type not selected yet, skip
                return !idDocumentInput.files || idDocumentInput.files.length === 0;
            }
        }
    ];
    for (let f of fields) {
        const el = document.querySelector(f.selector);
        const invalid = f.condition ? f.condition() : !el || el.value.trim() === "";
        if (invalid) {
            showError(el, f.errorId, f.message);
            return;
        }
    }
    showPageLoader();
});

/* ==============================
   ID Number inline - clear error on input
============================== */
if (idNumberField) {
    idNumberField.addEventListener("input", () => {
        if (idNumberField.value.trim() !== "") idNumberError.textContent = "";
    });
}

/* ==============================
   Hide Modal
============================== */
function hideModal() {
    const modal = document.getElementById("responseModal");
    if (modal) {
        modal.classList.remove("show");
        modal.style.display = "none";
        document.querySelector(".modal-backdrop")?.remove();
    }
}

/* ==============================
   Country → State → City
============================== */
const savedCountry = '<%= session.getAttribute("country") != null ? session.getAttribute("country") : "" %>';
const savedState   = '<%= session.getAttribute("state") != null ? session.getAttribute("state") : "" %>';
const savedCity    = '<%= session.getAttribute("city") != null ? session.getAttribute("city") : "" %>';

async function fetchStates(country) {
    try {
        const res = await fetch("https://countriesnow.space/api/v0.1/countries/states");
        const data = await res.json();
        const c = data.data.find(x => x.name === country);
        return c ? c.states.map(s => s.name) : [];
    } catch { return []; }
}

async function fetchCities(country, state) {
    try {
        const res = await fetch("https://countriesnow.space/api/v0.1/countries/state/cities", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ country, state })
        });
        const data = await res.json();
        return data.data || [];
    } catch { return []; }
}

async function loadStates(retain) {
    stateDropdown.innerHTML = '<option value="" disabled selected>Select State</option>';
    cityDropdown.innerHTML = '<option value="" disabled selected>Select City</option>';
    cityDropdown.disabled = true;
    stateDropdown.disabled = true;
    const states = await fetchStates(countryDropdown.value);
    states.forEach(s => {
        const opt = document.createElement("option");
        opt.value = s; opt.textContent = s;
        if (retain && s === savedState) opt.selected = true;
        stateDropdown.appendChild(opt);
    });
    stateDropdown.disabled = false;
    if (retain && savedState) await loadCities(true);
}

async function loadCities(retain) {
    cityDropdown.innerHTML = '<option value="" disabled selected>Select City</option>';
    cityDropdown.disabled = true;
    const cities = await fetchCities(countryDropdown.value, stateDropdown.value);
    cities.forEach(c => {
        const opt = document.createElement("option");
        opt.value = c; opt.textContent = c;
        if (retain && c === savedCity) opt.selected = true;
        cityDropdown.appendChild(opt);
    });
    cityDropdown.disabled = false;
}

countryDropdown.addEventListener("change", async () => {
    document.getElementById("countryError").textContent = "";
    document.getElementById("stateError").textContent = "Please select the State";
    document.getElementById("cityError").textContent = "";
    await loadStates(false);
});
stateDropdown.addEventListener("change", async () => {
    document.getElementById("stateError").textContent = "";
    document.getElementById("cityError").textContent = "Please select City";
    await loadCities(false);
});
cityDropdown.addEventListener("change", () => {
    document.getElementById("cityError").textContent = "";
    const accTypeSelected = document.querySelector("input[name='accType']:checked");
    if (!accTypeSelected) {
        document.getElementById("accTypeError").textContent = "Please select account type";
    } else {
        document.getElementById("accTypeError").textContent = "";
    }
});

window.addEventListener("load", async () => {
    if (savedCountry) {
        countryDropdown.value = savedCountry;
        await loadStates(true);
    }
    // Restore upload section if idType is already set in session
    const savedIdType = idTypeSelect.value;
    if (savedIdType) {
        uploadDocTypeName.textContent = savedIdType;
        uploadSection.style.display = "block";
    }
});

const accTypeRadios = document.querySelectorAll("input[name='accType']");
const currencyRadios = document.querySelectorAll("input[name='currency']");
accTypeRadios.forEach(radio => {
    radio.addEventListener("change", () => {
        document.getElementById("accTypeError").textContent = "";
    });
});

currencyRadios.forEach(radio => {
    radio.addEventListener("change", () => {
        document.getElementById("currencyError").textContent = "";
    });
});

/* ==============================
   ON BLUR VALIDATIONS
============================== */
document.querySelector("[name='Name']").addEventListener("blur", function() {
    if (this.value.trim() === "") {
        document.getElementById("nameError").textContent = "Please enter full name";
    } else {
        document.getElementById("nameError").textContent = "";
    }
});

document.querySelector("[name='dob']").addEventListener("blur", function() {
    if (this.value.trim() === "") {
        document.getElementById("dobError").textContent = "Please select date of birth";
    } else {
        document.getElementById("dobError").textContent = "";
    }
});

document.querySelector("[name='email']").addEventListener("blur", function() {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (this.value.trim() === "") {
        document.getElementById("emailError").textContent = "Please enter valid email";
    } else if (!emailRegex.test(this.value.trim())) {
        document.getElementById("emailError").textContent = "Please enter valid email";
    } else {
        document.getElementById("emailError").textContent = "";
    }
});

document.querySelector("[name='address1']").addEventListener("blur", function() {
    if (this.value.trim() === "") {
        document.getElementById("address1Error").textContent = "Please enter address";
    } else {
        document.getElementById("address1Error").textContent = "";
    }
});

document.querySelector("[name='pincode']").addEventListener("blur", function() {
    if (this.value.trim() === "") {
        document.getElementById("pincodeError").textContent = "Please enter pincode";
    } else {
        document.getElementById("pincodeError").textContent = "";
    }
});

document.querySelector("[name='idNumber']").addEventListener("blur", function() {
    const idType = idTypeSelect.value;
    const val = this.value.trim();
    const idNumberError = document.getElementById("idNumberError");
    if (!val) {
        idNumberError.textContent = "Please enter ID number";
        return;
    }
    validateIdNumber(val, idType, idNumberError);
});

/* ==============================
   ID NUMBER FORMAT VALIDATION FUNCTION
============================== */
function validateIdNumber(val, idType, errorEl) {
    if (idType === "Aadhaar Card" && !/^\d{12}$/.test(val)) {
        errorEl.textContent = "Aadhaar must be 12 digits";
    } else if (idType === "PAN Card" && !/^[A-Z]{5}[0-9]{4}[A-Z]{1}$/.test(val)) {
        errorEl.textContent = "PAN format: ABCDE1234F";
    } else if (idType === "Passport" && !/^[A-Z]{1}[0-9]{7}$/.test(val)) {
        errorEl.textContent = "Passport format: A1234567";
    } else {
        errorEl.textContent = "";
    }
}

/* ==============================
   INPUT RESTRICTIONS
============================== */
// Name: letters and spaces only
document.querySelector("[name='Name']").addEventListener("input", function() {
    this.value = this.value.replace(/[^a-zA-Z\s]/g, "");
});

// Pincode: digits only
document.querySelector("[name='pincode']").addEventListener("input", function() {
    this.value = this.value.replace(/\D/g, "");
});

function showPageLoader() {
    document.getElementById("pageLoader").style.display = "table";
}
</script>

<%-- Response Modal --%>
<%
    String responseMessage = (String) session.getAttribute("responseMessage");
    boolean showModal = responseMessage != null && !responseMessage.trim().isEmpty();
%>
<% if (showModal) { %>
    <div class="modal fade show" id="responseModal" tabindex="-1" aria-modal="true" role="dialog" style="display: block;">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content text-center">
                <div class="modal-header bg-primary text-white">
                    <h5 class="modal-title w-100">Response Status</h5>
                    <button type="button" class="btn-close btn-close-white" onclick="hideModal()" aria-label="Close"></button>
                </div>
                <div class="modal-body"><p><%= responseMessage %></p></div>
                <div class="modal-footer justify-content-center">
                    <button type="button" class="btn btn-primary" onclick="hideModal()">Close</button>
                </div>
            </div>
        </div>
    </div>
    <div class="modal-backdrop fade show"></div>
    <% session.removeAttribute("responseMessage"); %>
<% } %>

<!-- ================= BOTTOM BAR ================= -->
<div class="bottom-bar">
    © 2026 Saamsha Technologies | Client Management System
</div>

</body>
</html>
