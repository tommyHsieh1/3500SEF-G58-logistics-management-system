package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;

@MultipartConfig
@WebServlet("/exception")
public class Exceptions extends HttpServlet{
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException{
        String tid = request.getParameter("trackingNo");
        String type = request.getParameter("type");
        String stage = request.getParameter("stage");
        String description = request.getParameter("description");
        String exResolution = request.getParameter("resolution");
        String exNo = "EX" + System.currentTimeMillis();
        try{
            Connection con = DBUtil.getConnection();
            HttpSession session = request.getSession(false);
            User userBean =(User) session.getAttribute("userBean");
            String userId = userBean.getUserID();
            PreparedStatement check = con.prepareStatement("select * from transporter where user_id=?");
            check.setString(1, userId);
            ResultSet rs = check.executeQuery();
            rs.next();
            String tr_id = rs.getString("transporter_id");
            PreparedStatement ps = con.prepareStatement("select * from shipment where tracking_no=?");
            ps.setString(1, tid);
            ResultSet rs2 = ps.executeQuery();
            if(rs2.next()){
                String trackingno = rs2.getString("tracking_no");
                PreparedStatement ps2 = con.prepareStatement("INSERT INTO exception_record (tracking_no, type, stage, description, resolution, reported_at, reported_by, status, exception_no)"
                                                            + "VALUES (?, ?, ?, ?, ?, NOW(), ?, 'OPEN', ?)");
                ps2.setString(1, trackingno);
                ps2.setString(2, type);
                ps2.setString(3, stage);
                ps2.setString(4, description);
                ps2.setString(5, exResolution);
                ps2.setString(6, tr_id);
                ps2.setString(7, exNo);
                ps2.executeUpdate();
                System.out.println("rows inserted");
                response.sendRedirect("/b/exception.jsp");
            }else {
                request.setAttribute(
            "msg",
                "Tracking Number Not Found");
                RequestDispatcher rd = request.getRequestDispatcher("/b/exception.jsp");

                rd.forward(request, response);
            }
        }catch(Exception e){
            e.printStackTrace();
        }
    }
}
