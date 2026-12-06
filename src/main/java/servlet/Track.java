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

@WebServlet("/track")
public class Track extends HttpServlet{
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException{
        String tid = request.getParameter("no");
        try{
            Connection con = DBUtil.getConnection();
            PreparedStatement ps = con.prepareStatement("select * from shipment where tracking_no=?");
            ps.setString(1, tid);
            ResultSet rs = ps.executeQuery();
            if(rs.next()){
                String status = rs.getString("status");
                String tracking_no = rs.getString("tracking_no");
                String ship_date = rs.getString("ship_date");
                String delivery_date = rs.getString("delivery_date");
                request.setAttribute("status", status);
                request.setAttribute("tracking_no", tracking_no);
                request.setAttribute("ship_date", ship_date);
                request.setAttribute("delivery_date", delivery_date);
                RequestDispatcher rd = request.getRequestDispatcher("track.jsp");
                rd.forward(request, response);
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
