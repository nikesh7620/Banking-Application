package Servlets;

import db.As400Connection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/ResetPassword")
public class ResetPassword extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute("resetUser");
        String newPassword = request.getParameter("newPassword");

        if (userId == null) {
            session.setAttribute("resetMsg", "❌ Session expired. Please try again.");
            response.sendRedirect("ResetPassword.jsp");
            return;
        }

        if (newPassword == null || newPassword.isEmpty()) {
            session.setAttribute("resetMsg", "❌ Please enter a new password.");
            response.sendRedirect("ResetPassword.jsp");
            return;
        }

        String sql = "UPDATE NIKESHM1.LOGMST SET uPass = ? WHERE uId = ?";

        try (Connection conn = As400Connection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, newPassword);
            ps.setString(2, userId);
            ps.executeUpdate();

            // On success, set resetMsg instead of forgotMsg
            session.removeAttribute("resetUser");
            session.setAttribute("resetMsg", "✅ Password changed successfully.");
            response.sendRedirect("ResetPassword.jsp");  // Stay on the same page

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("resetMsg", "❌ Server error. Please try again.");
            response.sendRedirect("ResetPassword.jsp");
        }
    }
}
