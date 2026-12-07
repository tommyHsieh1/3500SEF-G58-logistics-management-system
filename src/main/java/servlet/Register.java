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

@WebServlet("/register")
public class Register extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException{
        String user = request.getParameter("account");
        String password = request.getParameter("password");
        String userType = request.getParameter("role");
        try{
            Connection con = DBUtil.getConnection();
            PreparedStatement check = con.prepareStatement("SELECT * FROM user " 
                                                            + "WHERE UserName=?");
            check.setString(1, user);
            ResultSet rs = check.executeQuery();
            if(rs.next()){
                request.setAttribute(
                    "error",
                    "Username already exists"
                );
                request.getRequestDispatcher("/register.jsp").forward(request, response);
                return;
            } else{
                PreparedStatement ps = con.prepareStatement("INSERT INTO user (UserName, Password, user_type, created_at)"
                                                            + "VALUES (?,?,?,NOW())");
                ps.setString(1, user);
                ps.setString(2, password);
                ps.setString(3, userType);
                ps.executeUpdate();
                PreparedStatement ps2 = con.prepareStatement("select * from user where UserName=? and password =?");
                ps2.setString(1, user);
                ps2.setString(2, password);
                ResultSet rs2 = ps2.executeQuery();
                rs2.next();
                String usertype = rs2.getString("user_type");
                String userid = rs2.getString("user_id");
                String username = rs2.getString("UserName");
                if(usertype.equals("transporter")){
                    PreparedStatement tr = con.prepareStatement("INSERT INTO transporter (user_id, emp_name, hire_date) VALUES(?, ?, NOW())");
                    tr.setString(1, userid);
                    tr.setString(2, username);
                    tr.executeUpdate();
                } else{
                    PreparedStatement sp = con.prepareStatement("INSERT INTO supplier (user_id, supplier_name, register_date) VALUES(?, ?, NOW())");
                    sp.setString(1, userid);
                    sp.setString(2, username);
                    sp.executeUpdate();
                }
                response.sendRedirect("/login.jsp");
            }
        } catch(Exception e){
            response.setContentType("text/plain");
            e.printStackTrace(response.getWriter());
        }
    }
}
