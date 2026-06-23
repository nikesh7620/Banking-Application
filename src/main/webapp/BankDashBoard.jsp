<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="java.util.*" %>
        <%@ page session="true" %>

            <% response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate" );
                response.setHeader("Pragma", "no-cache" ); response.setDateHeader("Expires", 0); if (session==null ||
                session.getAttribute("user")==null) { response.sendRedirect(request.getContextPath() + "/Login.jsp" );
                return; } List<Map<String, String>> accounts =
                (List<Map<String, String>>) session.getAttribute("accounts");
                    %>

                    <!DOCTYPE html>
                    <html lang="en">

                    <head>
                        <meta charset="UTF-8" />
                        <title>Bank Management System - Dashboard</title>
                        <meta name="viewport" content="width=device-width, initial-scale=1" />

                        <!-- Bootstrap & Font Awesome -->
                        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"
                            rel="stylesheet" />
                        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"
                            rel="stylesheet" />

                        <style>
                            body {
                                background-color: #f0f2f5;
                                font-family: 'Segoe UI', sans-serif;
                                margin: 0;
                            }

                            /* Top Header Bar */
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
                                box-shadow: 0 2px 5px rgba(0, 0, 0, 0.1);
                            }

                            .hamburger {
                                font-size: 24px;
                                color: #fff;
                                background-color: transparent;
                                border: none;
                                cursor: pointer;
                                margin-right: 15px;
                            }

                            .top-bar-text {
                                display: flex;
                                flex-direction: column;
                            }

                            .top-bar-text h2 {
                                color: #fff;
                                font-weight: 600;
                                margin: 0;
                                font-size: 1.3rem;
                                line-height: 1.2;
                            }

                            .top-bar-text h5 {
                                color: #e0e0e0;
                                font-weight: 400;
                                margin: 0;
                                font-size: 0.9rem;
                                line-height: 1.1;
                            }

                            /* Sidebar */
                            .sidebar {
                                height: 100vh;
                                width: 220px;
                                background: linear-gradient(135deg, #0f172a, #1e3a8a);
                                position: fixed;
                                top: 0;
                                left: -220px;
                                padding-top: 60px;
                                transition: left 0.3s ease;
                                border-radius: 0;
                                z-index: 999;
                            }

                            .sidebar.active {
                                left: 0;
                            }

                            .sidebar a {
                                color: #fff;
                                display: flex;
                                align-items: center;
                                padding: 12px 25px;
                                text-decoration: none;
                                font-size: 15px;
                                margin: 5px 0;
                                border-radius: 10px;
                                transition: background 0.3s;
                            }

                            .sidebar a i {
                                margin-right: 12px;
                            }

                            .sidebar a:hover,
                            .sidebar a.active {
                                background-color: #2563eb;
                                color: #fff;
                            }

                            /* Main Content */
                            .main.content {
                                margin-left: 0;
                                padding: 90px 25px 25px 25px;
                                transition: margin-left 0.3s;
                            }

                            .main.content.shift {
                                margin-left: 220px;
                            }

                            /* Bottom Full-Width Bar */
                            .bottom-bar {
                                position: fixed;
                                bottom: 0;
                                left: 0;
                                width: 100%;
                                height: 20px;
                                background: linear-gradient(135deg, #0f172a, #1e3a8a);
                                display: flex;
                                align-items: center;
                                justify-content: center;
                                color: #fff;
                                font-size: 0.95rem;
                                z-index: 1000;
                                box-shadow: 0 -2px 5px rgba(0, 0, 0, 0.1);
                            }

                            /* Buttons */
                            .btn-primary-outline {
                                border: 2px solid #0d6efd;
                                color: #0d6efd;
                                border-radius: 10px;
                                font-weight: 500;
                                transition: all 0.3s ease;
                            }

                            .btn-primary-outline:hover {
                                background-color: #0d6efd;
                                color: #fff;
                                box-shadow: 0 5px 15px rgba(0, 0, 0, 0.1);
                            }

                            /* Table */
                            table {
                                font-size: 14px;
                                border-radius: 12px;
                                overflow: hidden;
                                box-shadow: 0 8px 20px rgba(0, 0, 0, 0.08);
                            }

                            table thead tr {
                                background-color: #1e40af !important;
                            }

                            table thead th {
                                background-color: #1e40af !important;
                                color: #ffffff !important;
                                font-weight: 700 !important;
                                text-align: center;
                                vertical-align: middle;
                            }

                            /* Table Data Cells */
                            table tbody td {
                                text-align: center;
                                /* Center the text in data cells */
                                vertical-align: middle;
                                /* Vertically center data content */
                            }

                            table tbody tr:nth-child(even) {
                                background-color: #f1f5f9;
                            }

                            table tbody tr:hover {
                                background-color: #e0e7ff;
                            }

                            .badge {
                                font-size: 0.85rem;
                                padding: 0.45em 0.65em;
                            }

                            /* Search */
                            .input-group .form-control {
                                border-radius: 10px 0 0 10px;
                            }

                            .input-group .input-group-text {
                                border-radius: 0 10px 10px 0;
                                background-color: #1e3a8a;
                                /* updated to match sidebar color */
                                color: #fff;
                                border: none;
                            }

                            /* Pagination */
                            .pagination .page-item.active .page-link {
                                background-color: #1e3a8a;
                                /* active pagination item */
                                border-color: #1e3a8a;
                                color: white !important;
                                /* Ensure the active page number is visible */
                                font-weight: bold;
                                /* Make the active number bold */
                            }

                            .pagination .page-item .page-link {
                                color: #1e3a8a;
                                /* pagination item color */
                            }

                            .pagination .page-item.disabled .page-link {
                                color: #b0b0b0;
                                /* disabled pagination item */
                                border: 1px solid #e0e0e0;
                            }

                            /* Buttons (Add New Client, Display Client) */
                            .btn-primary-outline {
                                border: 2px solid #1e3a8a;
                                color: #1e3a8a;
                            }

                            .btn-primary-outline:hover {
                                background-color: #1e3a8a;
                                color: white;
                            }
                        </style>
                    </head>

                    <body>

                        <!-- Top Bar -->
                        <div class="top-bar">
                            <button class="hamburger" id="hamburgerBtn"><i class="fas fa-bars"></i></button>
                            <div class="top-bar-text">
                                <h2>Saamsha Technologies</h2>
                                <h5>Client Management System</h5>
                            </div>
                        </div>

                        <!-- Sidebar -->
                        <div class="sidebar" id="sidebar">
                            <a href="LoadDashboardData"><i class="fas fa-home"></i>Dashboard</a>
                            <a href="RegistrationForm.jsp"><i class="fas fa-user-plus"></i>Add New Client</a>
                            <a href="DisplayClient.jsp"><i class="fas fa-users"></i>Display Client</a>
                            <a href="UploadDocuments.jsp"><i class="fas fa-user-check"></i> eKYC</a>
                            <a href="Login.jsp"><i class="fas fa-sign-out-alt"></i>Logout</a>
                        </div>

                        <!-- Main Content -->
                        <div class="main content">

                            <div class="d-flex justify-content-end gap-2 mb-3 flex-wrap">
                                <a href="<%= request.getContextPath() %>/RegistrationForm.jsp"
                                    class="btn btn-primary-outline px-4">
                                    <i class="fa fa-user-plus me-2"></i>Add New Client
                                </a>
                                <a href="<%= request.getContextPath() %>/DisplayClient.jsp"
                                    class="btn btn-primary-outline px-4">
                                    <i class="fa fa-users me-2"></i>Display Client
                                </a>
                            </div>

                            <form id="filterForm" action="LoadDashboardData" method="get"
                                class="d-flex align-items-center gap-3 mb-4">

                                <!-- Search -->
                                <div class="input-group" style="max-width: 300px;">
                                    <input type="text" name="search" id="searchInput" class="form-control"
                                        placeholder="Search by account number" />
                                    <span class="input-group-text"><i class="fa fa-search"></i></span>
                                </div>

                                <!-- Account Type Filter (ADD HERE) -->
                                <!-- Filter By Account Type -->
                                <div class="d-flex align-items-center gap-2" style="min-width: 320px;">

                                    <label for="accountTypeFilter" class="fw-semibold mb-0">
                                        Filter By Account Type:
                                    </label>

                                    <select name="accountType" id="accountTypeFilter" class="form-select">
                                        <option value="">All</option>
                                        <option value="Savings" <%="Savings"
                                            .equals(session.getAttribute("selectedAccountType")) ? "selected" : "" %>>
                                            Savings
                                        </option>
                                        <option value="Current" <%="Current"
                                            .equals(session.getAttribute("selectedAccountType")) ? "selected" : "" %>>
                                            Current
                                        </option>
                                    </select>

                                </div>

                            </form>

                            <!-- Accounts Table -->
                            <table id="accountsTable" class="table table-hover bg-white">
                                <thead>
                                    <tr>
                                        <th>Account Number</th>
                                        <th>Client Name</th>
                                        <th>Account Type</th>
                                        <th>Account Creation Date</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% if (accounts !=null && !accounts.isEmpty()) { for (Map<String, String> acc :
                                        accounts) {
                                        String status = acc.get("status");
                                        %>
                                        <tr>
                                            <td ondblclick="openClientDetails(this.innerText)"
                                                style="cursor:pointer; color:#1e3a8a; font-weight:600; text-decoration: underline;">
                                                <%= acc.get("accNo") %>
                                            </td>

                                            <td>
                                                <%= acc.get("clientName") %>
                                            </td>
                                            <td>
                                                <%= acc.get("accType") %>
                                            </td>
                                            <td>
                                                <%= acc.get("createDate") %>
                                            </td>
                                            <td>
                                                <% if ("A".equals(status)) { %>
                                                    <span class="badge bg-success">Approved</span>
                                                    <% } else if ("P".equals(status)) { %>
                                                        <span class="badge bg-warning text-dark">Pending</span>
                                                        <% } else if ("R".equals(status)) { %>
                                                            <span class="badge bg-danger">Rejected</span>
                                                            <% } else { %>
                                                                <span class="badge bg-secondary">Unknown</span>
                                                                <% } %>
                                            </td>
                                        </tr>
                                        <% } } else { %>
                                            <tr class="text-center text-muted no-data">
                                                <td colspan="5">No client account activity available</td>
                                            </tr>
                                            <% } %>
                                </tbody>
                            </table>

                            <!-- Pagination -->
                            <nav>
                                <ul id="pagination" class="pagination justify-content-end mt-3"></ul>
                            </nav>

                        </div>

                        <!-- Bottom Bar -->
                        <div class="bottom-bar">
                            &copy; 2026 Saamsha Technologies · Secure Banking
                        </div>

                        <!-- Bootstrap JS -->
                        <script
                            src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>

                        <script>
                            // Hamburger toggle
                            const hamburgerBtn = document.getElementById("hamburgerBtn");
                            const sidebar = document.getElementById("sidebar");
                            const contentDiv = document.querySelector('.content');

                            hamburgerBtn.addEventListener("click", () => {
                                sidebar.classList.toggle("active"); // show/hide sidebar
                                contentDiv.classList.toggle("shift"); // shift main content
                            });

                            // Pagination & search logic
                            const rowsPerPage = 8; // Change this to 8
                            let currentPage = 1;
                            const table = document.getElementById("accountsTable");
                            const tbody = table.querySelector("tbody");
                            const allRows = Array.from(tbody.querySelectorAll("tr")).filter(r => !r.classList.contains("no-data"));
                            const noDataRow = tbody.querySelector(".no-data");
                            let filteredRows = [...allRows];

                            function renderTablePage(page) {
                                const pageCount = Math.ceil(filteredRows.length / rowsPerPage) || 1;
                                currentPage = Math.min(Math.max(1, page), pageCount);
                                allRows.forEach(row => row.style.display = "none");

                                const startIndex = (currentPage - 1) * rowsPerPage;
                                const endIndex = startIndex + rowsPerPage;
                                for (let i = startIndex; i < endIndex && i < filteredRows.length; i++) {
                                    filteredRows[i].style.display = "";
                                }

                                if (filteredRows.length === 0 && noDataRow) noDataRow.style.display = "";
                                else if (noDataRow) noDataRow.style.display = "none";

                                renderPagination(pageCount);
                            }

                            function renderPagination(pageCount) {
                                const pagination = document.getElementById("pagination");
                                pagination.innerHTML = "";

                                const prevLi = document.createElement("li");
                                prevLi.className = "page-item" + (currentPage === 1 ? " disabled" : "");
                                const prevA = document.createElement("a");
                                prevA.className = "page-link";
                                prevA.href = "#";
                                prevA.textContent = "Previous";
                                prevA.onclick = e => { e.preventDefault(); if (currentPage > 1) renderTablePage(currentPage - 1); };
                                prevLi.appendChild(prevA);
                                pagination.appendChild(prevLi);

                                for (let i = 1; i <= pageCount; i++) {
                                    const li = document.createElement("li");
                                    li.className = "page-item" + (i === currentPage ? " active" : "");
                                    const a = document.createElement("a");
                                    a.className = "page-link";
                                    a.href = "#";
                                    a.textContent = i;
                                    a.onclick = e => { e.preventDefault(); renderTablePage(i); };
                                    li.appendChild(a);
                                    pagination.appendChild(li);
                                }

                                const nextLi = document.createElement("li");
                                nextLi.className = "page-item" + (currentPage === pageCount ? " disabled" : "");
                                const nextA = document.createElement("a");
                                nextA.className = "page-link";
                                nextA.href = "#";
                                nextA.textContent = "Next";
                                nextA.onclick = e => { e.preventDefault(); if (currentPage < pageCount) renderTablePage(currentPage + 1); };
                                nextLi.appendChild(nextA);
                                pagination.appendChild(nextLi);
                            }

                            document.getElementById("searchInput").addEventListener("keyup", function () {
                                const searchTerm = this.value.toLowerCase().trim();
                                filteredRows = allRows.filter(row => row.cells[0].textContent.toLowerCase().includes(searchTerm));
                                renderTablePage(1);
                            });

                            // 👉 ADD THIS LINE HERE
                            document.getElementById("accountTypeFilter").addEventListener("change", function () {
                                document.getElementById("filterForm").submit();
                            });

                            renderTablePage(currentPage);

                            function openClientDetails(accNo) {
                                if (accNo && accNo.trim() !== "") {
                                    accNo = accNo.trim();  // removes DB CHAR padding spaces
                                    window.location.href =
                                        "GetClientDetails?accountNumber=" + encodeURIComponent(accNo);
                                }
                            }

                        </script>

                    </body>

                    </html>