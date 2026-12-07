package servlet;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.User;

@WebServlet("/login")
public class Login extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException{
        String user = request.getParameter("account");
        String password = request.getParameter("password");
        try{
            Connection con = DBUtil.getConnection();
            PreparedStatement ps = con.prepareStatement("select * from user where UserName=? and Password=?");
            ps.setString(1, user);
            ps.setString(2, password);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                PreparedStatement ps2 = con.prepareStatement("update user set last_login_at = NOW() where UserName=?");
                ps2.setString(1, user);
                ps2.executeUpdate();
                User userBean = new User();
                userBean.setUserID(rs.getString("user_id"));
                userBean.setRole(rs.getString("user_type"));
                HttpSession session = request.getSession();
                session.setAttribute("userBean", userBean);
                String user_type = rs.getString("user_type");
                if(user_type.equals("transporter")){
                    response.sendRedirect(request.getContextPath() + "/b/dashboard.jsp");
                } else{
                    response.sendRedirect(request.getContextPath() + "/a/senderList.jsp");
                }
                
            }else{
                request.setAttribute("msg", "login Failed");
                RequestDispatcher rd = request.getRequestDispatcher("login.jsp");
                rd.forward(request, response);
            }
        } catch(Exception e){
            e.printStackTrace();
        }
    }
}
