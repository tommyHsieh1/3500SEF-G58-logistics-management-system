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

@WebServlet("/receive")
public class Receive extends HttpServlet{
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException{
        String tid = request.getParameter("trackingNo");
        String note = request.getParameter("note");
        try{
            Connection con = DBUtil.getConnection();
            HttpSession session = request.getSession(false);
            User userBean =(User) session.getAttribute("userBean");
            String userId = userBean.getUserID();
            PreparedStatement ps = con.prepareStatement("select * from transporter where user_id=?");
            ps.setString(1, userId);
            ResultSet rs = ps.executeQuery();
            rs.next();
            String tr_id = rs.getString("transporter_id");
            PreparedStatement ps2 = con.prepareStatement("select * from shipment where tracking_no=?");
            ps2.setString(1, tid);
            ResultSet rs2 = ps2.executeQuery();
            if(rs2.next()){
                String trackingno = rs2.getString("tracking_no");
                PreparedStatement ps3 = con.prepareStatement("INSERT INTO shipment_event (tracking_no, status, operator_id, event_at, remark )"
                                                            + "VALUES (?, 'RECEIVED', ?, NOW(), ?)");
                ps3.setString(1, trackingno);
                ps3.setString(2, tr_id);
                ps3.setString(3, note);
                ps3.executeUpdate();
                response.sendRedirect("/b/receive.jsp");
            }else {
                request.setAttribute(
            "msg",
                "Tracking Number Not Found");
                RequestDispatcher rd = request.getRequestDispatcher("/b/receive.jsp");

                rd.forward(request, response);
            }
        }catch(Exception e){
            e.printStackTrace();
        }
    }
}
