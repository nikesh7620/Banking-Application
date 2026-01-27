package Servlets;

import db.As400Connection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/ForgotPassword")
public class ForgotPassword extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String userId = request.getParameter("userId");
        String email = request.getParameter("email");

        HttpSession session = request.getSession();

        if (userId == null || email == null || userId.isEmpty() || email.isEmpty()) {
            session.setAttribute("forgotMsg", "❌ Please enter both User ID and Email.");
            response.sendRedirect("ForgotPassword.jsp");
            return;
        }

        String sql = "SELECT uId FROM NIKESHM1.LOGMST WHERE uId = ? AND uEmail = ?";

        try (Connection conn = As400Connection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, userId);
            ps.setString(2, email);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                // User exists → redirect to change password page
                session.setAttribute("resetUser", userId);
                response.sendRedirect("ResetPassword.jsp");
            } else {
                // User not found
                session.setAttribute("forgotMsg", "❌ Invalid User ID or Email.");
                response.sendRedirect("ForgotPassword.jsp");
            }

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("forgotMsg", "❌ Server error. Please try again later.");
            response.sendRedirect("ForgotPassword.jsp");
        }
    }
}