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

@WebServlet("/signed")
public class Signed extends HttpServlet{
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException{
        String tid = request.getParameter("trackingNo");
        String signby = request.getParameter("receiver");
        String signnote = request.getParameter("note");
        try{
            Connection con = DBUtil.getConnection();
            PreparedStatement ps = con.prepareStatement("select * from shipment where tracking_no=?");
            ps.setString(1, tid);
            ResultSet rs = ps.executeQuery();
            if(rs.next()){
                String trackingno = rs.getString("tracking_no");
                PreparedStatement ps2 = con.prepareStatement("update shipment set signed_by = ?, sign_note = ? where tracking_no=?");
                ps2.setString(1, signby);
                ps2.setString(2, signnote);
                ps2.setString(3, tid);
                ps2.executeUpdate();
                response.sendRedirect("track.jsp");
            }else {
                request.setAttribute(
            "msg",
                "Tracking Number Not Found");
                RequestDispatcher rd = request.getRequestDispatcher("track.jsp");

                rd.forward(request, response);
            }
        }catch(Exception e){
            e.printStackTrace();
        }
    }
}
